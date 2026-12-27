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

## Eisenerz V1 · Entwurf zur Abnahme

[Spielansicht](Asset-Skripte/Eisenerz-V1/Eisen.png) · [Lichtreflex](Asset-Skripte/Eisenerz-V1/Glanz.jpg) · [Dritter Treffer](Asset-Skripte/Eisenerz-V1/Bruch.png) · [Abbau im Spiel](Asset-Skripte/Eisenerz-V1/Eisenerz.mp4)

Die rechteckigen Einschlüsse werfen kurze Schatten. Die schmale helle Kante bleibt auch auf den langen Stücken weich. Helle und dunkle Felder liegen versetzt auf der Metallfläche. Beim Abbau behalten die Platten ihre Form und Anordnung, während darunter der Naturstein V8 aufbricht. Quelle im Projekt unter Spiel/iron.gd und Spiel/iron.gdshader.

## Eisenerz V2 · Entwurf zur Abnahme

[Vorher](Asset-Skripte/Eisenerz-V1/Eisen.png) · [Neue Form](Asset-Skripte/Eisenerz-V2/Eisen.png) · [Nahaufnahme](Asset-Skripte/Eisenerz-V2/Nah.png) · [Bewegung](Asset-Skripte/Eisenerz-V2/Eisenerz-V2.mp4)

Metall in ungleichen Gruppen bis zum Steinrand führen. Überlappende Riegel unterschiedlich tief setzen, damit eine Kante vor der nächsten lesbar bleibt. Pro Ecke unterschiedlich viel Material abrunden. Auf der Stirnfläche greifen helle und dunkle Vierecke ineinander. Kurze Lichtlinien an ausgewählten Kanten, gelegentlich ein kleiner Riss mit einer hellen Seite. Die Zeichnung bleibt im Metall verankert, der Glanz läuft darüber hinweg.

## Eisenerz V3 · Lichtstudie zur Abnahme

[Sonne](Asset-Skripte/Eisenerz-V3/Sonne.png) · [Burgkeller](Asset-Skripte/Eisenerz-V3/Keller.png) · [Fackel](Asset-Skripte/Eisenerz-V3/Fackel.png) · [Abbau](Asset-Skripte/Eisenerz-V3/Eisenerz-V3.mp4)

Die Farbe der Lichtquelle erscheint in den Reflexen. Im Schatten bleiben die schmalen Seiten dunkel. Den kurzen hellen Streifen aus der tatsächlichen Beleuchtung ableiten, damit Metall im Dunkeln nicht von selbst leuchtet.

## Erdreich V2 und helleres Eisen · Entwurf zur Abnahme

[Vorher](Asset-Skripte/Erdreich-V2/Vorher.png) · [Erdwand](Asset-Skripte/Erdreich-V2/Erdwand.png) · [Wiese](Asset-Skripte/Erdreich-V2/Wiese.png) · [Eisen](Asset-Skripte/Erdreich-V2/Eisen.png)

Motive über die Blockgrenzen malen, grosse und kleine Schnörkel mit ruhigeren Flächen abwechseln. Die erdigen Bereiche von Gras und Erde verwenden dieselbe Zeichnung.

### Grünes Schlüsselsteinerz V1 – Entwurf zur Abnahme
[Schiefer und Runen](Asset-Skripte/Schluesselstein-V1/Seite.png) · [Fackel](Asset-Skripte/Schluesselstein-V1/Erz.png) · [Bruch](Asset-Skripte/Schluesselstein-V1/Treffer3.png) · [Fund](Asset-Skripte/Schluesselstein-V1/Treffer4.png) · [Rucksack](Asset-Skripte/Schluesselstein-V1/Inventar.png)
Schmalere Fasen als beim Eisen. Geschichtete, teils unmarkierte Platten lassen Raum für die gleich breiten grünen Energiebahnen. Das Rohfragment hat einen freiliegenden grünen Kern zwischen zwei Schieferkappen. Der fertige Waldschlüssel schliesst den Kern räumlich ein.

