# So sollen neue Gegenstände und Blöcke aussehen

**Die Silhouette bleibt kantig, das Licht läuft weich um die Kanten und die Zeichnung auf der Fläche bleibt scharf.** Das ist der wichtigste Unterschied zwischen dem gewünschten Fantasy-Voxelstil und einem verwaschenen Modell. Die folgenden Beispiele stammen aus unserem Projekt. Für eine neue Aufgabe das nächstverwandte Bild gross öffnen und die zugehörige Quelle ansehen.

## Stamm V21 und Holz V22 · Massstab für Form und Schärfe

| Form aus Spielerhöhe | Rinde im Nahbereich |
|---|---|
| ![Vier breite Füsse, je drei Absätze](Asset-Skripte/Wald-V21/WaldSchraeg.png) | ![Scharfer Schnörkel mit schmaler Lichtkante](Asset-Skripte/Klarheit-V22/neu22.png) |

Die Freigabe des Baums gilt für seine Form, die Risse, die Schnörkel und die Verteilung der Details. V22 präzisiert die Schärfe. [Vorher](Asset-Skripte/Klarheit-V22/vor22.png) und [nachher](Asset-Skripte/Klarheit-V22/neu22.png) zeigen denselben Ausschnitt. Die Geometrie blieb dabei identisch.

- Der runde Kern trägt vier breite Seiten mit je drei Stufen über zwei Blöcke. Die Vorderflächen bleiben ruhig. Die Kanten fangen das Licht in schmalen, unterschiedlich breiten Streifen. Erst die Silhouette modellieren, dann die Kanten abrunden.
- Eine grosse Rindenplatte hebt sich räumlich ab. An ihrer Lippe treffen ein kurzer heller Strich und ein breiterer Schatten aufeinander. Ein Riss läuft mit der Faser und verjüngt sich. Ein Schnörkel darf Platz beanspruchen. Dazwischen braucht das Auge freie Flächen.
- Die Krone nutzt [unterschiedlich gekippte Blattwürfel](Asset-Skripte/Klarheit-V22/Neu22Baum.png) und Luft zwischen Gruppen. Einfachere Blätter geben der reicheren Rinde Raum.

Quellen · [Relief und Farbzeichnung](Asset-Skripte/rinde.py) · [Stufen, Schnittflächen und Blätter](Spiel/waldrinde.gd) · [Zusammenbau und Abbau](Spiel/hain.gd)

## Gras, Erde und Stein · Massstab für Flächen

| Erde unter Gras | Stein und Boden |
|---|---|
| ![Zusammenhängende Erdwand](Asset-Skripte/Erdwand-Spieltest.png) | ![Breite Steinplatten mit auslaufenden Fugen](Asset-Skripte/Stein-V5/stufe0.png) |

Die Spielzelle bestimmt, was sich abbauen lässt. Das sichtbare Muster darf über mehrere Zellen laufen. Bei Gras und Erde müssen dieselben Erdtöne und Linien am Rand weiterlaufen. Bei Stein in grossen Platten denken. Breiten, Versatz, weggefeilte Ecken und einzelne dunkle Fugen variieren. Schnörkel wachsen aus einer Fuge oder Aussenkante. Die Zeichnung beim Abbau erhalten und die [Bruchstellen](Asset-Skripte/Stein-V5/stufe3.png) schrittweise erweitern.

Quellen · [Erde](Asset-Skripte/erde.py) · [Stein](Asset-Skripte/Stein-V5/Stein.py) · [Material im Spiel](Spiel/blocks.gdshader)

## Windwerft · Massstab für gebaute Gegenstände

![Materialatlas mit Metallen und längs gemasertem Holz](Produktion/Werkbank/Windwerft.png)

Am [Werkbankmodell](Produktion/Werkbank/Windwerft_03.blend) lassen sich Verbindungen und Proportionen prüfen. Im [Materialatlas](Produktion/Werkbank/materials.py) läuft Holz entlang des Bauteils. Metall hat klarere Lichtstreifen und kleine Kerben an exponierten Kanten. Leder oder Seil fasst tatsächlich etwas zusammen. Eine Schnalle braucht einen Riemen, ein Griff genug Platz für die Faust.

## Vom ersten Entwurf zum Spieltest

1. **Zwei Vergleichsbilder wählen.** Eines für die Form, eines für das Material. In einem Satz festhalten, woran der Spieler die Funktion aus einigen Schritten Entfernung erkennt.
2. **Die Hauptform im Spiel prüfen.** Was die Silhouette oder Schatten verändert, als Geometrie bauen. Kleine Farbwechsel, Faserlinien und feine Abnutzung in die Oberfläche legen. Breite Flächen erhalten, die Rundung pro Kante dosieren.
3. **Gezielt variieren.** Form, Schadstelle oder Farbton abhängig vom Material ändern. Varianten pro Standort stabil halten. Zusammensteckende Kanten und Griffpunkte bleiben fest.
4. **Alle genutzten Ansichten prüfen.** Bei Werkzeugen Bodenfund, Faust, Schlag und kleine Ansicht desselben Modells im Inventar vergleichen. Bei Blöcken eine Wand, eine Ecke und den Abbau prüfen. Auch Schatten und schräges Licht ansehen.
5. **In Originalauflösung vergleichen.** Gleiche Kamera, Licht und Entfernung. Eine vergrösserte Videovorlage liefert die Form. Für die Kantenschärfe gilt die V22-Nahaufnahme. Bei Unschärfe zuerst die gemalte Übergangsbreite und Texturfilter prüfen. Bei Flimmern zuerst überlappende Flächen, Mipmaps und Schatten prüfen.
6. **Entscheidung sichern.** Nach ausdrücklicher Abnahme Bild, Datei und freigegebene Eigenschaften ergänzen. Experimentelle Varianten getrennt halten. Bereits gelobte Merkmale bei späteren Korrekturen erhalten.

**Beispiel für ein neues Item** · Bei einem Holzhammer zuerst den schweren Kopf, den Griff und den sichtbaren Keil ausformen. Eine stärker abgeschlagene Schlagkante erzählt, wo er benutzt wurde. Auf der Stirnseite endet die Maserung in einer eckigen Spirale. Am Stiel laufen zwei längere Fasern bis zur Hand. In Inventargrösse muss schon der Kopf den Hammer von der Axt unterscheiden.
