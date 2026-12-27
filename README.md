# Sonnenhain · Sky-Adventure-33

[Aktuelle Team- und KI-Übergabe mit Spielstand, Quellen und Vergleichsbildern](UEBERGABE.md)

**Die aktuelle Vollversion ist [Spiel/project.godot](Spiel/project.godot).** Die älteren Projektdateien im Stammverzeichnis, unter Verlauf und in der Figurenprobe sind Archivstände.

1. In GitHub Desktop Sky-Adventure-33 klonen oder auf main mit Fetch origin und Pull aktualisieren.
2. Auf dem Mac mit Godot unter /Applications/Godot.app die Datei „Sonnenhain spielen.command“ doppelklicken. Alternativ in Godot 4.7.2 die Datei Spiel/project.godot importieren und F5 drücken. Das ist auch der Weg unter Windows.
3. Im Hauptmenü eine Welt öffnen oder erstellen. Beim ersten Start den Import abwarten.

Die benötigten Modelle und Texturen sind enthalten. Lokale Spielstände bleiben im Godot-Profil Sonnenhain-Team auf dem jeweiligen Rechner.

![Spieltest der neuen Assets](Asset-Skripte/Spieltest.png)

## Assets bearbeiten

Die drei Originalskripte liegen in Asset-Skripte. Für den Spieleinsatz in einem separaten Blender-Prozess aus dem Repository ausführen. Das Build-Skript setzt die geöffnete Szene zurück und erzeugt die Dateien in Spiel/art/atelier neu.

    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 -P Asset-Skripte/build.py

Getestet mit Blender 5.3.1. Gras V42 nutzt vier Varianten für Oberflächen und Seiten. Die 3D-Halme der alten Blockkante entfallen. Stamm V17 wird mit reduzierter Netzauflösung und den ursprünglichen Farbflächen erzeugt. Äste und Wurzeln behalten eigene Modelle. Die Fackel V22 verwendet einen statischen Griff und 24 gemeinsam genutzte Würfelbilder bei acht Bildern pro Sekunde. Für ausführbare Exporte feuer.json als zusätzliche Datei einschliessen.
