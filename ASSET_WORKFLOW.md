# Sonnenriff · Vom Entwurf ins Spiel

## Einrichtung

Für den ersten Durchgang reichen Godot und [Blender 4.5 LTS für Apple Silicon](https://www.blender.org/releases/4-5/). Auf dem Mac die DMG öffnen, Blender nach Programme ziehen und einmal starten. Geplanter Aufruf über die lokale ausführbare Datei in Blender.app und das mitgelieferte Python. Keine Netzwerkbrücke. Vor der Produktion Version prüfen und ein einfaches Testobjekt als GLB in einer isolierten Kopie laden.

## Werkbank als Muster

1. Bestehende art/soft/scribe_bench.glb erhalten. 35 Meshes, 7 Materialien, 12 996 indizierte Dreiecke und keine eingebetteten oder referenzierten Bildtexturen. survival.gd verwendet eine gemeinsame Stationsbox mit 0,86 × 0,78 × 0,85 und Unterkante auf null. Höhe und Achsen im Spiel prüfen.
2. Zwei eigene Entwürfe in derselben Kamera vergleichen. Auf Distanz muss die Arbeitsfläche erkennbar bleiben. Im Nahbild zeigen Holzmaserung, Messingbeschläge und Gebrauchsspuren an der Werkfläche die Funktion. Türkisraute am Bedienpunkt. Favoriten vor Serienproduktion gemeinsam auswählen.
3. Editierbare Quelle unter Produktion/ mit .gdignore im Ordner halten. Erst nach Einrichtung anlegen. Varianten getrennt speichern. Gebrauchsdetails und Materialfarben im Export prüfen. [GLB für Godot](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html) unter neuem Namen exportieren. Quellen, Lizenzen und Werkzeugversion dokumentieren.
4. In der Testkopie über das Menü starten. Nahaufnahme, Startblick und seitlicher Rundgang bei gleicher Beleuchtung. Keine schwebenden Füsse, kein Durchlaufen, keine verdeckte Interaktion. Platzieren, Benutzen, Axt herstellen, ausrüsten, speichern und erneut laden. Bildzeit und Zeichenaufrufe mit Ausgangsstand vergleichen.
5. Aus gleichem Modell vereinfachtes Symbol erstellen. In 32 und 48 Pixeln auf hellem und dunklem Grund prüfen. Danach Rezept, Schnellleiste und Handmodell der Axt im selben Ablauf vergleichen. Erst nach Sichtprüfung ins Hauptprojekt übernehmen.

## Geprüfter Stand M2.7

Installiert und getestet ist Blender 5.3.1 auf Apple Silicon. Kein Wechsel auf 4.5 erforderlich. Blender im Hintergrund mit --factory-startup und Python, Export als GLB mit angewandten Modifikatoren.
