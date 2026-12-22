# Lichtwald · lokale Änderungen

Nur für isolierte Projektkopien mit eigener Nutzerkennung und leeren Testslots. Keine Erweiterung des produktiven Speicherformats. Der Test startet das Menü und öffnet eine neue Welt. run.gd und delta.gd gehören in die Wurzel der Kopie. isolated.patch dokumentiert die beiden Testanschlüsse in survival.gd. Vor Wiederholung eigene eindeutige Kennung in project.godot und im Pfadtest von run.gd verwenden, SAVE_PREFIX im kopierten Menü auf einen unbenutzten kit-Präfix setzen. Godot mit --path . -s run.gd aus der Kopie starten. Nur Läufe ohne Fehler mit allen Abschlussmarken werten.

## Messung

Seed 77. Die Grenze liegt zwischen X 120 und 121. Die zwei Bereiche haben je 16 × 16 Spalten. Bäume mit eigener Darstellung bleiben separat. Die vorhandenen Blockkörper dienen als Datenquelle. Ein gemeinsamer Physikkörper pro belegtem Teilbereich ersetzt dort die ursprünglichen Kollisionslayer. Beim Entladen werden die Ursprungslayer zurückgesetzt.

Nach der Spielaktualisierung nimmt edit eine Liste geänderter Zellen entgegen. Doppelte Adressen werden entfernt. Bei Gruppenwechsel wird die letzte Instanz in den freien Platz verschoben. Nur beim Kapazitätswachstum werden alle Transformationen einer Gruppe neu geschrieben. Unveränderte Flächenmasken lösen keine Physikarbeit aus. Die Strahlabfrage versetzt den Treffer minimal entlang der Normalen ins Blockinnere und liefert dem Werkzeug den ursprünglichen Körper.

Die Zeitwerte umfassen nur die synchrone Adapterarbeit, keine nachgelagerte Physik, Renderzeit, Speicherung oder Spielsimulation. Die alte Messung enthielt auch eine Suche über alle Blöcke und andere Baumbehandlung. Keine FPS-Hochrechnung. Das Laden in Teilschritten bekommt bereits ausgewählte Zellen. 1200 µs sind ein weiches Budget vor Abschluss der Kollisionsarbeit.

## Grenzen

Der Versuch behält alte Nodes im Speicher. Er prüft kein Streaming einer Millionenwelt. Nur der Werkzeugstrahl ist umgeleitet. Vor Integration weitere Trefferpfade, Projektilkollision, geänderte Materialien, Baumwechsel, paralleles Laden und Entladen sowie Speichern über Prozessneustart prüfen.
