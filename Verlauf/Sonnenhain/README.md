# Sonnenhain · Baumstudie

„Sonnenhain starten.command“ öffnen, Figur und neue Welt anlegen. Die erste Blickrichtung zeigt zur Baumgruppe neben dem Erz. Mit WASD und Maus um die Gruppe gehen. „Vergleich vorher.command“ startet die bisherige Baumform am gleichen Standort mit eigenen Slots. Beide Fassungen sind isolierte Ableger des Lichtwald-Ost-Projekts. Fortschritt wird nicht zwischen den Fassungen übertragen.

## Herstellung

Quelle/hain.py mit Blender 5.3.1 im Hintergrund ausführen. Das Skript setzt die Blender-Szene zurück und schreibt Quelle/Sonnenhain.blend und Spiel/hain.glb neu. Bei manueller Weiterarbeit zuerst eine eigene Kopie speichern. Die Teile stehen in der Datei nebeneinander. Godot übernimmt nur die lokalen Meshes, der Abstand in Blender dient der Übersicht. Paint enthält lineare Eckfarben. Beim Export aktive Farbebene beibehalten. Keine fremden Modelle. Spiel/hain.gd setzt die zehn Teile anhand der Zellnachbarschaft zusammen. Spiel/hain.gdshader ergänzt Wind und Farbvariation. Die Bodenform und die übrigen Spielsysteme stammen aus Lichtwald Ost.

## Vergleich

Test/BasisStart.png und Test/FinalStart.png zeigen die gleiche Kamera im Compatibility-Modus. Test/MetalStart.png verwendet Forward+ samt vorhandenem alternativen Lichtprofil. Das ist kein isolierter Leistungsvergleich. Weitere Bilder mit den Endungen 12.0, 14.0, -2.0, 5.0, 8.0 und Walk. A bis C dokumentieren Zwischenstände.

Test/check.gd und baseline.gd sind Debugskripte für separate Testkopien. Die ausgelieferten Slotnamen werden absichtlich abgewiesen. Für Wiederholungen ein frisches Nutzerverzeichnis inklusive angepasster OS-Prüfung und je Lauf einen neuen Testpräfix mit hain-studio- verwenden. Reload benutzt den vorigen Final-Testslot. Keine persönlichen Slots verwenden. Bewegungsprobe mit simuliertem W und festen Kamerastandorten. Der Abbautest ruft die Blockbruchfunktion direkt auf. Die ursprünglichen Blockkollisionen bleiben erhalten, auch an dünneren Ästen und Wurzeln.

## Holzschlag

In Sonnenhain ein natürliches Stammstück mit einer freien Hand oder Axt anvisieren. Ein kurzer Klick löst einen Schlag aus. Gedrückt halten wiederholt ihn. Holz wird direkt gutgeschrieben. Die Kerbe bleibt beim regulären Speichern erhalten. Stammfuss, Stamm, Spitze und Ast benötigen ohne Axt vier, drei, zwei und einen Treffer. Wurzeln brauchen zwei. Das sind eigene Testwerte. Oberhalb entfernte Teile bleiben als einzelne Zellen bestehen.

Quelle/hain.py schreibt jetzt Sonnenhain-Holz.blend und standardmässig Spiel/hain.glb. HAIN_EXPORT kann das Exportverzeichnis ändern. Zwölf Schnittvarianten ergänzen die zehn Grundmodule. Der vorherige Stand liegt unter Test/Holz/Vorher. probe.gd nur im separaten Labor mit frischem Testpräfix und kontrolliertem Nutzerverzeichnis starten. Die beiden letzten Läufe heissen c und cReload.

## Wiesenränder

Die abstehenden Grasbüschel gehören zur sichtbaren Oberfläche der Sonnenriff-Blöcke. Die Platzierung verwendet weiterhin das Blockraster. In einer Sonnenhain-Welt zur ersten Erdterrasse hinter der blauen Ader gehen. Auf der Wiese ein Grasstück herausnehmen und mit dem gewonnenen Block die Lücke wieder schliessen. Die neuen Kanten sitzen nur an offenen Seiten.

Test/Boden enthält den Vergleich vorherPath und klarPath, die Grabprobe finalDig und finalFilled und die Protokolle. check.gd ist nur für eine Labor-Kopie mit frischem Nutzerverzeichnis und separaten wiese-Präfixen bestimmt. Vorher und Stand enthalten die vier betroffenen Dateien. Der alte Baumvergleich über „Vergleich vorher.command“ ist weiterhin der frühere Stand des gesamten Hains.
