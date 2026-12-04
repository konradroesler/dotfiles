#!/bin/sh
#
# Mini script to ensure readable colorscheme in nmtui
# (installed as `ncnm` by modules/packages.nix)

unset COLORTERM
TERM=xterm-old nmtui
