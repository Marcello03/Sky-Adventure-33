#!/bin/zsh
set -eu
cd "${0:A:h}/Spiel"
godot=/Applications/Godot.app/Contents/MacOS/Godot
if [[ ! -x "$godot" ]]; then
  echo "Bitte Godot 4.7.2 installieren oder Spiel/project.godot im Godot-Projektmanager importieren."
  exit 1
fi
# Only skip the editor pass when the sources, engine and imported files
# still match the previous successful import. Game saves live elsewhere.
set -o pipefail
stamp=.godot/sonnenhain-import-v1
fingerprint() {
  {
    /usr/bin/stat -f '%N %z %m %c %i' "$godot" .godot/uid_cache.bin .godot/global_script_class_cache.cfg || return 1
    /usr/bin/find . -path ./.godot -prune -o -type f ! -name .DS_Store -exec /usr/bin/stat -f '%N %z %m %c %i' {} + || return 1
    /usr/bin/find .godot/imported -type f -exec /usr/bin/stat -f '%N %z %m %c %i' {} + || return 1
  } | LC_ALL=C /usr/bin/sort | /usr/bin/cksum
}
if [[ ! -s "$stamp" || "${SONNENHAIN_REIMPORT:-0}" == 1 ]] || ! current=$(fingerprint 2>/dev/null) || [[ "$current" != "$(<"$stamp")" ]]; then
  "$godot" --headless --path "$PWD" --import
  if current=$(fingerprint); then
    print -r -- "$current" > "$stamp"
  fi
fi
exec "$godot" --path "$PWD" "$@"
