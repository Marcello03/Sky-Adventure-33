#!/bin/zsh
set -eu
cd "${0:A:h}/Spiel"
exec /Applications/Godot.app/Contents/MacOS/Godot --path "$PWD" "$@"
