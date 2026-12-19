{pkgs, ...}: {
  home.packages = with pkgs; [
    cliphist # clip board manager
    poweralertd # power notifications
    p7zip
    wakatime-cli # used by vim-wakatime and the claude-code-wakatime plugin
    thunderbird
    vscode
    anki
    # Just what Anki's LaTeX note types \usepackage, plus dvisvgm/dvipng to
    # render them (~180 MB instead of ~5 GiB for texliveFull). If a card
    # reports a missing .sty file, add its package here.
    (texliveBasic.withPackages (ps:
      with ps; [
        amsfonts
        amsmath
        amscls
        mathtools
        xkeyval
        enumitem
        cancel
        mathabx
        mathabx-type1
        bbold
        bbold-type1
        bbm
        bbm-macros
        jknapltx
        rsfs
        mathalpha
        cm-super
        dvisvgm
        dvipng
      ]))
    # wallpaper daemon
    wpaperd
    librsvg
    # nmtui with a readable colorscheme
    (writeShellScriptBin "ncnm" (builtins.readFile ../scripts/ncnm.sh))
    # `wifi` opens ncnm; `wifi <cmd> ...` runs `nmcli device wifi <cmd> ...`
    (writeShellScriptBin "wifi" ''
      if [ $# -eq 0 ]; then
        exec ncnm
      fi
      exec nmcli device wifi "$@"
    '')
  ];
}
