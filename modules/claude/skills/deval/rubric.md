# deval rubric

Score each dimension 1–5 **or `?` (insufficient public evidence)**. `?` is a legitimate,
common answer — most professional work is private. Never fill a gap with a guess.

Every score needs a confidence (low / medium / high) and 1–3 evidence links.

## What AI made cheap (discount these)

- Number of repos, commit counts, green contribution graph
- Polished READMEs, badges, tidy formatting, boilerplate tests
- Large, clean-looking codebases that appeared in one or a few commits
- Breadth of languages / frameworks touched

## What is still hard to fake (weight these)

- Code merged by *other* maintainers into projects they care about
- Reasoning in review comments, issue threads and PR discussions
- Years of maintenance: fixing regressions, answering users, evolving an API
- Incremental history that shows a problem being understood over time
- Choosing and finishing genuinely hard problems
- Pre-2023 work (baseline before AI-assisted coding became common)

---

## 1. Craft
Quality of the code itself, judged on code you actually read.

1. Works by accident; copy-paste, no structure, errors ignored.
2. Readable but naive; obvious duplication, weak error handling, few or no meaningful tests.
3. Solid professional code; sensible structure, handles errors, tests the important paths.
4. Clean abstractions that fit the problem; tests target real failure modes; code is easy to change.
5. Exemplary; idiomatic at a deep level, subtle edge cases handled, others would learn from reading it.

Watch for: does the quality *hold up in the hard parts* (concurrency, error paths, edge cases),
or only in the parts an AI would produce well?

## 2. Engineering judgment
Design decisions, scoping, tradeoffs.

1. No visible design; complexity grows unchecked.
2. Follows framework defaults; over- or under-engineers without noticing.
3. Reasonable architecture; dependencies and scope chosen sensibly.
4. Makes explicit, defensible tradeoffs (documented in code, commits, issues or PRs); says no to scope.
5. Designs that hold up years later; clear reasoning about performance, compatibility, failure modes.

Evidence: commit messages explaining *why*, design discussions, API stability over time, CHANGELOGs.

## 3. Depth & difficulty
How hard the problems are and how deep the understanding goes.

1. Tutorials, clones, thin wrappers.
2. Standard CRUD / glue apps.
3. Non-trivial systems in a familiar domain.
4. Hard problems (performance, distributed systems, compilers, protocols, numerics, security, ...) solved competently.
5. Deep expertise; work at or beyond the state of the art in a domain; others rely on it.

## 4. Collaboration & external validation
How their work and judgment fare with other people.

1. No interaction with others' code.
2. Occasional drive-by PRs / issues, little discussion.
3. Regular merged contributions to other projects; constructive issues.
4. Trusted contributor somewhere: substantial merged PRs in well-maintained repos, thoughtful reviews.
5. Maintainer/reviewer of significant projects; shapes others' work; high-signal discussion.

Weigh by target repo quality (stars, active maintainers) and by PR substance, not count.
Typo fixes and dependency bumps count for very little.

## 5. Sustained ownership
Do they carry things over time?

1. Everything abandoned after the first push.
2. A few projects with some follow-up.
3. At least one project maintained for a year+, with issue/bug handling.
4. Multiple long-lived projects; responsive to users; handles breaking changes carefully.
5. Long-term steward of software others depend on.

---

## Overall judgment

A short paragraph, not an average of the scores. Place them roughly on:

- **Early** — learning fundamentals
- **Competent** — productive on well-defined work
- **Strong** — independently solves hard problems, good judgment
- **Exceptional** — deep expertise, sets direction for others
- **Can't tell** — public footprint too thin or too AI-shaped to judge

State the overall confidence and what single piece of evidence would most change your mind.
