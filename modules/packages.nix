{pkgs, ...}: {
  home.packages = with pkgs; [
    cliphist # clip board manager
    poweralertd # power notifications
    p7zip
    thunderbird
    vscode
    anki
    texlive.combined.scheme-full
    # wallpaper daemon
    wpaperd
    librsvg
    # nmtui with a readable colorscheme
    (writeShellScriptBin "ncnm" (builtins.readFile ../scripts/ncnm.sh))
  ];
}