### Schlüsselsteinerz V2 – zur Abnahme
[Detail](Asset-Skripte/Schluesselstein-V2/Detail.png) · [Bewegung](Asset-Skripte/Schluesselstein-V2/Energie.mp4) · [Fackel](Asset-Skripte/Schluesselstein-V2/Erz.png)
Rechteckige Silhouette, leicht geneigte Gruppen und einzelne Überlagerungen. Die Schichten dürfen sich gegeneinander verschieben. In den gleich breiten Rillen bewegen sich grüne bis gelbliche Lichtpunkte mit unterschiedlichem Tempo.

### Schlüsselstein V3
[Hand](Asset-Skripte/Schluesselstein-V3/Hand.png) · [Rucksack](Asset-Skripte/Schluesselstein-V3/Rucksack.png)
Schichten beim Erz und beiden Fundstücken nur dezent sichtbar halten. Die grüne Energie und die Silhouette prägen den ersten Eindruck.

### Eisenfund V1 – zur Abnahme
[Hand links](Asset-Skripte/Eisenfund-V1/Hand0.png) · [Hand rechts](Asset-Skripte/Eisenfund-V1/Hand1.png) · [Rucksack](Asset-Skripte/Eisenfund-V1/Rucksack.png)
Kompakte Stufenform, oben querliegendes Erzstück. Die Miniatur kommt direkt aus dem 3D-Modell.

### Laub V2 – zur Abnahme
[Vorher](Asset-Skripte/Laub-V2/AltFront.png) · [Nachher](Asset-Skripte/Laub-V2/NeuFront.png) · [Krone](Asset-Skripte/Laub-V2/NeuKrone.png)
Ein grosser weicher Würfel und einzelne kleine Blätter pro Gruppe. Zwischen den Gruppen sollen Stamm und Himmel sichtbar bleiben.

### Laub V3 – zur Abnahme
[Schräg](Asset-Skripte/Laub-V3/LaubBaum.png) · [Vorne](Asset-Skripte/Laub-V3/LaubFront.png) · [Hinten](Asset-Skripte/Laub-V3/LaubHinten.png)
Laub in der Höhe versetzt um den Stamm führen. Zwischen den Gruppen Holz sichtbar lassen.

### Laub V4 – zur Abnahme
[Gesamt](Asset-Skripte/Laub-V4/RingeBaum.png) · [Krone](Asset-Skripte/Laub-V4/RingeKrone.png)
Lockere versetzte Ringe auch ohne direkten Astkontakt. Weich gerundete Blattwürfel mit mehreren Grüntönen.

### Laub V5 – zur Abnahme
[Seite](Asset-Skripte/Laub-V5/SchirmLinks.png) · [Gesamt](Asset-Skripte/Laub-V5/SchirmBaum.png)
Vier Schirme, unten am breitesten. Jeder beginnt hoch am Stamm und wölbt sich zum Rand nach unten. Eigener kleiner Blattschopf an der Spitze.

### Laub V6 – zur Abnahme
[Drei gleich hohe Bäume](Asset-Skripte/Laub-V6/WildGruppe.png) · [Krone](Asset-Skripte/Laub-V6/WildKrone.png)
Vier Schirme mit wechselnder Dichte, einzelnen längeren Spitzen und kleinen Öffnungen.

### Laub V7 – zur Abnahme
[Baumgruppe](Asset-Skripte/Laub-V7/Wild7Gruppe.png) · [Spielerhöhe](Asset-Skripte/Laub-V7/Wild7Front.png)
Zwischenräume mit einzelnen versetzten Blattwürfeln zum Stamm hin überbrücken. Teilweise freie Sicht auf die Rinde erhalten.

### Laub V8
[Baumgruppe](Asset-Skripte/Laub-V8/Wild8Gruppe.png) · [Spielerhöhe](Asset-Skripte/Laub-V8/Wild8Front.png)
Vier Schirme mit etwas dichteren Zwischentrieben und sichtbarem Stamm.
