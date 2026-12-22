#!/bin/zsh
set -eu
cd "${0:A:h}/Test/Basis"
exec /Applications/Godot.app/Contents/MacOS/Godot --path "$PWD" "$@"
