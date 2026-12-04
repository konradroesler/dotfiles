# Claude Code managed settings: the floor that user/project settings can't
# lower. Root-owned, so Claude can only propose changes here; they apply
# once you switch.
let
  secretDirs = [
    "~/.ssh"
    "~/.gnupg"
    "~/.local/share/mkcert" # private key of the CA the system/browsers trust
    "~/.local/share/site-certs"
    "~/.config/openfortivpn"
    "~/.mozilla"
    "~/.thunderbird"
    "~/.config/google-chrome"
  ];
  secretFiles = [
    "~/.claude/.credentials.json"
  ];
in {
  environment.etc."claude-code/managed-settings.json".text = builtins.toJSON {
    permissions = {
      # Gates Claude's own file tools...
      deny =
        map (d: "Read(${d}/**)") secretDirs
        ++ map (f: "Read(${f})") secretFiles;
      disableBypassPermissionsMode = "disable";
    };
    # ...and the sandbox enforces the same at the OS level for Bash.
    sandbox.filesystem.denyRead = secretDirs ++ secretFiles;
  };
}
