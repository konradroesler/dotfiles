#!/usr/bin/env python3
"""Collect public GitHub signals about a developer. Stdlib only.

Usage:
  collect.py profile <username> [-o out.json]   # gather the standard signal bundle
  collect.py api <path-or-url> [--max N]        # authenticated GET, prints JSON (for follow-up reads)

Auth: uses $GITHUB_TOKEN / $GH_TOKEN, else `gh auth token`, else unauthenticated
(60 core requests/hour, 10 searches/minute -- enough for one profile run).
"""
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from collections import Counter

API = "https://api.github.com"
AI_ERA = "2023-01-01"  # rough cutoff after which AI-assisted code became common
WARNINGS = []


def _token():
    t = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if t:
        return t
    try:
        r = subprocess.run(["gh", "auth", "token"], capture_output=True, text=True, timeout=10)
        if r.returncode == 0 and r.stdout.strip():
            return r.stdout.strip()
    except Exception:
        pass
    return None


TOKEN = _token()


def get(path, params=None):
    url = path if path.startswith("http") else API + path
    if params:
        url += ("&" if "?" in url else "?") + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={
        "Accept": "application/vnd.github+json",
        "User-Agent": "deval-skill",
        "X-GitHub-Api-Version": "2022-11-28",
        **({"Authorization": f"Bearer {TOKEN}"} if TOKEN else {}),
    })
    for attempt in range(2):
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code in (403, 429) and attempt == 0 and "/search/" in url:
                time.sleep(int(e.headers.get("Retry-After", "20")))
                continue
            WARNINGS.append(f"{e.code} on {url.replace(API, '')}: {e.reason}")
            return None
        except urllib.error.URLError as e:
            WARNINGS.append(f"network error on {url.replace(API, '')}: {e.reason}")
            return None


def search(q, per_page=50, sort=None):
    params = {"q": q, "per_page": per_page}
    if sort:
        params.update(sort=sort, order="desc")
    return get("/search/issues", params) or {"total_count": None, "items": []}


def slim_item(it):
    repo = it["repository_url"].split("/repos/", 1)[1]
    return {
        "repo": repo,
        "title": it["title"],
        "url": it["html_url"],
        "api": it.get("pull_request", {}).get("url") or it["url"],
        "created": it["created_at"][:10],
        "comments": it.get("comments", 0),
        "state": it["state"],
    }


def _days(a, b):
    from datetime import date
    return (date.fromisoformat(b) - date.fromisoformat(a)).days


def split_era(items, key="created"):
    pre = sum(1 for i in items if i[key] and i[key] < AI_ERA)
    return {"before_2023": pre, "since_2023": len(items) - pre}


def profile(user):
    p = get(f"/users/{user}")
    if not p:
        return {"error": f"user {user!r} not found", "warnings": WARNINGS}

    out = {
        "login": p["login"],
        "auth": "token" if TOKEN else "unauthenticated",
        "profile": {k: p.get(k) for k in (
            "name", "bio", "company", "blog", "location", "twitter_username",
            "created_at", "public_repos", "public_gists", "followers", "following")},
    }

    # Own repos
    repos = []
    for page in (1, 2, 3):
        batch = get(f"/users/{user}/repos", {"type": "owner", "per_page": 100, "sort": "pushed", "page": page})
        if not batch:
            break
        repos += batch
        if len(batch) < 100:
            break
    own = [r for r in repos if not r["fork"]]
    slim = lambda r: {
        "name": r["full_name"], "desc": r["description"], "lang": r["language"],
        "stars": r["stargazers_count"], "forks": r["forks_count"], "open_issues": r["open_issues_count"],
        "size_kb": r["size"], "created": r["created_at"][:10], "pushed": r["pushed_at"][:10],
        "archived": r["archived"], "topics": r.get("topics", []), "homepage": r.get("homepage"),
    }
    own_slim = [slim(r) for r in own]
    out["repos"] = {
        "owned_non_fork": len(own),
        "forks": len(repos) - len(own),
        "languages": Counter(r["language"] for r in own if r["language"]).most_common(10),
        "created_per_year": dict(sorted(Counter(r["created_at"][:4] for r in own).items())),
        "by_stars": sorted(own_slim, key=lambda r: -r["stars"])[:15],
        "recently_pushed": own_slim[:10],
        # repos with the longest span between creation and last push = sustained ownership candidates
        "longest_lived": sorted(own_slim, key=lambda r: _days(r["created"], r["pushed"]), reverse=True)[:8],
    }

    # Merged PRs to other people's repos: the strongest externally-validated signal
    merged = search(f"type:pr author:{user} is:merged -user:{user}", per_page=100, sort="created")
    m_items = [slim_item(i) for i in merged["items"]]
    by_repo = Counter(i["repo"] for i in m_items)
    targets = []
    for repo, n in by_repo.most_common(10):
        info = get(f"/repos/{repo}")
        targets.append({"repo": repo, "merged_prs": n,
                        "stars": info and info["stargazers_count"],
                        "owner_type": info and info["owner"]["type"]})
    rejected = search(f"type:pr author:{user} is:unmerged is:closed -user:{user}", per_page=1)
    out["external_prs"] = {
        "merged_total": merged["total_count"],
        "closed_unmerged_total": rejected["total_count"],
        "sampled": len(m_items),
        "era_split_of_sample": split_era(m_items),
        "top_target_repos": targets,
        "most_discussed": sorted(m_items, key=lambda i: -i["comments"])[:10],
        "most_recent": m_items[:10],
    }

    # Reviewing / discussing other people's work
    reviewed = search(f"type:pr reviewed-by:{user} -author:{user}", per_page=30, sort="comments")
    issues = search(f"type:issue author:{user} -user:{user}", per_page=30, sort="comments")
    out["reviews_given"] = {
        "total": reviewed["total_count"],
        "most_discussed": [slim_item(i) for i in reviewed["items"][:10]],
    }
    out["issues_opened_elsewhere"] = {
        "total": issues["total_count"],
        "most_discussed": [slim_item(i) for i in issues["items"][:10]],
    }

    ev = get(f"/users/{user}/events/public", {"per_page": 100}) or []
    out["recent_public_events"] = {
        "count": len(ev),
        "span": [ev[-1]["created_at"][:10], ev[0]["created_at"][:10]] if ev else None,
        "types": Counter(e["type"] for e in ev).most_common(),
    }

    out["warnings"] = WARNINGS
    return out


def main():
    a = sys.argv[1:]
    if len(a) >= 2 and a[0] == "profile":
        res = profile(a[1].lstrip("@"))
        text = json.dumps(res, indent=1, ensure_ascii=False)
        if "-o" in a:
            path = a[a.index("-o") + 1]
            os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
            with open(path, "w") as f:
                f.write(text)
            print(f"wrote {path}  ({len(WARNINGS)} warnings)")
            for w in WARNINGS:
                print("  warning:", w)
        else:
            print(text)
    elif len(a) >= 2 and a[0] == "api":
        res = get(a[1])
        mx = int(a[a.index("--max") + 1]) if "--max" in a else 60000
        text = json.dumps(res, indent=1, ensure_ascii=False)
        print(text[:mx] + ("\n... [truncated]" if len(text) > mx else ""))
        for w in WARNINGS:
            print("warning:", w, file=sys.stderr)
    else:
        print(__doc__)
        sys.exit(2)


if __name__ == "__main__":
    main()
