#!/bin/zsh
set -eu
cd "${0:A:h}/Spiel"
godot=/Applications/Godot.app/Contents/MacOS/Godot
if [[ ! -x "$godot" ]]; then
  echo "Bitte Godot 4.7.2 installieren oder Spiel/project.godot im Godot-Projektmanager importieren."
  exit 1
fi
"$godot" --headless --path "$PWD" --import
exec "$godot" --path "$PWD" "$@"
