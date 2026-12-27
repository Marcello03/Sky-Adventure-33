# Sky Adventure · Projektdokumentation

[Roadmap](ROADMAP.md) · [Arbeitsregeln](AGENTS.md) · [Inselplan und Referenzen](INSELPLAN.md)

## Ausgangslage 0.3.0

Godot-Projekt mit GDScript, 1152 × 720 als eingestellter Viewport, GL Compatibility und Featurekennung 4.3. Die lokale Godot.app meldet 4.7.2. Der geprüfte Ordner ist kein Git-Arbeitsverzeichnis. Vor Änderungen einen reversiblen Ausgangsstand sichern. Die Angaben beschreiben eine statische Quellcodeprüfung. Spielbarkeit, Leistung und Export sind noch offen.

## Wie das Spiel startet

1. project.godot startet menu.tscn. menu.gd bietet zwei Expeditionen an und instanziiert main.tscn mit Inselname Sonnenriff und dem gewählten Speicherpfad.
2. main.tscn verwendet campaign.gd. Dieses erweitert survival.gd, das wiederum main.gd erweitert. Bei Änderungen zuerst die überschriebenen Methoden und ihre super-Aufrufe prüfen. Beispielsweise liegt die aktive Abbaulogik in survival.gd.
3. main.gd lädt vorhandene Blöcke oder ruft die Inselerzeugung auf. Danach folgen sichtbare Flächen, Objekte, Spielfigur und HUD. Die Kamera sitzt am Spieler mit 78° Sichtfeld. Die Außenansicht aus Referenz 3 ist kein vorhandener Kameramodus.
4. survival.gd ergänzt unter anderem Dekoration und Überlebenswerte. campaign.gd baut die Halle auf, setzt das Portal und stellt laufende Begegnungen wieder her.

## Zuständigkeiten im Code

| Bereich | Einstieg und Grenzen |
|---|---|
| Welt | starter_island.gd erzeugt Gelände, Lagune, Bäume und Ruinen. districts.gd ergänzt Höhlen, Werft und Expeditionen. Reisen versetzen die Figur innerhalb derselben Szene. |
| Voxel | main.gd verwaltet blocks nach Vector3i. StaticBody3D trägt cell und kind. voxel_mesh.gd erzeugt sichtbare Flächen und Rundungen. Änderungen an Form oder Kollision auch gegen Zielabfrage, Erz und Nachbarflächen prüfen. |
| Gestaltung | blocks.gdshader und art/soft/pigment_atlas.png bestimmen Blockoberflächen. forest.gd erstellt Pflanzenmodelle. reef_art.gd und vault_art.gd gestalten Insel und Halle. campaign.gd regelt Nebel und Umgebungslicht unter Tage laufend nach. |
| Figur und Inventar | survival.gd verwaltet Ausdauer, Gesundheit, Werkzeuge, neun Schnellplätze, Werkstationen, Tod und Rückkehr. adventurer_preview.gd ist die Vorschau. crafting.gd enthält Gegenstands- und Rezeptdaten. |
| Bedienung | interface.gd, field_skin.gd und pack_slot.gd liefern UI-Bausteine. Dialoge und Eingaben liegen auch in den drei geerbten Hauptskripten. |
| Abenteuer | campaign.gd steuert Schiff, drei Gilden, Handel, Lager, Schlüsselstein und Expeditionszustand. encounter.gd enthält Gegnerverhalten. salvage_drop.gd behandelt Beuteobjekte. |
| Multiplayer | In den geprüften Skripten keine RPC- oder ENet-Integration gefunden. Netzwerkmodell und Betriebsform offen. |

## Speichern und Risiken

Das Menü verwendet user://chronicle-slot-1.cfg und user://chronicle-slot-2.cfg. main.gd speichert Blockposition und Typ als Vector4i, dazu Inventar und platzierte Zellen. Die Unterklassen ergänzen Daten über _store_extra und _read_extra. Änderungen am Generator wirken deshalb primär auf neue Welten. Eine alte Welt erhält neue Terrainformen nicht automatisch.

**Risiko beim Laden.** _load_island() gibt sowohl bei fehlenden als auch bei bestimmten ungültigen Daten false zurück. Darauf folgt die Neuerzeugung. survival.gd ruft bereits beim Start _save_island() auf. So könnte ein defekter oder inkompatibler Stand überschrieben werden. Das ist ein Codebefund ohne reproduzierten Schaden. Auf isolierten Testdateien prüfen, ob fehlende, gültige und fehlerhafte Stände getrennt behandelt werden. Ziel bei Fehlern ist eine Meldung bei unveränderter Originaldatei.

## Wiederholbarer Spieltest nach Freigabe

1. In isolierter Umgebung den Editorimport prüfen. Projekt über das Menü starten. Testslot 1 öffnen und Slot 2 unberührt lassen.
2. Mit WASD laufen, Maus bewegen, Leertaste zum Springen und Umschalt zum Sprinten testen. Vom Start zur Lagune gehen. Bild und Framezeiten bei festgehaltener Auflösung erfassen.
3. Linke Maustaste zum Abbauen halten. Mit 1–9 oder Mausrad einen verfügbaren Block auswählen, rechts platzieren. Zellposition und Bestand vor und nach der Aktion vergleichen.
4. E für Interaktion oder Inventar, Escape für Inventar oder Schließen testen. Werkbank und ein verfügbares Rezept prüfen. Menü öffnen, fortsetzen und Bauzustand sowie Inventar vergleichen.
5. Bei Kampagnenänderungen zusätzlich Portal mit Schlüsselstein betreten und mit R zurückkehren. Bei Lichtänderungen Höhle, Werft und Startwiese prüfen. Pro Test Version, Gerät, Ergebnis und Abweichung festhalten.

## Entwicklungsprotokoll

### 001 · Bestandsaufnahme und visuelle Richtung

- Vier Nutzerbilder ausgewertet. Die Tagesansicht gibt die Landschaft vor, die Portalansicht liefert Nahdetails. Sonnenriff bleibt die erste spielbare Umgebung. „Quellinsel“ bezeichnet die Gestaltungsidee.
- AGENTS.md, ROADMAP.md und PROJEKT.md angelegt, INSELPLAN.md aktualisiert. Keine Änderung an Code, Assets, Projektkonfiguration oder Spielständen.
- Statisch geprüft auf macOS arm64. 86 unterschiedliche feste res://-Verweise in Skripten, Szenen, Shadern und Projektdatei gefunden, alle Ziele vorhanden. Dynamisch zusammengesetzte Pfade, Import, Shaderkompilierung, Laufzeit und FPS sind damit nicht geprüft.
- Entscheidung für einen sichtbaren Abschnitt vor dem Technologievergleich. Bestehende Shader und die Lagune erlauben eine kleine erste Änderung. Das Risiko beim Laden erfordert isolierte Tests.
- **Freigabe offen.** Dokumentation abgeschlossen. Vor der ersten Spielimplementierung Zustimmung zu M1 einholen. Kein Architekturwechsel beschlossen.

### 002 · M1 – Sonnenriff, erste spielbare Grafikfassung

- Nutzer hat die Umsetzung freigegeben. Grundlegende Architekturänderungen und destruktive Eingriffe bleiben zustimmungspflichtig. Ausgangsstand als geprüftes ZIP unter .backups/sonnenriff-before-m1.zip gesichert.
- blocks.gdshader verändert Graszipfel, Erdtöne und den Hauptweg. Der Weg bleibt technisch Mauerstein, auch wenn er wie ein festgetretener Pfad aussieht. forest.gd, art/grass_blades.gdshader und survival.gd ergänzen gefaltete Blätter, drei Blumengruppen und kantigere Baumkronen. voxel_mesh.gd erlaubt weniger Segmente für Blattkanten. Terrain behält vier Segmente.
- reef_art.gd ersetzt vier ferne Kegel durch gebündelte Inselmodelle ohne Kollision. main.gd und art/reef/sky.gdshader ändern Licht, Himmelsfarben und Wolkenbewegung. art/reef/water.gdshader verwendet den Abstand zur Lagunenmitte als Näherung für die Wassertiefe. Diese Färbung folgt noch keinem Umbau des Ufers.
- Godot 4.7.2, Compatibility, Apple M3, 1152 × 720, separate Projektkopie mit eigenem user://. Über das Menü neu gestartet und einen vor der Änderung angelegten Teststand geladen. 16.470 Blöcke beim Start. In einem zweiten Slot per Zielabfrage Erde bei (0,1,8) gesetzt, Bestand von 6 auf 5, Menü und Neuladen bestätigen Zelle und Bestand. Direkter Aufruf von _break_block entfernte die Zelle, Speichern ohne Fehler. Kein vollständiger Schlag- oder Craftingtest. Automatische W-Eingabe mit gesteuerter Blickrichtung bis zur Lagune, zusätzliche Sichtprüfung von Werft und Halle.
- Erste Testfassung meldete zwei Skriptfehler. Beide behoben, abschließender Spieltest ohne Skriptfehler. Je 60 Frames bei ruhender Kamera am Ufer ohne VSync im Mittel 8,48 ms vorher, 12,14 ms im ersten Grafikdurchlauf und 8,63 ms nach Vereinfachung. Einzelmessungen ohne Export, kein Nachweis des 1080p-Ziels.
- Vergleichsbilder in Verlauf/M1, before0 und final0 am Start, before3 und final3 am Ufer. Nächster Vorschlag nach Bildabnahme ist eine abwechslungsreichere Uferlinie mit Felsgruppen und leichterem Ausstieg. Vor weiterer Weltgenerierung den Ladefehlerfall isoliert prüfen.
- Stumme 6-Sekunden-Aufnahme des Testlaufs unter Verlauf/M1/Sonnenriff.mp4, 30 Bilder pro Sekunde. Die Aufnahme ist keine Leistungsmessung.

### 003 · Referenzrecherche und gemeinsame Bildsprache

Vier Galerieseiten, ausgewählte Modellansichten, Technikbericht, Interviews und Nutzerbilder ausgewertet. [Gestaltungsleitfaden](GESTALTUNG.md) mit Quellen, Motiven, Spielabläufen und Prüfaufgaben angelegt. AGENTS.md und ROADMAP.md verweisen darauf. Vorschlag für den nächsten sichtbaren Vergleich ist die Lagunenruine. Keine Spieländerungen, keine importierten Fremdassets. Lokale Dokumentlinks geprüft. Freigabestand aus 002 bleibt bestehen.

### 004 · M2.1 – Lagunenruine und Schutz vor Überschreiben

- Ausgangsstand in .backups/pre-lagune.zip gesichert und Archiv geprüft. Die vorhandene project.godot nennt inzwischen 4.7 und GL Compatibility. Beide Einstellungen unverändert gelassen.
- Fehler mit einer eigens erzeugten cfg mit leeren Block- und Inventarlisten reproduziert. Vorher änderte sich der Datei-Hash beim Start. Jetzt sperrt menu.gd ungültige Grunddaten. main.gd unterscheidet fehlende und fehlgeschlagene Spielstände, blockiert Speichern bei Ladefehler und bricht mit survival.gd und campaign.gd den Aufbau ab. Hash im Wiederholungstest unverändert. Keine allgemeine Reparatur oder vollständige Validierung aller Zusatzfelder.
- starter_island.gd öffnet bei neuen Expeditionen die Mauer zur Truhe und legt eine breitere Stufe zum südlichen Ufer an. Bestehende Welten behalten ihre Blockdaten. terraces.gd erzeugt Beschläge, Ranken, Felsen und Blüten pro Trägerblock. Farbige Raute in island_props.gd verbindet Truhe und Pfeiler. Schmuck ist rein visuell. Zwei lose Kiesel und ein Huhn wurden vom Wasser aufs Land versetzt.
- reef_art.gd, art/reef/water.gdshader und blocks.gdshader bilden Wasserlinie und feuchten Kalkstein ab. survival.gd aktualisiert beim Blockwechsel auf Wasserhöhe eine lokale Belegungsmaske. Die Wasserebene bleibt fest begrenzt. Es gibt keine Flutsimulation.
- Isolierte Godot-4.7.2-Kopie, Compatibility, Apple M3, 1152 × 720. Menü mit separaten Slotnamen, neues Spiel, älterer M1-Teststand mit 16.470 Zellen. Im neuen Slot W und Leertaste zum Ausstieg, Erreichbarkeit der Truhe per Sichtstrahl, Setzen, Laden und direkter Blockabbau geprüft. Nach Entfernen des Pfeilerblocks war das zugehörige Relief gelöscht. Beim Abbau der Stufe wechselte das Maskenpixel von 1 auf 0. Keine persönlichen Spielstände zum Testen verwendet. 60 Frames am Ufer im letzten Lauf im Mittel 10,39 ms. Kein Full-HD-Benchmark.
- [Ufer neu](Verlauf/M2/lagoon3.png) · [Wasserhöhe](Verlauf/M2/lagoon5.png) · [Bestehender Spielstand](Verlauf/M2/lagoonlegacy.png) · [Truhe](Verlauf/M2/lagoonchest.png) · [Testprotokoll](Verlauf/M2/test.log)
- Nächster Vorschlag ist ein direkter Lichtvergleich aus denselben Blickwinkeln. Keine dauerhafte Umstellung des Renderers beschlossen.

### 005 · M2.2 – Licht und Tiefentor

- [Vergleich mit Regler](Verlauf/M2.2/Vergleich.html) und Rohmessungen für [vorher](Verlauf/M2.2/Vorher.log), [aktuelles Spiel](Verlauf/M2.2/Spiel.log) und [Forward+](Verlauf/M2.2/ForwardFinal.log). Vorherstand im geprüften Archiv .backups/pre-licht.zip.
- main.gd aktiviert SSAO, abgestimmte Farbkorrektur und zwei Schattenbereiche bis 31 Einheiten. campaign.gd und main.gd teilen die Nebeldichte im Freien. art/reef/sky.gdshader richtet den Lichtschein zur Sonne aus. Compatibility bleibt aktiv. Nur bei separatem Forward+-Start kommen unter anderem Volumennebel, Filmic-Tonemapping und ein abweichender Sonnenwinkel für die Schattenweichheit zum Einsatz. Beide Profile wurden auf ihre Bildwirkung abgestimmt. Der Vergleich isoliert daher keine einzelnen GPU-Kosten.
- reef_art.gd, vault_art.gd und art/reef/gate.gdshader ergänzen bernsteinfarbene Lampen, Licht vom aktiven Tor, einen Wirbel und eine freie Sicht auf die Beschriftung. campaign.gd zeigt den Zustand vor dem Reisen bereits bei vorhandenem Schlüsselstein an. E bleibt Reiseaktion. Ein Schlüsselstein im Testinventar, Neuladen mit aktivem Tor, Reise, Bestand null, Rückkehr, Tor geschlossen und Speichern geprüft. Der alte aktive Effekt wurde für das Vergleichsbild direkt eingeschaltet.
- [Messskript](Verlauf/M2.2/licht.gd) in separater Arbeitskopie mit isoliertem Projektname M1-qB8KNe und Menüpräfix licht-m22-. Start mit Godot 4.7.2, --disable-vsync --rendering-method gl_compatibility bzw. forward_plus --script licht.gd -- Spiel bzw. ForwardFinal. Vorherlauf auf gesicherten Spielskripten mit identischem Schwenk und direkter Toraktivierung. Apple M3, 1152 × 720, 16.468 Zellen, je drei Schwenks à 120 Frames nach Aufwärmen am Ufer. Mittelwert der jeweiligen Laufmittel und der jeweiligen 95. Perzentile in ms pro Bild. Vorher 12,67 / 23,68. Aktuell 11,96 / 19,08. Forward+ 16,67 / 17,76. Die Nähe von Metal zu 60 Hz kann durch die Bildausgabe bedingt sein. Kein Nachweis einer GPU-Grenze. Die 1080p-Abnahme und die längere Laufroute stehen aus.
- Entscheidung für Compatibility wegen stärkerer Fernkonturen und niedrigerer mittlerer Bildzeit. Forward+ hat im Kurztest gleichmäßigere Bildzeiten. Keine dauerhafte Umstellung. Nächstes Bildziel sind zwei klar unterscheidbare Baumformen am Startweg.

### 006 · M2.3 – Waldsaum

- [Sechs Bildpaare](Verlauf/M2.3/Vergleich.html) und [Rundgang](Verlauf/M2.3/Wald.mp4), 10 Sekunden ohne Ton. Gesicherter Ausgangsstand .backups/pre-wald.zip.
- Das [Stylized Tree Pack von Quaternius](https://quaternius.com/packs/stylizedtree.html) als Alternative geprüft. Für einzeln abbaubare Kronen und Äste verwenden wir weiter eigene Teilmodelle. Kein externes Asset importiert. canopy.gd erzeugt breite Blattfächer in Grün und Bernstein sowie spitze Zedern mit eigener Spitze. art/canopy.gdshader nutzt UV-Werte für Blattfarbe und Windstärke. forest.gd und art/cedar_surface.gdshader formen gegabelte Äste, Wurzeln und längs gemaserte Rinde. survival.gd verteilt Farne und ordnet natürlichen Laubzellen die regenerierten Kronenformen zu. Spielerlaub behält das bisherige Modell. Blockpositionen, Box-Kollision und Speicherformat bleiben erhalten. Blattspitzen können über die Zielzelle hinausragen.
- Isolierte Kopie auf Apple M3, Godot 4.7.2 Compatibility, 1152 × 720. Im [Funktionstest](Verlauf/M2.3/Test.log) 42 Farne, Abbau über _apply_impact mit Steinaxt an Laub und Stamm, ein Beuteobjekt, beide Zellen nach Laden entfernt, Vergleichszelle der Zeder unverändert. Portalreise und Rückkehr erfolgreich. Nachfolgend Rindenkontrast abgeschwächt und Farnplätze an Stationen ausgeschlossen. Letzter Bildtest mit älterem Teststand, Videolauf mit neuem Slot.
- [Kontrolle](Verlauf/M2.3/Kontrolle.log) und [neue Fassung](Verlauf/M2.3/WaldNeu.log) mit [Messskript](Verlauf/M2.3/wald.gd), gleicher Testslot, 16.468 Blöcke, drei Schwenks zu je 120 Frames. Mittel der Laufmittel 18,92 und 19,13 ms, mittleres 95. Perzentil 27,97 und 28,61 ms. Früher erster Lauf mit frischem Slot bei 6,90 ms ließ sich beim Kontrolllauf nicht reproduzieren. Kein belastbarer Geschwindigkeitsgewinn. Andere Kameraroute als M2.2. Die Full-HD-Abnahme bleibt offen.

### 007 · M2.4 – Lichtere Baumkronen

- Auf dem hochgeladenen Bild mit Turm und Brunnen lassen sich zwischen einzelnen Laubgruppen Stamm und Himmel erkennen. Ergänzende [Alpha-Referenz](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/). Eigene Umsetzung in canopy.gd mit schmalerem Kern und vier statt fünf seitlichen Büscheln. forest.gd variiert die Breite stärker und zieht Randstücke zur ursprünglichen Nachbarschaft. survival.gd reicht dafür die vorhandenen Baumdaten weiter. Keine neuen Assets. Boxen bleiben unverändert und können im lichteren Laub freie Stellen mit erfassen. Sicherung .backups/pre-kronen-eiM8U0.zip.
- [Sechs Bildpaare](Verlauf/M2.4/Vergleich.html) und Einzelbilder beim Schwenk geprüft. [Test](Verlauf/M2.4/Test.log) über Menü mit isoliertem Kronen-eiM8U0 und wald-Präfix, Abbau von Laub und Stamm, Laden, stabile Nachbarzelle und Portalrundreise erfolgreich.
- [Messung](Verlauf/M2.4/Messung.log) mit [Skript](Verlauf/M2.4/wald.gd), Apple M3, Godot 4.7.2 Compatibility ohne VSync, 1152 × 720, je drei Schwenks à 120 Frames. Mittel 17,66 auf 17,68 ms, p95 im Schnitt rund 25 ms bei beiden. Primitive pro Bild rund 515.000 auf 500.000, Zeichenaufrufe rund 6570. Lauf 4 nur Diagnose ohne Sonnenschatten, neu 3788 Aufrufe und 12,34 ms. Bei Alt zusätzlich vier Bildaufnahmen in Lauf 4, daher keinen direkten Vergleich dieser Läufe verwenden. Eine Schattenstufe und kürzere Reichweiten brachten in Einzelversuchen wenig. Beide Stufen und 31 Einheiten beibehalten. Keine Full-HD-Abnahme.

### 008 · M2.5 – Gelände wirft abschnittsweise Schatten

- [Messung](Verlauf/M2.5/Messung.log) und [Testskript](Verlauf/M2.5/wald.gd). Apple M3, Godot 4.7.2 Compatibility ohne VSync, isolierte Kopie Schatten-qmXAIb, wald-Präfix, Start über Menü, 16.468 Blöcke. Nach einem Lauf mit eingefrorenen Zählern pro Bild auf frame_post_draw gewartet. Nur korrigierte Läufe ausgewertet. Basis 1–3 mit Sonne, 4–7 jeweils eine Gruppe ohne Schatten, 8 ohne Sonnenschatten. Differenzen grob 1.450 Aufrufe für Gelände, 260 für Holz, 480 für Laub, 650 für übrige Meshes. Einzelwerte schwanken.
- main.gd und terrain_shadows.gd bündeln mit Godots ArrayMesh die Schatten statischer Blöcke je 8 × 8 × 8 Zellen mit zwei statt vier Rundungsschritten. Nach Änderungen nur betroffene Abschnitte am Ende des Verarbeitungsschritts erneuern. Holz, Laub und temporäre Expeditionen behalten individuelle Schatten. Keine Änderung an sichtbaren Modellen, Schattenreichweite, Kollision oder Speicherformat. Rückweg über .backups/pre-schatten-qmXAIb.zip für main.gd. Neue Hilfsdatei ist dann ungenutzt.
- [Bildvergleich](Verlauf/M2.5/Vergleich.html), Startblick und Einzelbilder im Schwenk kontrolliert. Kleine Abweichungen an Rundungen möglich. Beim kurzen Wackeln nach einem Treffer bleibt der Geländeschatten an seiner Grundposition. Testlauf mit 20 programmierten Platzierungen und 20 Entfernungen über die Grenze zwischen x = −1 und 0 prüft Flächenmasken und Freigabe. Abbau von Laub und Stamm über Trefferlogik, erneutes Laden, Portalreise und Rückkehr erfolgreich.
- 1152 × 720, je 3 × 120 Bilder, Basis gegen Neu. Zeichenaufrufe im Mittel 6569 → 5195, Bildzeit 17,54 → 16,08 ms, Mittel der 95. Perzentile 24,91 → 24,00 ms. Etwas mehr gezeichnete Primitive durch gröbere Sichtbarkeitsprüfung. Keine stabilen 60 FPS. Bei Neu und Test ist Lauf 4 die Diagnose ohne Sonnenschatten. Test enthält zusätzliche Aufnahmen und wird nicht für den Leistungsvergleich verwendet.
- Zusatzmessung mit --resolution 1920x1080 und wald-hd-Präfix. HD mit Standard-Seitenverhältnis ergibt 1728 × 1080 Bildinhalt. FullHD mit window/stretch/aspect="expand" ausschliesslich in der Testkopie liefert [1920 × 1080 Pixel](Verlauf/M2.5/FullHDStart.png), 19,28 ms im Mittel, rund 52 FPS. Keine Änderung der Fensterkonfiguration im Spiel.

### 009 · M2.6 – Erste gemeinsame Gestaltung für die Spielleiste

- Visuelle Qualität vor weiterer Leistungsarbeit priorisiert. survival.gd bindet voyage_belt.gd als eigene Godot-Zeichnung ein. Acht Herzen, zehn Energiesegmente, Messingfassung und Türkisrauten. Werte im Rucksack bleiben numerisch. Keine neuen Fremdinhalte. Sicherung .backups/pre-hud-ivI7.zip.
- [Vorher](Verlauf/M2.6/Alt0.png), [nachher](Verlauf/M2.6/Neu0.png), [reduzierte Werte](Verlauf/M2.6/Neu8.png). Godot 4.7.2 Compatibility, M3, 1152 × 720, Menü in isolierter Kopie Hud-ivI7 mit hud-Präfix. [Test](Verlauf/M2.6/check.gd) setzt Auswahl 1, 2 und 9 sowie Leben und Energie direkt. Startkamera identisch, Weltanimation läuft. Keine vollständige Bedienprüfung oder Abnahme anderer Auflösungen. Die Leiste setzt acht Lebenspunkte und neun Fächer voraus. Modell- und Icon-Arbeit steht aus.

### 010 · Vorbereitung der Werkbank

Bestandsmodell und Stationskollision geprüft. [Arbeitsablauf](ASSET_WORKFLOW.md) dokumentiert. Godot vorhanden, Blender nicht gefunden. Installation, Exportprobe und Modellierung offen. Keine Änderung am Spiel.

### 011 · M2.7 – Werkbankvarianten

Blender 5.3.1 lokal geprüft. Original-GLB eingelesen. [Eigene Modellquelle](Produktion/Werkbank/build.py) erzeugt Kupferhain und Windwerft mit editierbaren .blend und GLB unter Produktion/Werkbank, per .gdignore getrennt. Erneuter Skriptlauf überschreibt gleichnamige Varianten, manuelle Bearbeitungen separat sichern. Keine Fremdassets hinzugefügt.

[Test](Verlauf/M2.7/test.gd) in Kopie Bench-BSSLJH mit bench-Präfix, GLBs ins Testprojekt gelegt, Godot 4.7.2 Compatibility M3, 1152 × 720 über Menü. Zusätzliche Station am Weg, bestehende Flamme, zwei feste Kameras. [Bestand](Verlauf/M2.7/Alt0.png), [Kupferhain](Verlauf/M2.7/Kupferhain0.png), [Windwerft](Verlauf/M2.7/Windwerft0.png). Werkzeugwand aus Distanz klarer. Formstudien mit einfachen Materialien. Rückwand überragt Stationsbox. Keine Kollisions-, Leistungs- oder Craftingabnahme, Hauptspiel unverändert.

### 012 · M2.8 – Windwerft im Spiel

Auswahl B umgesetzt. Produktion/Werkbank/finish.py erstellt aus Windwerft.blend die editierbare Windwerft_02.blend und eine zusammengefasste GLB für art/soft. Blender 5.3.1. survival.gd ersetzt die rotierenden Flammenwürfel nur an der Werkbank durch modelliertes Leuchtglas ohne zusätzliche Lichtquelle. Werkzeughalter, Kompasszeichnung und Stift ergänzt. Tisch und Rückwand getrennt kollidierbar. Alte GLB erhalten, Sicherung .backups/pre-werft-f1X9hU.zip.

[Spielbild](Verlauf/M2.8/Werft0.png) und [Distanz](Verlauf/M2.8/Werft1.png). [Test](Verlauf/M2.8/test.gd) über Menü in Werft-f1X9hU, bench-Präfix, Godot 4.7.2 Compatibility M3 1152 × 720. Startwerkbank erreichbar, Strahlen auf Tisch und Rückwand erfolgreich. Mit Testzutaten Steinschwert über _craft hergestellt, Schwert und Station nach Laden vorhanden. Steinaxt bleibt Handrezept. Kein manueller Klicktest, keine Messung bei vielen Stationen. Materialien weiterhin einfache Farben.

### 013 · M2.9 – Materialien der Windwerft

[Blender-Skript](Produktion/Werkbank/materials.py) erzeugt aus der Quelle 02 einen eigenen, reproduzierbaren 2048 × 512 Farbatlas für acht Materialien. Lokale UV-Ausrichtung entlang langer Bauteile, Maserung, Astaugen, feine Kerben und Materialrauheit. Windwerft_03.blend mit gepacktem Atlas und GLB exportiert. Blender 5.3.1 konnte die Systemvorschau nicht schreiben, Modell und Textur erfolgreich exportiert. Godot extrahiert den Atlas nach art/soft. Rückweg über Windwerft_02.glb in survival.gd.

[Vorher](Verlauf/M2.8/Werft0.png) · [Nachher](Verlauf/M2.9/Werft0.png) · [Abstand](Verlauf/M2.9/Werft1.png). [Skripttest](Verlauf/M2.9/test.gd) im Menü mit Holz-JhiQBU und holz-Präfix auf M3, Godot 4.7.2 Compatibility 1152 × 720. Ausschnitte des 60-Bilder-Schwenks geprüft. Von links verdeckt der benachbarte blaue Block die Station teilweise. Kein kontinuierlicher Flimmertest. Erreichbarkeit, beide Kollisionsstrahlen, Steinschwert über Rezeptfunktion und Neuladen mit Station und Schwert erfolgreich.

### 014 · M3.1 – Inventar und Herstellung

Die gelieferten Alpha-Bilder zeigen Materialkontraste zwischen Rucksack und Station, grosse Symbole und eine sichtbare Welt. Eigene Umsetzung in expedition_skin.gd und survival.gd mit Godot Controls, Ledernaht, Messing und Windrauten. Rezeptkosten zeigen Bestand und Bedarf. Türkis markiert vollständige Rezepte, Fehlmengen erscheinen zusätzlich als Text. Herstellen zieht die Zutaten einmal direkt aus dem Bestand ab. Manuelles Einlegen markiert die Zutaten optional. Material, Bauen und Ausrüstung sind Ansichtsfilter. crafting.gd enthält Verwendungshinweise und nutzt das aus Windwerft_03 gerenderte art/items/werft.png mit Mipmaps. [Renderer](Produktion/Werkbank/render_icon.gd) in einer Kopie ausführen, er überschreibt das Symbol. Keine Fremdassets oder Änderungen am Speicherformat. Sicherung .backups/pre-pack-AccPkn.zip.

[Vorher](Verlauf/M3.1/Alt.png) · [Nachher](Verlauf/M3.1/Inventar.png) · [Voller Rucksack](Verlauf/M3.1/Full.png) · [Werkbank](Verlauf/M3.1/stone_sword.png). [Prüfskript](Verlauf/M3.1/check.gd) nur in separater Kopie mit isoliertem Benutzerverzeichnis und neuem pack-Präfix. M3, Godot 4.7.2 Compatibility 1152 × 720, Pack-AccPkn, pack-v3-, Menüplatz 1. Alle 16 Rezepte in 1023 × 584, Rucksack mit 35 Typen und Scrollbereich. Filter, simuliertes Drücken der Herstellung, vier Bretter für eine Werkbank, Abbruch bei Mangel, Einlegen, Drop-Handler Platz 9 und Laden bestanden. Kein kompletter Mausziehweg und keine anderen Auflösungen geprüft. Beispielbestand im Test erzeugt.

### 015 · M3.2 – Vorstudie zur Egoansicht
[Testszenario](Verlauf/M3.2/blick.gd) in Blick-zezrU3, blick-Präfix, Menü, M3 Godot 4.7.2 Compatibility, 1152 × 720. [Basis](Verlauf/M3.2/Basis.png), [Zoom](Verlauf/M3.2/Zoom.png), [Paar](Verlauf/M3.2/Paar.png), [Eng](Verlauf/M3.2/Eng.png), [Favorit](Verlauf/M3.2/Mitte.png). 78 bzw. 68 Grad mit normaler Spitzhacke und mit 1,38-fach skaliertem Paar. Favorit 73 Grad mit breiterem Griffabstand. Rein visuell, linke Hand gespiegelt, kein zweiter Eingabekanal. Gurt und Hauptspiel unverändert.

### 016 · M3.2 – Zwei spielbare Hände

[Start](Verlauf/M3.2/Spiel/Start.png) · [Waffen](Verlauf/M3.2/Spiel/Paar.png) · [Fackel](Verlauf/M3.2/Spiel/Licht.png) · [Inventar](Verlauf/M3.2/Spiel/Gurt.png)

- survival.gd führt zwei Halterungen, getrennte Animationen, Zielbindung und Schlagzeiten. Gemeinsame Energie und Inventarbestände. Das Sichtfeld beträgt 73 Grad, Werkzeugmodelle erscheinen um 38 % vergrössert. Die linke Hand ist gespiegelt. Schmalere Fackelflammen und Metallfassung. campaign.gd wertet die Platzierung der jeweiligen Hand aus. voyage_belt.gd zeigt Fokus in Gold und zweiten Platz in Türkis.
- Linke bzw. rechte Maustaste benutzt den jeweiligen Gegenstand. Leere Hand oder Werkzeug zum Schlagen und Abbauen halten. Essen und Platzieren per Einzelklick. Q wechselt den Fokus für die Belegung, Zahlen 1–9 und Rad wählen den Platz, X tauscht, 0 leert die Verknüpfung ohne Verlust. E interagiert, Esc öffnet das Inventar. Dort stehen Handwahl, Tausch und Leeren auch als Schaltflächen bereit. Bei Auswahl des gegenüberliegenden Platzes tauschen die Hände. Neue Funde belegen nur freie, nicht gewählte Plätze automatisch.
- Optionale Angabe survival/hands speichert gewählten Platz, zweiten Platz und Fokus bei regulärer Speicherung. Fehlt sie, gilt rechts 1 und links 6. Der bisherige Neunergurt bleibt erhalten. Sicherung .backups/pre-hands-gfqGKQ.zip.
- [Automatisierter Test](Verlauf/M3.2/Spiel/test.gd) in separater Kopie Hands-gfqGKQ mit frischem dual-c-Präfix über Menüplatz 1, Godot 4.7.2 Compatibility auf M3 bei 1152 × 720. Simulierte Eingaben für Q, X, Rad und Zahlen. Essen links, Schutz vor doppelter Nutzung eines Einzelstücks, gleichzeitiges Ausholen und Abbruch einer Seite beim Wechsel, links Erde gesetzt und rechts abgebaut. Nach Laden Fackel links und Spitzhacke rechts. Danach Testschlüssel im isolierten Spielstand entfernt und Standardzuordnung beim Laden bestätigt. In Testexpedition Wächter für Zieltest fixiert, Eisenschwert rechts und links reduzierte Leben von 15 auf 11 und 7. Rückkehr, Leeren und Aufheben bestanden. Keine echten Nutzerstände geöffnet. Testausrüstung nur in der Kopie.
- Noch offen sind Balancing beidhändiger Dauerangriffe, Durchdringungen an engen Wänden und der Test mit physischer Maus. Das Eisen wirkt im Sonnenlicht sehr hell.

## M3.3 · Sonnenriff und die Sturmstahl-Schmiede

**Referenz und Entscheidung.** [Alpha-Spielbericht](https://mmohuts.com/news/skysaga-alpha-impressions) beschreibt Ausrüstung aus unterschiedlichen Rohstoffen und die Arbeit an Stationen. [Spielübersicht](https://mmos.com/review/skysaga) und zugelieferte Ambossansicht zeigen das Zusammenspiel von Händen, Rucksack und Rezepten. [Alpha 9](https://mmos.com/news/skysaga-alpha-9-brings-lumostone-new-gear-new-block-types) belegt Änderungen an Kampf und Ausrüstung. Kein vollständiger Rezeptkatalog. Für Sonnenriff sind Materialstufen, Werte, Formen und Rezepte eigene Entwürfe. Die Wahl zwischen Portalreise und Aufwertung gibt dem Fragment einen zweiten Zweck.

**Bedienung.** Esc öffnet den Rucksack. Oben die Station zur Vorschau wählen. Mit E vor der tatsächlichen Station arbeiten. Am Schmelzofen zwei Eisenbarren und ein Schlüsselsteinfragment zu einem Sturmstahlbarren verbinden. Drei Fragmente für den nächsten Schlüsselstein zurücklegen. Am Amboss ein Eisenwerkzeug und einen Sturmstahlbarren zur Aufwertung verbrauchen. Bei der letzten Kopie folgt die Gurtbelegung dem neuen Werkzeug. Der Schuppenharnisch ist alternativ zur Gilde am Amboss aus vier Eisenbarren und zwei Federn herstellbar. Schutz bleibt passiv im Rucksack, ohne Stapelbonus.

| Material | Schwertschaden | Spitzhacke auf Erz | Axt auf Holz |
|---|---:|---:|---:|
| [Stein](Verlauf/M3.3/Stein.png) | 3 | 3 Schläge | 3 Schläge |
| [Eisen](Verlauf/M3.3/Eisen.png) | 4 | 2 Schläge | 2 Schläge |
| [Sturmstahl](Verlauf/M3.3/Sturm.png) | 5 | 1 Schlag | 1 Schlag |

Die Steinaxt braucht jetzt drei statt zwei Schläge. Rezeptkatalog, Werte, Modelle und Symbole in crafting.gd. survival.gd steuert Vorschau, Handmodelle, Abbau und Aufwertung. campaign.gd nutzt die Schwertwerte, salvage_drop.gd dieselben Modelle als Beute. IDs der sechs vorhandenen Geräte und Speicherformat bleiben erhalten. Code vor Umbau in .backups/pre-arsenal-AwqV3t.zip.

**Herstellung der Grafik.** Eigene Blender-Modelle in Produktion/Arsenal/Sonnenriff.blend, erzeugt mit forge.py in separatem Blender-Prozess 5.3.1 (setzt die Szene zurück). Zehn GLB nach art/arsenal übernommen, Icons über Produktion/Arsenal/icons.gd aus den Modellen gerendert. Keine neuen Fremdassets. Hinweis zum Blender-Vorschaubildcache ohne Auswirkung auf die importierten Modelle.

**Prüfung.** [Testskript](Verlauf/M3.3/test.gd) in isolierter Kopie mit eigenem user:// Arsenal-AwqV3t und frischem Präfix kit-d-, Start über Menüplatz 1. Godot 4.7.2 Compatibility, Apple M3, 1152 × 720. Gleiche Startansicht für drei Werkzeugsätze, zusätzlich [Höhlenwand](Verlauf/M3.3/Hoehle.png), [Vorschau](Verlauf/M3.3/Vorschau.png) und [Amboss](Verlauf/M3.3/Aufwerten.png). Herstellung mit Testmaterial, fehlendes Fragment, gesperrte Vorschau, Aufwertungen, Handzuordnung, Schutz (8 auf 6 bei drei Schaden), Neuladen, Beutemodelle und simulierte Treffer auf Erz, Holz und Fragment bestanden. Fixierter Kupferwächter nach einem echten Angriff über die Handlogik von 15 auf 10, Rückkehr erfolgreich. Vier Skripte und art/arsenal mit Testkopie abgeglichen. Kein Zugriff auf Nutzerspielstände. Offen bleiben Rohstoffbalance im natürlichen Durchlauf, Bedienung mit physischer Maus, Langzeitperformance und Rüstung am Charakter.

## M3.4 · Gezeitenrüstung, Schild und Riffbrecher

[MMOs](https://mmos.com/review/skysaga) belegt zwei gleichzeitig verwendbare Gegenstände. Die vier kleinen Ausrüstungsfelder orientieren sich an den bereitgestellten Spielbildern. Die gemeinsame Belegung folgt der Spielerbeschreibung. Keine gesicherte Zuordnung zu einem bestimmten Alpha-Build. Eigene Modelle, Ausrüstungsarten, Werte und Rezepte. Verschiedene historische Entwicklungsstände sind als Referenz willkommen.

**Bedienung und Herstellung.** Esc öffnet die Ausrüstung. Ein Klick auf das Rüstungsteil im Rucksack oder auf dessen Feld unter der Figur schaltet es um. Rechts am Gurt bleiben die vier Symbole sichtbar. Gedämpfte Felder sind inaktiv. Die Teile bleiben im Inventar, mehrere Exemplare erhöhen den Bonus nicht. Einlagerung des letzten Stücks und Tod entfernen den Bonus.

| Teil | Station und Zutaten | Wirkung |
|---|---|---|
| Flügelhelm | Amboss, 3 Eisenbarren und 1 Feder | Ab 3 Gegnerschaden einen Punkt abziehen |
| Schuppenharnisch | Amboss, 4 Eisenbarren und 2 Federn | Einen Punkt Gegnerschaden abziehen, zusammen mit Helm mindestens 1 Restschaden |
| Sturmmanschetten | Amboss, 2 Eisenbarren und 1 Sturmstahlbarren | Schwert und Hammer benötigen 5 Energie weniger |
| Federstiefel | Amboss, 2 Eisenbarren und 3 Federn | 2 m zusätzliche sichere Fallhöhe |
| Gezeitenschild | Werkbank, 4 Bretter und 2 Eisenbarren | Mit der zugehörigen Maustaste 0,85 s lang einen frontalen Treffer abfangen, 24 Energie |
| Riffbrecher | Amboss, 2 Sturmstahlbarren und 3 Stöcke | Beide Hände, 7 Schaden, 32 Energie, ein Schlag auf Stein oder Mauerstein. Erz erfordert weiter eine Spitzhacke |

Beide markierten Gurtfelder zeigen denselben Hammer. Die zweite Verknüpfung bleibt darunter erhalten. Beide Maustasten führen denselben Schlag aus. Q und X sind währenddessen gesperrt. Mit 0 lösen oder einen anderen freien bzw. belegten Platz wählen. Die Rüstung ist am rotierenden Reisenden im Rucksack sichtbar. Die Handschuhe der Egoansicht sind weiterhin das bisherige Griffmodell.

**Dateien.** crafting.gd enthält Katalog und Rezepte. survival.gd verwaltet Hände, Inventar, Schutzteile, Energie und Fallhöhe. encounter.gd übergibt die Angreiferposition, campaign.gd berechnet Block und Schaden. adventurer_preview.gd und voyage_belt.gd zeigen die Ausrüstung. Zusätzliches optionales Speicherfeld survival/worn. Fehlt es, wird ein vorhandener Harnisch angelegt. Sicherung .backups/pre-ward-oaa2oh.zip. Eigene sechs Modelle in Produktion/Gezeiten mit ward.py und Gezeiten.blend (Blender 5.3.1, separater Prozess mit leerer Szene). GLB und gerenderte Icons in art/ward. Blender konnte das Cache-Vorschaubild nicht schreiben. Die Quelldatei und GLB wurden gespeichert. Nach Trennung der Blender-Quelle vom Spielimport wurden die Modelle fehlerfrei in Godot geladen.

**Prüfung.** [Skript](Verlauf/M3.4/test.gd) und [Protokoll](Verlauf/M3.4/trial2.log). Separate Godot-Kopie Ward-oaa2oh, kit-b-, Menüplatz 1, Godot 4.7.2 Compatibility, Apple M3 bei 1152 × 720. Vergleich aus Spielerhöhe mit fester Blickrichtung. [Rucksack](Verlauf/M3.4/Gear.png), [Hammer](Verlauf/M3.4/Heavy.png), [Ausholen](Verlauf/M3.4/Windup.png), [Schlag](Verlauf/M3.4/Swing.png), [Schild](Verlauf/M3.4/Shield.png) und [Block](Verlauf/M3.4/Guard.png). Nach erster Sichtung Schild verkleinert, Hammerschwung korrigiert und Treffertext vom Waffennamen getrennt. Zweiter Lauf ohne Skriptfehler. Rezepte mit Testvorräten, Anlegen und Ablegen, Fallberechnung, Doppelklick beider Hände mit einmaligem Energieabzug, Rückkehr der zweiten Verknüpfung, Schild bei Energiemangel, Zeitablauf, Front und Rücken, fixierter Wächter 15 auf 8, Heimkehr und Laden bestanden. Altes Speicherformat in ConfigFile simuliert. Keine echten Spielstände geöffnet. Sechs Skripte und Grafikdateien gegen Testkopie verglichen. Offene Prüfungen sind Materialbalance im normalen Durchlauf, Mausbedienung, weitere Auflösungen und Leistung unter Dauerlast.

## M3.5 · Windbogen und Köcher

[Emma Smith, SkySaga](https://ladyknowles.artstation.com/projects/GXrr3) beschreibt einen einfachen Bogen für schwächere Gegner und damit eine Variante eines regulären Bogens. Die Zweihandbelegung folgt der bisherigen Projektentscheidung. Gestaltung, Rezepte, Steuerung und Zahlen sind eigene Entwürfe. Die vorhandene Blender- und GLB-Pipeline, Godots Physikabfragen und das bestehende Inventar genügen. Keine neuen Fremdassets oder Erweiterungen.

| Ergebnis | Herstellung | Wirkung |
|---|---|---|
| Windbogen | Werkbank mit 3 Brettern, 2 Stöcken, 1 Eisenbarren | Belegt beide Hände, 14 Energie pro Schuss |
| 8 Jagdpfeile | Werkbank mit 2 Stöcken, 2 Kieseln, 1 Feder | 2 bis 4 Schaden, maximal 30 m/s |
| 6 Sturmpfeile | Amboss mit 2 Stöcken, 1 Sturmstahlbarren, 1 Feder | 2 bis 6 Schaden, maximal 42 m/s und Lichtspur |

Federn kommen von Hühnern oder der Abenteuergilde (4 für 4 Gold). Sturmstahl entsteht im Schmelzofen aus 2 Eisenbarren und 1 Schlüsselsteinfragment. Im Rucksack Bogen anklicken, Pfeile im Rucksack lassen. Pfeilsorte per Klick im Rucksack oder mit V wählen. Linke Maustaste halten und lösen, rechts abbrechen. Der Zielring füllt sich in 0,88 s, das Sichtfeld verengt sich von 73 auf 66 Grad. Ein kurzer Klick schiesst schwächer. Erst beim Abschuss werden Munition und Energie abgezogen. Das Mausrad überspringt den reservierten zweiten Platz. Ausgewählte Munition steht optional in survival/ammo. Ohne dieses Feld sind Jagdpfeile vorausgewählt. Fliegende Pfeile sind kurzlebig und werden bei Tod, Reise und Neuladen verworfen.

**Technik.** archery.gd verbindet Hand, Sehne, Pfeil und Schuss. Pro Physikschritt begrenzt der erste feste Körper den Flugabschnitt. Das nächste getroffene Kugelvolumen eines Ziels im Abschnitt zählt. Schwerkraft 9,8 m/s² und maximale Weglänge 46 m. sight.gd zeichnet Spannung und Treffer. survival.gd integriert Ausrüstung und Wildtiere, campaign.gd die Expeditionsziele und Gilde, encounter.gd die Reaktion auf Fernangriffe über 10 m und crafting.gd die Rezepte. Eigene Modelle und synthetische Klänge unter art/archery, editierbare Quellen in Produktion/Windbogen. Blender 5.3.1 konnte nur das Cache-Vorschaubild nicht schreiben. GLB, Blend und gerenderte Icons wurden erzeugt. Sicherung .backups/pre-bow-qi9v6o.zip.

**Prüfung.** Godot 4.7.2 Compatibility auf Apple M3, 1152 × 720, separater Nutzerordner Bow-qi9v6o. [Fernkampftest](Verlauf/M3.5/test.gd) mit kit-c- und [Regression](Verlauf/M3.5/regression.gd) mit kit-d- über Menüplatz 1. Keine echten Nutzerstände geöffnet. [Werkbank](Verlauf/M3.5/Werkbank.png), [Amboss](Verlauf/M3.5/Amboss.png), [Ruhe](Verlauf/M3.5/Bow.png), [Jagdpfeil](Verlauf/M3.5/Draw.png), [Sturmpfeil](Verlauf/M3.5/Storm.png), [Treffer](Verlauf/M3.5/Treffer.png). Gleiche Startposition und Blickrichtung auf Sonnenriff. Nach Bildprüfung Bogen stärker gedreht, Pfeil vom Zielring abgesetzt und Hand nachgeführt.

[Protokoll](Verlauf/M3.5/trial3.log) mit Testvorräten und simulierten Eingaben. Geprüft wurden Kauf, Herstellung, Abbruch, Mausrad, Energiemangel, leere Munition, kurzer und voller Auszug, Speichern und Laden, freier Schuss in den Himmel, platziertes Tier, Mauer, fixierter und laufender Wächter, Beute und Heimkehr während des Flugs. Mauer hielt Leben bei 15, danach 9 und 5. [Vorherige Testreihe](Verlauf/M3.5/regression.log) einschliesslich Schild, Hammer, Rüstung und simuliertem Altspeicherstand erfolgreich. Beide Läufe ohne gemeldete Godot-Fehler. Übernommene Skripte und Assets mit Testkopie verglichen. Offen sind Langzeitbalance, physische Maus, Hörprobe, Treffer an exakten Silhouetten und Lasttest bei vielen Projektilen.

## M4 · Reisende und vier Schlüsselwelten

**Entscheidung.** Der Weg vom ersten Start über die eigene Insel bis zur Rückkehr mit Beute verbindet die bisherigen Einzelsysteme. Wir stellen den Ruinenschützen zurück. Die Spielfigur gehört vorerst zu einer lokalen Welt. Die vorhandene Himmelswerft bleibt bestehen. Keine Änderung an Renderer, Voxelbackend oder Kontoarchitektur.

**Referenzen.** [MMOHuts zur frühen Alpha](https://mmohuts.com/news/skysaga-alpha-impressions) beschreibt Mensch, Echse und Katze sowie Haut, Augen und Haare. [Massively OP zu Alpha 5](https://massivelyop.com/2015/08/17/be-a-monkey-in-skysaga-and-fulfill-your-dreams/) ergänzt Affen und Dschungel. Die [Beschreibung des Alpha-4-Spielvideos](https://www.youtube.com/watch?v=LiInyo-JXpA) nennt Schlüsselsteine als Zugang zu instanzierten Abenteuern. Die bereitgestellten Bilder zeigen abgesetzte Hände, Taschen, auffällige Werkzeuge, Graskanten und einen von Lampen gefassten Durchgang. Der Löwe, alle Modelle, die Festungen, Mengen, Namen und Kampfwerte sind eigene Entwürfe. Fünf Handpaare und Doppelhieb folgen der Spielbeschreibung des Nutzers. Die Quellen belegen keinen vollständigen Rezeptkatalog.

### Spielen

1. Bei leerem Speicher erscheint die [Gestaltung](Verlauf/M4/Create.png). Mit vorhandener Welt unter [Deine Welten](Verlauf/M4/Worlds.png) einen freien Platz wählen. [Mensch](Verlauf/M4/hero0.png), [Echse](Verlauf/M4/hero1.png), [Löwe](Verlauf/M4/hero2.png) oder [Affe](Verlauf/M4/hero3.png), Frisur und Farben wählen. Figur drehen für den [Rucksack](Verlauf/M4/back.png). Welt benennen und erschaffen.
2. Auf [Sonnenriff](Verlauf/M4/Home.png) zwei scharfkantige Steine mit E sammeln und einen Holzblock gewinnen. Esc öffnet den [Rucksack](Verlauf/M4/Pack.png). Im Handwerk die Steinspitzhacke bauen. 1–5 oder Mausrad wechseln das Handpaar. Q wählt die Hand, X tauscht den Inhalt, 0 löst die Belegung. Maustasten bedienen die jeweilige Hand. Hammer und Bogen belegen das Paar, der andere Kurzbefehl bleibt im Hintergrund erhalten. Für [zwei Hacken](Verlauf/M4/Picks.png) zwei Exemplare anlegen. Abwechselnd schlagen oder beide Tasten zusammen halten. Bei überlappendem Ausholen landen beide Treffer gemeinsam.
3. Am Anleger neben dem Startplatz lässt sich das [Wrack](Verlauf/M4/Ship.png) mit 8 Brettern, 4 Stein und 2 Eisenbarren [reparieren](Verlauf/M4/Repaired.png). Die Reparatur ist optional für Portalreisen. Für den Ofen braucht es 8 Stein, für einen Eisenbarren je 1 Eisenerz und 1 Holz, für den Amboss 4 Eisenbarren und 4 Stein.
4. Vor der Burgruine rechts den Abstieg zur [Grotte](Verlauf/M4/Cave.png) nehmen. Türkise [Fragmente](Verlauf/M4/Finds.png) abbauen, mit E aufheben, an der [Schmiede](Verlauf/M4/Forge.png) verarbeiten und am [Tiefentor](Verlauf/M4/Gate.png) mit E das Ziel wählen. Ein Schlüssel pro Reise. Im Abenteuer kann man speichern und fortsetzen. R beendet die Instanz. Vorher Beute und Truheninhalt einpacken. Zurückgelassene Todesbeutel kommen zum Anleger.

| Reise | Zutaten an der Schmiede | Ort und Gegner | Wächter | Metall |
|---|---|---|---|---|
| [Lichtwald](Verlauf/M4/Realm0.png) | 3 Fragmente | Wachtburg, Waldwölfe | [Dornfang](Verlauf/M4/Boss0.png) | Hainstahl |
| [Sonnenwüste](Verlauf/M4/Realm1.png) | 2 Fragmente, 1 Hainstahl | Sonnengrab, Grabmumien | [König der Dünen](Verlauf/M4/Boss1.png) | Sonnengold |
| [Frosttundra](Verlauf/M4/Realm2.png) | 2 Fragmente, 1 Eisenbarren | Eiszitadelle, Schneewölfe | [Eismähne](Verlauf/M4/Boss2.png) | Frosteisen |
| [Jadedschungel](Verlauf/M4/Realm3.png) | 2 Fragmente, je 1 Sonnengold und Frosteisen | Stufentempel, Tiger | [Jadepranke](Verlauf/M4/Boss3.png) | Jadestahl |

Aus 2 Regionalerzen und 1 Holz wird im Ofen 1 Barren. Am Amboss ergeben 2 Barren und 1 Stock eine Klinge, 3 Barren und 1 Feder einen [Brustpanzer](Verlauf/M4/Armor.png). Klingen verursachen 4, in ihrer Region 7 Schaden. Brustschutz reduziert Treffer dort um 2, sonst um 1. Mindestens 1 Schaden bleibt. Jeder dritte Bossangriff hat einen Warnkreis. Reichweite, Vorlauf, Stärke und Pause variieren. Alle vier nutzen noch dasselbe grundlegende Angriffsverhalten.

### Umsetzung und Sicherung

- menu.gd und adventurer_preview.gd verwalten drei Plätze und die drehbare Vorschau. Bestehende chronicle-slot-Dateien behalten ihren Pfad. Löschen verschiebt nach Bestätigung die cfg-Datei im Godot-Nutzerverzeichnis auf denselben Namen mit dem Zusatz .archive- und Zeitstempel. Keine Wiederherstellungsoberfläche. Für eine Wiederherstellung bei geschlossenem Spiel eine Kopie des Archivs auf einen **freien** Namen chronicle-slot-1.cfg bis chronicle-slot-3.cfg legen.
- main.gd, starter_island.gd, forest.gd, canopy.gd, blocks.gdshader, vault_art.gd und reef_art.gd betreffen Insel, Waldbild, Erzfacetten, Schiff und Portal. Vorhandene Blockstände werden nicht mit der grösseren Insel überschrieben. Neue Welten verwenden eine feste Startinsel. Die Abenteuer verwenden Zufallswerte für Gelände, Bewuchs und Teile der Architektur.
- survival.gd, voyage_belt.gd, crafting.gd, campaign.gd, realms.gd und encounter.gd verbinden Handpaare, Ausrüstung, 45 Rezepte insgesamt, Reise, Beute und Gegner. Alte neun Plätze werden beim Laden auf zehn verteilt, aktive Hände ins erste Paar. Kiesel werden in scharfkantige Steine überführt. Alte Expeditionen haben weiterhin den bisherigen Generator.
- Eigene Blender-Quellen und Godot-Iconrenderer unter Produktion/Reiche, Spielgrafiken unter art/heroes, art/finds und art/realms. Blender 5.3.1 konnte die macOS-Cachevorschaubilder nicht schreiben. Blend-Dateien, GLB-Exporte und Spielicons wurden erstellt. Keine fremden Spielassets eingebunden. Sicherung der geänderten Bestandsdateien unter .backups/pre-realms-1Cmlwd.zip.

### Prüfung

Godot 4.7.2 Compatibility, Apple M3, 1152 × 720. Getrennte Kopie mit Nutzerordner Realms-1Cmlwd und getrennten Testpräfixen. [Menülauf](Verlauf/M4/test.gd) und [Ergebnis](Verlauf/M4/trial5.log) für Figur, fehlenden Schlüssel, Reparaturkosten, Schlüsselverbrauch, vier Reisen, Heimkehr, Speichern und Neuladen. [Systemtest](Verlauf/M4/checks.gd) und [Ergebnis](Verlauf/M4/checks4.log) für Doppeltreffer, Zweihänder, Deckung, regionale Beute, Schmieden, Anlegen, Truhensperre, besiegte Wächter beim Wiederladen, synthetischen Altspeicherstand und Archivieren. [Generatorprüfung](Verlauf/M4/seeds.gd) über [100 Inseln](Verlauf/M4/seeds.log) auf wiederholbare Blöcke, Erze und freie Mittelachse. Keine Skriptfehler in diesen Läufen. Die Prüfscripte für den Menüpfad sind ausschliesslich für isolierte Testkopien mit angepasstem Speicherpräfix gedacht.

Die Tests starten über das Menü und rufen anschliessend auch interne Methoden mit Testvorräten und gesetzten Positionen auf. Der komplette Lauf ohne Hilfen, physische Maus, langes Spielen, Bildraten und echte Altspeicherstände sind ungeprüft. Vorschau und Hände zeigen die Figur, eine frei animierte Aussenansicht fehlt. Die Wächter sind grössere gekrönte Varianten. Grundrisse und Laufwege ähneln einander. Die Höhle verwendet den bisherigen Verlauf. Spezialwerkzeuge, vollständige regionale Rüstungen, weitere Stationen und die übrigen alten Icons bleiben offen.

## M4.1a · Ruinenschütze

M3.6 im Lichtwald wieder aufgenommen. In campaign.gd eigener Begegnungsplatz 5 mit sechs Pfeilen und einer Feder als Beute. In encounter.gd stationärer Schütze aus eigenen Wächterteilen mit einfachem Bogen und vorhandenem Pfeilmodell. Er fixiert die Position beim Anlegen, warnt 1,1 Sekunden und prüft die Flugstrecke gegen die Physik. realms.gd ergänzt bei neuen Waldreisen zwei Brüstungen und seitliche Holzwege. Ältere laufende Waldreisen erhalten den Gegner ohne nachträglichen Umbau der gespeicherten Blöcke. Sicherung .backups/pre-scout.zip.

[Anflug](Verlauf/M4.1/Scout.png) · [Wache](Verlauf/M4.1/Watch.png) · [Test](Verlauf/M4.1/scout.gd) · [Protokoll](Verlauf/M4.1/scout.log). Godot 4.7.2 Compatibility M3, isolierter Menüstart Realms-1Cmlwd kit-scout6-. Simulierte Schüsse bei pausierter Gegnersteuerung. Treffer, Seitenschritt, verbrauchter Schildblock, nachträglich gesetzte Mauer, Beute und Rückkehr bestanden. Im Test musste der verfehlte Pfeil die volle Flugstrecke zurücklegen, bevor der nächste Schuss ausgelöst wurde. Offene Prüfung im laufenden Gruppenkampf und bei wechselnden Startwerten.

## M4.1 · Lichtwald und Hainstollen

[MCV/DEVELOP](https://mcvuk.com/development-news/new-worlds-the-vision-of-skysaga/) beschreibt Erzlicht als Wegweiser zu Höhlen. [Kill Ten Rats](https://www.killtenrats.com/2015/03/23/sky-saga-first-alpha-impressions/) berichtet von verborgenen Räumen unter einer Siedlung der Waldwelt. Eigener Entwurf mit abbaubarer Galerie zum Burghof. Keine Fremdassets.

[Start](Verlauf/Lichtwald/Landing.png) geradeaus an den Brüstungen vorbei zum [Tor](Verlauf/Lichtwald/Gatehouse.png), links über den Holzweg zum [Stollen](Verlauf/Lichtwald/Entry.png). Hinter der [Hainstahlkammer](Verlauf/Lichtwald/Geode.png) [rechts abbiegen](Verlauf/Lichtwald/Turn.png). Rechts vom Hauptweg liegt ein erhöhter Ausguck. Im [Hof](Verlauf/Lichtwald/Court.png) bei [Wurzelwarnung](Verlauf/Lichtwald/Warning.png) innerhalb von 1,1 Sekunden mindestens zwei Blöcke seitlich gehen oder die Sichtlinie hinter einer Säule unterbrechen.

lightwood.gd baut Gelände, Wälder, Kammer, Leuchten und Burg mit festem Wegenetz und variablen Randhöhen, Baumstandorten, Türmen und Erzadern. campaign.gd setzt das gespeicherte Merkmal woodland beim nächsten Waldschlüssel. Laufende alte Reisen behalten ihren bisherigen Generator. encounter.gd ergänzt Patrouillen und Dornfangs ortsfesten Wurzelangriff. Sicherung .backups/pre-grove-route.zip.

[Menütest](Verlauf/Lichtwald/wood.gd) und [Protokoll](Verlauf/Lichtwald/wood.log) mit Godot 4.7.2 Compatibility auf Apple M3, Realms-1Cmlwd, kit-wood5-. Beide Wege mit Spielerkapsel und Bodenprüfung bei 77, 18 und 942 frei. Ohne Materialzugabe Steinaufnahme, Holz, Hacke, drei Fragmente, Waldschlüssel, Portal, Wurzeltreffer und Ausweichen, Tod des Bosses, Neuladen, Truhenzugriff und Hainstahl-Rückkehr geprüft. Positionen, Werkzeugtreffer und Boss-Schaden per Skript, Gegner für die Aufnahmen angehalten. Keine Aussage zur Balance im freien Gruppenkampf, zur Langzeitperformance oder zur Wegfindung bei Umbauten. Projektdateien mit der Testkopie verglichen.

## M4.2 · Kampf im Lichtwald

[MMOs zu Alpha 9](https://mmos.com/news/skysaga-alpha-9-brings-lumostone-new-gear-new-block-types) dokumentiert eine Überarbeitung des Kampfsystems. Die folgenden Regeln und Zeitwerte sind eigene Spielentscheidungen. Ziel ist ein überschaubarer Kampf mit beiden Händen, Ausdauer, Deckung und klaren Warnungen. Keine neuen Fremdassets.

campaign.gd nutzt für die neue Waldroute grove_hunter.gd auf Basis der bisherigen Gegner. Ein gemeinsames Godot AStarGrid2D prüft alle 0,4 s den ebenen Boden im Kampfbereich, auch nach Blockänderungen. Sichtkontakt, kurze Erinnerung an die letzte Position, Patrouillen und Rückzug zum Wachbereich. Der Schütze verfolgt Spieler im Hof nicht mit neuen Schüssen. Die anderen Regionen und alte Waldreisen bleiben beim bisherigen Gegnerverhalten. hunt_display.gd ergänzt Richtungswarnungen und Dornfangs Lebensleiste.

- [Wölfe](Verlauf/Lichtkampf/Wolf.png) fixieren vor dem Biss oder Sprung die Richtung. Seitlich ausweichen oder den Gegner ansehen und den Schild einsetzen. Orange Bögen am Fadenkreuz zeigen die Richtung, Rot steht für unmittelbar bevorstehende Angriffe.
- [Parade](Verlauf/Lichtkampf/Parry.png) in den ersten 0,31 s des 0,85 s langen Blocks bei frontalem Nahkampf. 16 Energie zurück und Gegner benommen für 1,45 s, bei Dornfang 1,05 s. Der erste Nahkampftreffer in dieser Zeit verursacht 2 zusätzlichen Schaden. Pfeile und Wurzeln lösen keine Parade aus.
- [Dornfang](Verlauf/Lichtkampf/Pack.png) beschleunigt bei halbem Leben. Wurzeln und Dornenkreis ergänzen Sprung und Biss. Nahkampfbeginn im Rudel mindestens 1,05 s versetzt, Schadensschutz nach Treffer 0,95 s.

**Tests.** Godot 4.7.2 Compatibility auf Apple M3, isolierter Menüstart Realms-1Cmlwd mit kit-hunt3- und kit-hunt4-. [Abwehr](Verlauf/Lichtkampf/defence.gd) mit [Protokoll](Verlauf/Lichtkampf/defence.log) prüft aktiven Sprung und Gruppenkampf, danach isoliert Parade, Gegenangriff und Weg um einen gesetzten Block. Im kurzen Standtest im Hof blieben 5 von 8 Leben. [Kampflauf](Verlauf/Lichtkampf/fight.gd) mit [Protokoll](Verlauf/Lichtkampf/fight.log) mit aktiven Gegnern, vorgegebener Hainstahlausrüstung und Schild, gesetzten Etappenpositionen und automatischem Zielen. Zwei Vorpostenwölfe, Schütze und Dornfang besiegt, zwei Hofwölfe noch am Leben. 7 von 8 Leben, Beute nach Heimkehr und Laden vorhanden. Kein vollständiger Durchlauf mit Startausrüstung. Keine Höhenwechsel in der Gegnernavigation, keine Garantie gegen überlappende Gegner oder blockierte Wege bei komplexen Umbauten. Skripte mit Testkopie verglichen. Sicherung .backups/pre-woodcombat.zip.

## M4.3 · Erste Reise in den Lichtwald

Ein [Alpha-Spielbericht](https://www.killtenrats.com/2015/03/23/sky-saga-first-alpha-impressions/) beschreibt eine Auftragsanzeige mit fehlenden Handwerksvoraussetzungen. [MMOHuts](https://mmohuts.com/news/skysaga-alpha-impressions) beschreibt die Verbindung zwischen Stationen, Materialbedarf und Portalschlüsseln. Die konkrete Reihenfolge, die Werkbank für das Steinschwert, Kampfwerte und Provianttaste sind eigene Entscheidungen. Keine zusätzlichen Fremdinhalte.

**Ablauf.** Auf Sonnenriff zeigen die ersten Ziele in campaign.gd fehlende Zutaten für die Steinspitzhacke, Bretter, das Steinschwert und den Waldschlüssel. Der Anfangsweg braucht 2 scharfkantige Steine, 2 Holz, 2 Stein und 3 Fragmente. Alternativ lässt sich vorhandene Ausrüstung einsetzen. Am Tiefentor zeigt „Vorbereiten“ die [Empfehlungen](Verlauf/Erstreise/Prepare.png) und den [Bestand](Verlauf/Erstreise/Ready.png). Erst „Reisen“ verbraucht einen Schlüssel. Im Wald wechseln die Hinweise an Gabelung, Stollen, Tor und Hof. H verwendet Rotkappen oder gegrilltes Fleisch aus dem Rucksack. Bei einem fehlenden Leben wird die Rotkappe bevorzugt. 1,2 Sekunden Pause zwischen Schnellverwendungen. R öffnet eine [Rückfrage](Verlauf/Erstreise/Warning.png) mit der Möglichkeit, vor der [Heimreise](Verlauf/Erstreise/Return.png) zur Truhe zurückzugehen. Lose Gegenstände bleiben beim Schliessen der Insel verloren. Erfolgreiche Rückreisen werden im neuen optionalen Feld grove_returns festgehalten. In grove_hunter.gd reagieren die beiden Hofwölfe im Burghof auch auf den Angriff gegen Dornfang. Die Vorposten lassen sich durch den Stollen umgehen.

**Prüfung.** Godot 4.7.2 Compatibility auf Apple M3, 30 feste Renderbilder pro Simulationssekunde, isolierte Weltplätze kit-path4- und kit-path5- unter Realms-1Cmlwd. [Tortest](Verlauf/Erstreise/front.gd) mit [Protokoll](Verlauf/Erstreise/front.log) und [Stollentest](Verlauf/Erstreise/first.gd) mit [Protokoll](Verlauf/Erstreise/first.log). Je eine frische Welt, gesetzte Positionen und simulierte Abbauaktionen auf der Heimatinsel, Herstellung aus eingesammelten Materialien. Im Wald Bewegung mit Kollisionsprüfung, automatische Zielwahl und simulierte Angriffe, alle Gegner aktiv, Steinschwert ohne Rüstung oder Schild. Tor 6/8 Leben nach sechs Gegnern, Stollen 7/8 nach drei Gegnern. Jeweils zu Fuss zur Truhe und zwei Hainstahl nach Rückkehr und Neuladen. Erst nach dem Stollenkampf wurden zwei Rotkappen für den Provianttest zugeteilt. Die Läufe belegen die Machbarkeit, keine allgemeine Erfolgsquote oder manuell geprüfte Schwierigkeit. Projekt und Testskriptstand abgeglichen. Sicherung .backups/pre-firstpath.zip.

## Bewegung, Treffer und Baustoffe

In den bereitgestellten Spielbildern fallen grosse Werkzeuge am Bildrand und klare, kompakte Silhouetten auf. Die Bilder belegen keine exakten Bewegungszeiten. Die Schlagfolge und Modelle sind eigene Entwürfe. Der [technische Rückblick](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/) dient als Vergleich für die Welttechnik.

- survival.gd und art/fracture.gdshader koppeln Ausholen, Treffer, pulsierende Risse und Rückführung. Drei Schwerthiebe wechseln bei rascher Folge. Blockertrag wird sofort gutgeschrieben, der Flug ist visuell. Lose Funde bleiben interaktiv.
- main.gd, campaign.gd und crafting.gd erhalten Sand, Sandstein, Schnee und Eis über optionale Materialdaten beim Bauen und Laden. Bestehende Blocknummern bleiben erhalten.
- encounter.gd und adventurer_preview.gd verwenden neue Modelle in art/motion. Blender-Quellen unter Produktion/Bewegung. Wald- und Schneewölfe bewegen Beine, Kopf, Kiefer und Schwanz. Vier Charaktervarianten in der Vorschau. Vollständige Laufanimationen der Spielerfigur und weitere Gegner bleiben offen.
- Godot 4.7.2 Compatibility auf Apple M3, Blender 5.3.1. Isolierte Menü-Kopie mit eigener Speicherkennung. Verlauf/Bewegung enthält Testskripte nur für diese Kopie, Protokolle, Standbilder und [210 aufgenommene Frames](Verlauf/Bewegung/Kampf.mp4). Kontrollierte Positionen und Ausrüstung. Vier Baustoffe auf Sonnenriff gesetzt, neu geladen, per Werkzeug abgebaut und korrekt gutgeschrieben. Kein kompletter Spieldurchlauf, kein Leistungstest. Historische Tests mit erwarteter Bodenbeute für Blöcke müssen vor Wiederholung angepasst werden.
- 58 Dateien einschliesslich Testbelegen byteweise mit der Testkopie verglichen. Menü und Projektkonfiguration unverändert. Sicherung .backups/pre-motion.zip geprüft.

## Chunkvergleich und Werkzeughaltung

[SkySaga-Technikbericht](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/) beschreibt Greedy Meshing, Chunk-LOD und Sichtbarkeitsprüfung. Keine daraus abgeleitete feste Chunkgrösse. [Voxel Tools](https://voxel-tools.readthedocs.io/en/latest/performance/) bleibt Kandidat. Kein Backendwechsel oder Fremdcode.

Verlauf/Chunklabor/Insel ist ein separates Godot-Projekt. Dort mit Godot --path . -s test.gd starten. Godot 4.7.2 Compatibility M3, 1152 × 720 ohne VSync. Deterministisches Höhenfeld 1000 × 1000, aktives Fenster 128 × 128, maximal ein neuer Abschnitt pro Bild während 320 Blöcken Kamerafahrt. Zusammenhängende Reihen und vertikale Flächen gebündelt, kein vollständiges Greedy Meshing. Keine Höhlen, Spielobjekte, abgerundeten Kanten oder Fernstufen. Nach Rückkehr gespeicherte Höhenänderung an Abschnittsgrenze per Physikstrahl geprüft. Kein Spielstand des Hauptprojekts beteiligt.

cold.log enthält eine Spitze von 138 ms, Ursache ungeklärt. result.log nach 50 Bildern Aufwärmen in Reihenfolge 16/32/32/16. P95 3,60–4,95 gegenüber 7,23–7,49 ms. Statischer Godot-Speicher ca. 52 gegenüber 51 MB, kein Gesamtspeicher. Gitter und Kollisionsaufbau zusammen je Abschnitt ca. 1,31 gegenüber 5,60 ms. 16 als erste Testgrösse bevorzugt. Keine Leistungszusage für das Spiel.

survival.gd richtet Axt, Spitzhacke und Hammer entlang der Schlagrichtung aus. Alte Fassung in Verlauf/Chunklabor/survival.before.txt. grip.gd nur in isolierter Kopie mit eigener Nutzerkennung und Testpräfix. Über echtes Menü mit Steinhacke, Eisenaxt und Hammer in rechter Hand in Ruhe und beim Schlag aufgenommen, siehe vorher und nachher. Linke Hand gespiegelt, nicht separat geprüft. Keine Änderungen an Erzen oder Gegnern.

## Fundstellen und Lichtwald mit echten Blockmodellen

GESTALTUNG.md dokumentiert die Bildstudie. main.gd, blocks.gdshader und veins.gd mit veins.gdshader setzen neue Reliefs für normales Eisen und Schlüsselsteinlager um. Pro freier Seite eine wiederverwendete Geometrie. Gold und regionale Kristalle behalten ihre Formen. Keine fremden Assets. Handmodelle und Icons sind noch unverändert.

Verlauf/Fundstellen enthält Vorversionen, Bilder und study.gd nur für isolierte Kopie Reef-XTOfRb mit Testpräfix. Godot 4.7.2 Compatibility M3 über echtes Menü. Kontrollierte Testwand frontal und schräg. Direkter Aufruf des Blockabbruchs für beide Erträge erfolgreich. Kein vollständiger Spitzhackendurchlauf. Im Lichtwald Seed 77 zwei 16er Abschnitte mit vorhandenen Meshes und Materialüberschreibungen gruppiert. Dekoration separat, alte Körper zur Datenhaltung erhalten, Kollision dort deaktiviert. Erste Testebene war für Spieler unzugänglich, korrigiert. final.log zeigt Bewegung um 0,9 Blöcke bei stabiler Höhe und Grenztreffer nach Abbau sowie erneutem Gruppenaufbau. Keine Speicherung über Neustart in diesem Versuch. 9,58–11,72 ms pro Abschnitt inklusive Suche über alle Blöcke. Kein Beleg für Geschwindigkeit einer ganzen grossen Insel. Kein Backendwechsel.

## Lokale Blockänderungen im Lichtwald
Verlauf/ChunkDelta enthält delta.gd, run.gd, isolated.patch für die Testkopie, README.md, Bilder und final.log. Hauptspiel unverändert. Der [SkySaga-Bericht](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/) nennt Chunk-LOD und Greedy Meshing. Die lokale Aktualisierung ist ein eigener Versuch mit Godot MultiMesh und getrennten Kollisionsbereichen. [Voxel Tools](https://voxel-tools.readthedocs.io/en/latest/performance/) bleibt eine Option. Keine neuen Abhängigkeiten.

Godot 4.7.2 Compatibility auf Apple M3, isoliertes Menü Patch-ovZfDy. Je 64 Grenzänderungen, Median/P95 für 4er Würfel 0,193/0,263 ms und 8er Würfel 0,400/0,507 ms. 80 statt 17 Physikkörper. 4er bevorzugt für häufigen Abbau. Erster Aufbau beider Chunks 17,345 ms, verteilt 19,371 ms insgesamt in 14 Teilschritten mit höchstens 1,534 ms synchroner Arbeit. Nur Adapterkosten. Alte Körper bleiben Datenquelle. Vier Sammeländerungen zu je 39 Blöcken nach Korrektur des Zugriffs auf entfernte Instanzen fehlerfrei. Werkzeug, Risse, Ertrag, erneuter Aufbau aus RAM und Bodenhaftung geprüft. Keine allgemeine FPS-Aussage.

## Dynamisches Laden im isolierten Lichtwald
Verlauf/Stream enthält window.gd, walk.gd, README.md, check.py, Spielansichten und Protokolle. Verwendet Verlauf/ChunkDelta/delta.gd. Keine produktive Migration. [SkySaga](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/) beschreibt die Ferndarstellung. Das 3×3-Fenster und die lokalen Dateien sind eigene Testentscheidungen. Kein neues Plugin.

Godot 4.7.2 Compatibility Apple M3, eigenes Benutzerverzeichnis Walk-DCnLsW. Erstlauf kit-b über Menü und erneutes Öffnen desselben Slots in einem neuen Prozess. Generator einmalig 8111 Blöcke. Zwei direkte Änderungen in separaten Chunkdateien überlebt, jeweils vor und nach Rückweg mit Strahlen geprüft. 50 Blöcke Strecke pro Prozess, 3675 Körper pro Runde entfernt. Nach vollständigem Entladen wieder Blockzahl der Heimat. Teststrecke separat 192 Blöcke auf synthetischem 1000×1000-Feld. 45 Ladevorgänge, 28026 freigegebene Körper, maximal 7018 Testblöcke. Kein Warten auf Boden. Höchster beobachteter synchroner Schritt im finalen Grössenlauf 3,664 ms, keine FPS-Prognose. Läufe teilweise parallel. Vorläufe mit Fehlern in Menüauswahl, synthetischem Datenformat und zu kurzem Testlimit verworfen. Vor erneutem Start wurden der Generator der separaten Hügelstrecke und das Testlimit angepasst. Zeitbudget weich, Dateioperationen synchron. Einschränkungen im README.

## Lichtwald mit regulärem Spielablauf
[Spielbare Testkopie](Verlauf/Live/README.md) mit eigenem Starter und Spielständen. Änderungen in Verlauf/Live/Spiel an main.gd, survival.gd, campaign.gd, window.gd und delta.gd, Trennung über menu.gd und project.godot. Kein Architekturwechsel im Hauptprojekt. [SkySaga](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/) dokumentiert die Darstellung grosser Welten. Das Speicherverfahren ist eine eigene Entscheidung. [Voxel Tools](https://voxel-tools.readthedocs.io/en/latest/streams/) als Alternative berücksichtigt. Keine neue Fremdbibliothek.

Godot 4.7.2 Compatibility auf Apple M3. Echte Spielfigur, W-Steuerung und Werkzeugtreffer. Zwei Prozesse prüfen Abbau, Bauen, Verbrauch, Entladen von Werkbank, Pflanze und Beute, Wiedereinstieg im Hof, Rückweg und Aufnahme von 7 Gold. Separat aktiver Gegnerbetrieb, Steinschlag an der Grenze und 8111 Blockeinträge gegen den Index während eines laufenden Ladevorgangs geprüft. Prüfdetails und Grenzen im README. Der vollständige Index und der initiale Aufbau sind für grosse Abenteuer noch zu teuer.

## Lichtwald Ost · prozedurale Abschnitte

[Starter und Handbuch](Verlauf/Generation/README.md) im eigenen Projekt unter Verlauf/Generation. Kein Wechsel im Hauptspiel und keine Migration der bisherigen Live-Spielstände. Geändert sind Spiel/grove_plan.gd, lightwood.gd, window.gd, main.gd, campaign.gd sowie project.godot und menu.gd für die Trennung. Die bisherige Lichtwald-Gesamterzeugung bleibt unter Tests/original.gd als Vergleich. Der Generator bestimmt die Wege und Baumanker vorab, erzeugt Gelände und Bäume abschnittsweise und speichert den Startwert mit den Änderungen. Der Ostweg führt über zwei neue Inseln zum Sonnenhof. Abstrahierte Ferndaten haben keine Kollision.

Godot 4.7.2 Compatibility auf Apple M3, isolierte Menütests. Einzelmessung für Seed 77 vom Aufruf bis zur Rückkehr aus _start_venture. Vorher 206198 µs und 8111 zusätzliche Blockkörper, jetzt 55979 µs und 975 Körper in einem Startabschnitt. Zunahme des statisch erfassten Godot-Speichers zu diesem Zeitpunkt 102538304 bzw. 14265318 Bytes. Das sind keine Spitzenmessungen. Die Oststrecke erreichte 14257 gleichzeitig vorhandene Abenteuerblöcke bei bis zu neun Detailabschnitten. Grösster gemessener Abschnittsschritt 7254 µs einschliesslich der Startphase. Keine FPS-Zusage. Die alte Insel war insgesamt kleiner als das heutige Ladefenster in dichten Gebieten.

Tests/verify.log dokumentiert den Kernvergleich sowie Reihenfolge und Wegprüfung der Erweiterung bei sechs Seeds. Tests/proof-first.log und proof-restart.log dokumentieren Speichern mit entladenem Landeplatz, Werkbank, Beute und Rückweg. proof-east.log und proof-far.log prüfen die Strecke bis X 241 und Neustart dort. qq-quick.log prüft Abbau bei aktivem Gegnerbetrieb. Tests/start.log prüft den verpackten Starter. Vereinfachte Fernkanten und Detailwechsel bleiben sichtbar. Der Sonnenhof hat noch keine eigene Begegnung.

## Sonnenhof · Die beiden Sonnensiegel

Im spielbaren Projekt Verlauf/Generation/Spiel verbinden sun_court.gd, campaign.gd und grove_hunter.gd einen optionalen Kampf mit dem bestehenden Ostweg. [Das Gespräch mit dem SkySaga-Team](https://mcvuk.com/development-news/inside-skysagas-adventure-director/) beschreibt klare Ziele und Schätze in generierten Abenteuern. Hier sind die beiden Flammen, das Sonnenrad, die Schatzkammer und das rückseitige Siegel eigene Gestaltung mit vorhandenen Projektmodellen. Keine neue Abhängigkeit. Die beiden Wolfsvarianten nutzen das bestehende Modell und Kampfverhalten, mit eigenen Leuchtfarben, Namen, Lebenspunkten und einem lokalen Wegfindungsraster. Die bestehenden Expeditionsdaten speichern Aktivierung, Lebenspunkte und die beiden einmaligen Belohnungen. Keine Änderung der Weltgenerierung oder Produktivslots.

Godot 4.7.2 Compatibility Apple M3. Verlauf/Generation/Tests/Sonnenhof enthält Vorversionen, Bilder und Protokolle. In isolierten Menüläufen verschlossene Truhe, beide Schwertkämpfe, Entladen, Neustarts, einmalige Ausgabe von zwei Hainstahl und einem Stock, zwei versteckte Fragmente und Heimkehr geprüft. Zusätzlicher Headless-Test mit beiden aktiven Wächtern und gespeicherten 6 bzw. 8 Lebenspunkten. Nach Korrektur der Zielabfrage und verzögerter Szenenfreigabe alle fünf Läufe fehlerfrei. Starter bis zum Menü geprüft. Kontrollierte Reise zwischen Testpositionen. Der komplette Fussweg, Tod während der Prüfung und extreme Umbauten der Arena waren nicht Teil des Tests.

## Lichtwald Ost · Rundreise bis zur Hainstahlklinge

Nur Verlauf/Generation/Spiel aktualisiert. Bestehende Zielkarte, Inventar- und Stationslogik weiterverwendet. Keine neuen Abhängigkeiten oder Speicherfelder. Vorversionen, Testskripte, Bilder und Logs unter Verlauf/Generation/Tests/Reise. SkySaga beschreibt klare Ziele, Schätze und die Rückkehr zur eigenen Insel im [Entwicklerinterview](https://mcvuk.com/development-news/inside-skysagas-adventure-director/). Eigene Umsetzung mit Blickrichtung, aktualisierten Weg- und Bedienhinweisen, kompletter Truhenentnahme und Restwarnung bei Heimkehr. Die Hainstahlklinge lässt sich für zwei Barren und einen Stock auch an der Schlüsselsteinschmiede herstellen. Der Amboss bleibt erhalten.

Godot 4.7.2 Compatibility auf Apple M3, getrenntes Nutzerverzeichnis. Ausgangslauf a mit L, Steinausrüstung und vier Portionen endete nach allen Kämpfen mit 3/8 Leben. Lauf b mit neuer Schmiedeoption erfolgreich. Im Portalversuch c blieb die simulierte Bewegung beim parallelen Testfenster stehen, Zeitlimit im Laufskript überschritten. Erneuter Einzeltest e mit geprüftem Tastenzustand und Seed 1548109409 bestanden. Startmaterialien und Position an der Schmiede vorbereitet, Waldschlüssel hergestellt und verbraucht, Heimkehr abgebrochen, zu Fuss zum Sonnenhof und zurück, beide Wächter und alle sechs Burggegner besiegt, 7/8 Leben und kein Essen vor der Truhe. Vier Hainstahl nach beiden Schätzen, zwei nach Herstellung. Neustart bestätigt Klinge und Rückkehr. Test f prüft Sperre, Teilleerung, Restwarnung und fehlenden Stock mit gesetztem Siegstatus. Starter bis Menü geprüft. Keine echten Slots für Tests verwendet. Gesteuerte Aktionen, keine Aussage über manuelle Schwierigkeit, Tod, Wiederbeschaffung oder alle Seeds. Keine Anpassung der Gegnerwerte.

## Sonnenhain · Erste Blender-Baumstudie

Priorität nach Nutzerfeedback auf Grafik gelegt. Separater Ableger unter Verlauf/Sonnenhain mit zwei Startern und getrennten Slotpräfixen. Keine Migration. Das Let’s-Play-Bild 48 in der lokalen Sortierung zeigt helle, gestaffelte Blattgruppen, sichtbare Stammabschnitte und breite Füsse. Eigene Gestaltung mit zehn Blender-Modulen statt durchgehend gleichförmiger Stämme. Bestehende Blender- und Godot-Werkzeuge wiederverwendet. Keine neuen Abhängigkeiten. Quelle/hain.py, Sonnenhain.blend, Spiel/hain.glb, hain.gd und hain.gdshader, eingebunden über forest.gd und survival.gd. campaign.gd legt den ersten Blick fest. Menü und Projektname isolieren die Studie.

Blender 5.3.1 und Godot 4.7.2 auf Apple M3. Test/Basis, Final und Metal über Menü mit festen Kameras und W-Bewegung. Erste Kronen zu dunkel und Spitzen zu kahl, Farbkonvertierung und Verzweigung überarbeitet. Compatibility bleibt Standard. Forward+ unter Metal läuft, im vorhandenen Profil wirken helle Stellen stärker aufgehellt. Kein FPS-Benchmark. Stammbruch per Spielroutine, ein Holz und fehlende Zelle nach Neustart geprüft. Beide Starter bis Menü geprüft. Restliche Risiken sind sichtbare Muster in der Rinde und die Differenz zwischen Blockkollision und schmaler Geometrie. Kein kompletter Inselumbau.

## Sonnenhain · Gestufter Holzabbau

Nur Verlauf/Sonnenhain geändert. Orientierung an der beschriebenen Spielerinnerung. Exakte historische Trefferwerte online nicht bestätigt. Bestehende Blender-Module, Schlagzeitpunkt, Werkzeugwerte und Holzbeute weiterverwendet. Quelle/hain.py, Sonnenhain-Holz.blend und Spiel/hain.glb enthalten jetzt zwölf zusätzliche Schnittformen. Spiel/hain.gd weist Naturholz die Stärke nach Form zu, main.gd passt die Zielkontur an und survival.gd verwaltet Schaden, Späne und optionales Speicherfeld cut_wood. Faust 3, Stein 4, Eisen 6, Sturm 12 Schaden. Fuss 12, Stamm 9, dünne Stücke und Wurzeln 6, Ast 3. Keine automatische Kettenfällung. Der Schaden wird mit dem nächsten normalen Speichern geschrieben. Die Trefferbox bleibt während des Einkerbens stabil.

Blender 5.3.1, Godot 4.7.2 Compatibility auf M3. Test/Holz/c.log und cReload.log aus eigenem Testverzeichnis via Menü. W über Wurzel von x 3.45 bis 6.8 ohne Sprung. Fadenkreuz und Handaktion für Stamm und Fuss, Kerbe nach Neustart, Faust und Eisenaxt kombiniert, jeweils eine Holzgutschrift geprüft. Weitere Formen und Steinaxt über kontrollierte Trefferfunktion geprüft. Keine Fehler im Abschlusslauf. Starter bis Menü geöffnet. Kein Test sämtlicher Winkel, Sturmwerkzeug oder Dauerbetrieb. Vergleichsfassung und Lichtwald unverändert.

## Sonnenhain · Wiesenränder und Bodenkontakt

In Verlauf/Sonnenhain/Spiel die vorhandenen Meshes (main.gd, voxel_mesh.gd) um unterschiedlich lange Grasüberstände ergänzt. Vier Muster teilen sich Varianten im Mesh-Cache. blocks.gdshader verwendet UV-Daten für Kantenfarbe und nachbarabhängige Abdunklung. Die Vertiefungen der Erde sind schattiert. survival.gd aktualisiert beim Bearbeiten auch die vier tiefer liegenden Nachbarn. Keine zusätzlichen Kollisionskörper oder Fremdassets. Nur die Heimatinsel der Studie. Keine Änderung an Spielständen oder Lichtwald.

Godot 4.7.2 Compatibility, Apple M3. In Test/Boden isolierte Menütests mit gleicher Kamera. Erster Versuch mit Typfehler korrigiert, anschliessend sichtbare Lücken in den Rundungen einer Grube geschlossen. final und finalReload ohne Fehlermeldungen. Gras per zwei Trefferaufrufen abgetragen, Gutschrift geprüft, über die Spielaktion eingesetzt, ursprüngliches Nachbarmesh wiederhergestellt, per W darübergelaufen und neu geladen. Entfernen der Wurzel über die Bruchroutine aktualisierte beide geprüften Bodenmeshes. Kontaktschatten sind eine lokale Annäherung. Cache beim Teststart von 192 auf 310 Einträge gewachsen. Keine FPS- oder Langzeitmessung.

## Referenzvergleich Sonnenhain
Zwei Nutzerbilder in Verlauf/Sonnenhain/Referenzvergleich-1619.md ausgewertet. Unterschiede bei Wurzelansatz, Rinde und Auswahlumriss. Videospur und Ton über den Link nicht verfügbar. Keine Spieländerungen.

## Sonnenhain · Lokale Folge mit Ton ausgewertet

Die frühere Einschränkung beim YouTube-Link ist für die bereitgestellte MP4 erledigt. [Videoanalyse](Verlauf/Sonnenhain/VIDEOANALYSE.md) und [lokaler Szenenindex](Verlauf/Sonnenhain/Szenen.html) dokumentieren Alpha 3, Ablauf, Rezepte, Bildgestaltung, Bewegungen, Ton, Abweichungen und Abnahmekriterien. Originaldatei bleibt auf dem Desktop. Keine Übernahme von Medien ins Spiel.

Videoanalyse-Werkzeug mit durchgehenden Tonfenstern bis 27:31,45, Bildstichproben und dichteren Bewegungsfolgen. Gegen Quellcode der Studie und vorhandene Testbilder geprüft. Node-Syntaxprüfung und Python-Prüfung der 72 sortierten Sprungmarken, relativen Links und MP4-Pfad erfolgreich. Browserwiedergabe nicht getestet. Keine Änderung an Spiel oder Spielständen und kein neuer Godot-Lauf. Aussagen zu Bossen, gemeinsamer Welt und Folgezielen bleiben teilweise Vermutungen des Spielers. Vorrang für eine einzelne vollständige Holzernte, weil der Vergleich Form und Reaktion zusammen zeigt.

## Sonnenhain · Holzernte nach Videostudie

Referenz 16:14–16:45. Quelle/hain.py erzeugt Sonnenhain-Ernte.blend und Spiel/hain.glb mit verzweigten Rindenlinien, steilen Rippen, verkürzten Wurzeln und angepasstem Laub. Vorversion von Skript und GLB in Test/Ernte. Spiel/hain.gd und main.gd passen Wurzelkollision und Auswahl an. survival.gd ergänzt Staub, grössere Splitter beim Bruch und eigenen synthetischen Bruchton aus Quelle/bruch.py in Spiel/art/timber_snap.wav. Gutschrift und Speicherformat unverändert.

Blender 5.3.1 und Godot 4.7.2 Compatibility auf M3. Erster Lauf mit Framegrenze ohne Abschluss, daher Wiederholung mit 60 FPS Begrenzung und isoliertem user:// Sonnenhain-Ernte-171051 über Menü. Test/Ernte/test.log und testReload.log bestanden, W über Wurzel bis x 6.87, Kerbe nach Neustart, Faust und Eisenaxt, einzelne Gutschriften. Weitere Formen über direkten Trefferaufruf. Import in Spiel erfolgreich. Keine Hörabnahme, Fernansichtsserie, Messung der Bildzeiten oder Prüfung beider Hände mit Fackel. Krone schwebt nach Stammbruch. Nur Sonnenhain-Studie geändert.

## Sonnenhain · Fällschnitt
Verlauf/Sonnenhain/Spiel/{starter_island,forest,hain,survival}.gd. Die generierten Baumteile merken sich ihren Träger. Die Zuordnung entsteht auch beim Laden aus dem Inselplan ohne Speicherformatänderung. Schnitt entfernt natürliche abhängige Teile, schreibt pro Holzteil eine Einheit im selben Speichervorgang gut und lässt nur die Modelle kurz kippen und schrumpfen. Keine physische Fallkollision. Früher schwebende Kronen werden erst beim weiteren Schnitt darunter erfasst. Lichtwald unverändert.

Godot 4.7.2 Compatibility M3 über Menü in Sonnenhain-Fall-18022. Test/Faellen/b.log und bReload.log mit FELL PASS, BRANCH PASS und ROOT PASS. Stamm über Handaktion, 41 zugeordnete Zellen inkl. Schnitt und einem als platziert markierten Testblock, 14 Holz vor und nach Neustart. Nachbarstamm und Testblock vorhanden. Ast und Stumpf mit vier Wurzeln separat über Trefferfunktion geprüft. Keine Langzeit- oder Balancemessung.

## Sonnenhain · Die Bruchlandung
Verlauf/Sonnenhain/Spiel. Neue Welten starten in einer bewachsenen Mulde bei (-5,21). starter_island.gd erzeugt Stufe und Holzreste. survival.gd speichert die neue Geländevariante, übernimmt den Stein in den freien linken Platz und lässt damit Erde in einem Schlag lösen. campaign.gd führt über den Aufstieg zum Luftschiff, speichert die Einführungsphase und erklärt die Trümmer. vault_art.gd ergänzt Rauch bis zur Reparatur und zwei Holzstapel, main.gd den Auswahlrahmen. crafting.gd benötigt für die Steinspitzhacke ein Holz und einen scharfkantigen Stein. Rezept, Erdabbau und Rauch gelten auch für bestehende Welten. Keine neue Pflicht für Altstände.

Godot 4.7.2 Compatibility M3, Menü in isoliertem Sonnenhain-Strand-18036. Erste Testläufe blieben an einem Baum über der Stufe hängen. Baum nur für das neue Layout ausgelassen. Zwei Skriptfehler beim Einbau der Trümmer beseitigt. Test/Strand/f.log und fReload.log fehlerfrei. Bewegung per W, Blick und Aktionen per Testskript, aus der Mulde zum Reparaturfenster, Neustart, Holzabbau und Herstellung mit Bestandsprüfung. Keine Altstände geöffnet. Automatische Sprunghilfe gilt nur beim geraden Anlaufen der freigegrabenen Stufe. Kein vollständiger Reparaturtest.

## Sonnenhain · Der verschüttete Burgkeller
Verlauf/Sonnenhain/Spiel. starter_island.gd führt vom Burgweg über einen östlichen Abzweig, zwei abbaubare Erdblöcke und eine Treppe zur ersten Ader. vault_art.gd ergänzt Tor, Pilze und Licht. campaign.gd speichert Kellerlayout und ersten natürlichen Eisenfund getrennt. Neue Route nur in neu angelegten Welten. veins.gd variiert Form, Vertiefung und Glanzkanten für alle Eisenadern, auch im Bestand. Nach dem ersten Erz übernimmt wieder die bisherige Aufgabenfolge.

Godot 4.7.2 Compatibility M3. Nach Korrektur von Typfehler, Wegpunktprüfung und versperrtem Abzweig mehr Kopffreiheit und weniger Blaulicht. Vergleich Test/Keller/dVein.png und eVein.png. Abschlusslauf Test/Keller/full.log und fullReload.log, isoliertes Sonnenhain-Keller-18105. Menü, Bruchlandung, Wrack, Handwerk ohne zusätzlich erzeugte Materialien, Abzweig, Erdabbau, Eisenabbau, Neustart mit einem Erz, offener Weg und Rückweg mit W und Sprung bis vor den Bogen bestanden. Automatisiert mit Bewegungseingaben und direkten Spielaktionen, keine manuelle Bedienprüfung sämtlicher Menüs. Alte Spielstände nicht geöffnet. Keine Messung der Grafikleistung.

## Sonnenhain · Zwillingsburg
Neue Welten nutzen twin_island.gd. Das gespeicherte Merkmal twin_layout trennt die neue Insel vom bisherigen Aufbau. Alte Spielstände behalten die frühere Route. Beim Laden wird Blocktyp 9 als Stein gelesen. Gold als Währung und das separate Wüstenmaterial Sonnengold bleiben erhalten.

Vorlage aus dem bereitgestellten Video um 04:54 für Hof, helle Doppeltore und Ruinenmauerwerk sowie um 06:37 für die Stimmung der Portalhöhle. Eigener Grundriss mit zentraler Wiese, seitlichen Waldgruppen und zwei verschütteten Treppen. Beide münden in dieselbe Halle. Eisen an den Flanken, Fragmente hinten, Schmiede links und Portal mittig. Die Rückkehrposition liegt vor dem Portal. Sicherung und Prüfaufnahmen unter Verlauf/Sonnenhain/Test/Zwillingsburg.

Godot 4.7.2, isolierte Welt Burg-19211. b.log und bReload.log prüfen Start, Spitzhacke, linken Abstieg, Eisen, Neuladen, Portalmenü, Interaktion neben der Schmiede und rechten Aufstieg mit Sprüngen. Von unten zuerst den unteren Erdblock lösen. Keine Portalreise oder Altstandsmigration getestet.

## Teamvorbereitung
Separates lokales Repository Sky-Adventure auf main mit unveränderten Ressourcenpfaden, Produktion, Quelle und Referenzanalysen. Die Teamkopie nutzt in project.godot den Profilnamen Sonnenhain-Team, damit frühere Spielstände separat bleiben. Das Ursprungsprojekt bleibt als Rückweg erhalten. README.md, TEAM.md, VISION.md, ARCHITEKTUR.md, QUALITAETSSTANDARD.md und AGENTS.md regeln den Einstieg, .gitignore und .gitattributes den Dateiumgang. Keine Veröffentlichung.
Frischer Git-Klon mit Godot 4.7.2 unter macOS headless importiert. Nach blockiertem Sandbox-Schreibzugriff und Korrektur des Testskripts für den Ladebildschirm war der Menütest mit isoliertem Profil Probe-skyteam.dwwWiY erfolgreich. Neue Welt und Neustart je 21’533 Blöcke. Keine Sichtprüfung, keine Windows-Prüfung und kein Abgleich über GitHub.

## Sky-Adventure-33 · Hauptversion

[Spiel/project.godot](Spiel/project.godot) ist der gemeinsame Stand. Der Mac-Starter öffnet ihn ohne verschachtelten Klon. Gras V42, Stamm V17 und Fackel V22 samt Quellen sind integriert. Godot 4.7.2, Apple M3, isoliertes Profil. Menü, neue Insel, 341 Stammsegmente, 24 Feuerphasen, Handfackel, platzierte Fackel und Speichern geprüft. Windows und bestehende Spielstände ungeprüft. [Anleitung und Bild](README.md).

## Terrainbündelung und Lichtwaldgrenzen

Spiel/main.gd und terrain_batches.gd gruppieren identische unbewegte Bodenmeshes in 16³-Zellen ab drei Instanzen. Die Einzelkollisionen und der separate Schattenpfad bleiben bestehen. survival.gd löst getroffene Blöcke für die Bewegung aus der Gruppe. window.gd sammelt nur direkt angrenzende Nachbarn während des Aufbaus oder Entladens. Die Startinsel bleibt vollständig geladen.

Godot 4.7.2 Compatibility auf Apple M3, isoliertes Profil, neue Welt über Menü. 1280 × 800, VSync aus, feste Simulationsschritte bei 60 Hz, Spielerphysik angehalten. Kamerapfad für i = 0 bis 154 ab (2.8, 1.351, 10.2), z minus 0.018 je Schritt, Drehung Y = 0.55 + sin(i × 0.04) × 0.45, Kamera X = −0.24. Letzte 100 Bilder ausgewertet. Median der Zeichenaufrufe 7881 → 3815. Abschnitt vor frame_post_draw im Median 36.82 → 22.74 ms, P95 43.15 → 24.29 ms. Keine Messung der gesamten Framezeit. Weltaufbau 4367 → 4308 ms bei 21533 Blöcken, kein belastbarer Startvorteil. Einzelbild 54 mit mittlerer absoluter RGB-Abweichung unter 0.013 je Kanal von 255.

Treffer, Entfernen und Neusetzen einer gebündelten Graszelle geprüft. Lichtwald Seed 333, Fenster bei z=12 auf x=140, 157, 174 und 140 jeweils bis zum Leerlauf geladen. 21 Chunk-Ladevorgänge und 17678 freigegebene Blockkörper, Rückkehr erfolgreich. Der Test misst keine Laufzeitspitzen während echter Spielbewegung.

## Startinsel · Verdeckter Untergrund

Spiel/main.gd speichert vollständig eingeschlossene natürliche Untergrundzellen der Typen 0, 1, 2, 6 und 10 unter y=0 beim Laden als BuriedCell. Die erste freigelegte Seite erzeugt Körper, Visual und Bounds sofort. Einmal aktive Körper bleiben bis zum Neuladen erhalten. Platzierte Blöcke, Erze und Baumformen bleiben aktiv. Spiel/survival.gd und Spiel/campaign.gd unterscheiden zwischen Daten und Körpern. Das Speicherformat bleibt gleich.

Godot 4.7.2, Apple M3, isoliertes Profil, Kamerapfad wie im vorigen Eintrag. 21 533 gespeicherte Blöcke, 13 441 aktive Blockkörper, 8 092 eingeschlossene Zellen mit je sechs geprüften Nachbarn. 24 276 Szenenknoten entfallen. Einzelmessung beim Start 4308 → 4096 ms. Renderabschnitt Median 22.74 → 22.51 ms bei unverändert 3815 Zeichenaufrufen. Bild 54 mittlere absolute Abweichung je RGB-Kanal unter 0.007 von 255. Keine Änderung der Grafikparameter. Treffer und Neusetzen, Freilegen bei (-30,-1,-9) samt Kollisionsstrahl, Lichtwaldwechsel und erneutes Laden mit 21 532 Zellen und erhaltener Grabung bestanden. Kein Test mit echten Spielständen.

## Weltstart, Stammfarben und Boden an der Bruchlandung

Der Mac-Starter vergleicht vor dem Editorimport die Dateimetadaten von Spielquellen, Importen und Engine mit dem letzten erfolgreichen Durchlauf. SONNENHAIN_REIMPORT=1 erzwingt den Import. Spiel/voxel_mesh.gd und main.gd verwenden identische Blockflächen über Materialvarianten hinweg erneut. survival.gd und campaign.gd speichern erst nach der Werkbankplatzierung. atelier.gd verwendet die linearen Vertexfarben des Stammexports. Die beiden natürlichen Holzstapel gelten für die Berechnung benachbarter Flächen als offen.

Godot 4.7.2 Compatibility, Apple M3, isolierte Testkopie. Mac-Starter mit --headless --quit gemessen, kein interaktives Laden in diesen Zahlen. Erster Lauf 4,69 s, Wiederholung 1,18 s, nach geänderter Quelle 4,71 s. Separate neue Welt wie im vorigen Kameratest 4096 → 4076 ms bis zum nächsten Bild. Kein belastbarer Vorteil bei der ersten Darstellung. Der Renderabschnitt des ersten Bildes beanspruchte in der separaten Profilierung rund 2,8 s. Unveränderte Grafikparameter, 341 Stammsegmente, obere Grasflächen unter beiden Stapeln, Abbau, Strahlprobe, Neusetzen, Lichtwald und erneutes Laden der Grabung geprüft. [Rinde](Asset-Skripte/Rinde-Spieltest.png) und [Boden](Asset-Skripte/Bretter-Spieltest.png).

## Nahansicht der Blöcke

Asset-Skripte/build.py berechnet die vier V42-Varianten mit 192 statt 64 Abtastschritten oben, dichterer Seitenabtastung und vier Mustern je Ausgabepixel. In Spiel/art/atelier liegen zwei Atlanten mit je 1024² Pixeln. Spiel/blocks.gdshader blendet die groben Raster an Erde, Stein und Biomflächen bis fünf Einheiten Entfernung wieder ein. Mipmaps und anisotrope Filterung für die Atlanten inklusive art/soft/pigment_atlas.png. Mehr Texturspeicher, keine zusätzlichen Terrainpolygone.

Godot 4.7.2, M3 Compatibility, isolierte neue Insel, 1280 × 800. Gleiche Kameras für Gras, Erde und Fernansicht in Asset-Skripte/Nahvergleich. Treppen an Grasmustern und harte Rastergrenzen an der Erdkante reduziert. Keine Leistungsstudie oder Prüfung aller Biome.

## Erde und Gras V42

Asset-Skripte/erde.py verwendet die Farbfunktion des Grasblock-Skripts ohne Grasdecke und ergänzt die Lehmflecken nach oben. build.py startet den Schritt beim Neubau. Spiel/main.gd und blocks.gdshader verwenden für normale Erde vier Varianten aus art/atelier/erde.png mit Mipmaps und anisotroper Filterung. Auf einer temporären Wand in Godot 4.7.2 auf Apple M3 aus der Nähe und Entfernung geprüft, zusätzlich an der Startinsel. [Spielaufnahme](Asset-Skripte/Erde-Spieltest.png). Inventarbild und gehaltenes Modell unverändert.

### Durchgehende Erde
Asset-Skripte/erde.py erzeugt die periodische erde.png. Spiel/main.gd und blocks.gdshader verwenden die ursprünglichen V42-Motive in Originalgrösse mit durchgehenden Übergängen zwischen Erde und Grasuntergrund. Godot-Test mit vier Reihen und wechselnder Grasdecke bestanden, siehe Asset-Skripte/Erdwand-Spieltest.png.

Die Schnörkel in Asset-Skripte/erde.py verwenden durchgehende Pinselzüge für Kontur, Licht und Schatten. Godot-Nahaufnahme in Asset-Skripte/Erde-Nahaufnahme.png. Auflösung und Shader bleiben gleich.

### Stein V5 und Werkzeugfortschritt
Die freigegebene Blender-Studie liefert zwei periodische Farbtexturen mit Relief im Alphakanal und neun Bruchstücke je Trefferstufe (Frames 30/50/70). Asset-Skripte/Stein-V5/Stein.py mit Blender 5.3 im Hintergrund in einem leeren Arbeitsordner ausführen, anschliessend vom Projektstamm aus Blender mit -b Pfad/Stein.blend -P Asset-Skripte/Stein-V5/export.py starten. Die geprüften Laufzeitdaten liegen in Spiel/art/atelier. Beim Import Alpharandkorrektur auslassen.
Spiel/main.gd, blocks.gdshader, stone_break.gd und survival.gd verwenden die getroffene Fläche, lösen nur beschädigte Blöcke aus dem Sammelmesh und ersetzen deren Schatten. Stein fliegt als Würfel zur Leiste. Der Inventareintrag wird bereits beim Abbau gespeichert. Eigene Biomfarben und der Kalkstein am Wasser bleiben bestehen.
crafting.gd, campaign.gd, hain.gd und survival.gd regeln den Einstieg. Erde, Gras und Holz benötigen mit dem scharfkantigen Stein vier und mit der Steinaxt zwei Treffer. Stein, Eisen und Fragmente sind für den scharfkantigen Stein gesperrt und kosten mit der Steinaxt vier Treffer. Schaden bleibt beim Werkzeugwechsel anteilig erhalten. Normale Blockrisse gelten wie bisher nur für die laufende Sitzung.
Test mit Godot 4.7.2 auf Apple M3 in separater Kopie mit eigenem Nutzerordner SteinTestV5_33. Spieltest.gd.txt nur dort als probe.gd über --script res://probe.gd ausführen. Menü, Treffer oben und seitlich, Baum, Werkzeugwechsel, Sperre, Inventar, Schadensfolge 1/2/3 an einem Testtier und erneutes Öffnen bestanden. Bilder im selben Ordner. Gegnerpfad anhand der gemeinsamen Schadenswerte geprüft, kein kompletter Kampfdurchlauf.

### Stamm V18
Die Aufnahme vom 25.12. bei 7,87 s zeigt lange versetzte Rindenleisten und kantige Kerben. Asset-Skripte/rinde.py liest die V17-Spirale direkt und erzeugt über build.py das UV-Modell stamm.glb und holz.png für Spiel/atelier.gd. Spiel/hain.gd dreht die schmaleren Segmente und passt die Trefferbreite an. Godot 4.7.2, isolierter Menütest Rinde18_33, Vergleich 1280 × 800 und vier Treffer auf Stamm (-5,2,8), danach erfolgreich neu geladen. Bilder in Asset-Skripte/Rinde-V18. Wurzel- und Astmodelle bleiben separat.

### Wald V19 – Startinsel
Die Bildvorlage zeigt einen breiten, gestuften Fuss mit senkrechten Rippen, kurzen grünen Blättern und einer schmalen Stammsilhouette. Im Vergleichsbild VorBaum waren zuvor die Blockwechsel und lichte Stellen der Krone deutlich sichtbar.
Spiel/waldrinde.gd (+ UID) formt die V18-Rinde in geteilten Modellen mit fünf versetzten Rippen, angeglichenen Endringen und eigener Schnittfläche. Spiel/hain.gd und hain.gdshader verbinden den Fuss mit dem zweiten Abschnitt und ergänzen abgerundete Blattspitzen im selben Kronenmesh. Die seitlichen Wurzelzellen und ihre separate Holzernte entfallen. Spiel/survival.gd prüft beim Laden alte Wurzelplätze gegen die Inselvorlage und schützt gesetzte Blöcke.
Godot 4.7.2, Apple M3, separate Kopie Rinde18_33 mit eigenem user:// über das Menü. 21 399 statt 21 533 Zellen. Vier Steintreffer am Fuss, zwei Axttreffer am Anschluss, Speichern, Neuladen und Schutz gesetzten Holzes bestanden. Separater V18-Teststand verlor genau 134 Wurzelzellen, beim Fällen am vierten Segment fielen 26 Laubzellen. Bilder und Test unter Asset-Skripte/Wald-V19. Spieltest.gd.txt nur in der isolierten Kopie als probe.gd mit passendem Ausgabeordner ausführen. VorBaum und WaldBaum zeigen denselben Kontrollbaum, Insel zeigt den regulären Standort. Keine Messung der Bildrate im dichten Wald. An einzelnen Übergängen bleiben Unterschiede in der Rindenzeichnung sichtbar.

### Wald V20 – Stufen und Blattwürfel
Vorlage mit roten Kreisen zeigt versetzte helle Absatzkanten und breite Rindenplatten. Der Fuss nutzt in Spiel/waldrinde.gd zwei Abschnitte mit vier versetzten Höhen und durchgehenden Flanken. Erst ab dem dritten Block beginnt der normale Stamm. Radiale Schnittflächen vermeiden helle Dreiecke über den Rillen. Asset-Skripte/rinde.py erzeugt in Blender 5.3.1 Spiel/art/atelier/stamm.glb und holz.png mit acht reliefierten Rindenfeldern und der bisherigen Stirnzeichnung. Spiel/hain.gd verbindet sie mit verjüngten Ästen und sechs lockeren Blattgruppen. Die Form der Blätter variiert stabil mit der Position.
Godot 4.7.2 auf Apple M3, isolierter Nutzerordner Rinde18_33. Test wie Wald-V19/Spieltest.gd.txt über das Menü mit identischer Kamera. Vier Steintreffer, zwei Axttreffer, Speichern und erneutes Laden bestanden. Wald-V20/Ringtest.gd.txt ergab an den geprüften Übergängen weniger als 0,000001 Block Abstand. Bilder in Wald-V20. In der Nahaufnahme verschwanden die vorher sichtbaren hellen Spalten. Die Spiralen können sich wiederholen. Kein Langzeittest der Bildrate.

### Wald V21 – vier Seiten mit je drei Stufen
Die markierten Bäume zeigen drei Absätze mit breiter Vorderfläche und weichen Kanten. Spiel/waldrinde.gd formt vier Vorsprünge entlang der Weltachsen über zwei Blöcke. Die Maserung dreht unabhängig davon. Der innere Kreis der Schnittfläche bewahrt die Spirale. Spiel/hain.gd passt die Kollisionshülle an. Sie überbrückt die kleinen Vertiefungen zwischen den Vorsprüngen.
Godot 4.7.2 auf M3, isolierte Menü-Testwelt Rinde18_33 wie V19. Vergleich mit V20 bei gleicher Kamera sowie frontal, diagonal und auf der Insel. WaldOben zeigt zur Kontrolle nur den untersten Block des Testbaums. Alle acht Drehungen an den Übergängen unter 0,000001 Block Abstand. Abbau mit Stein und Axt, Speichern und Laden bestanden. Testskripte und Aufnahmen unter Asset-Skripte/Wald-V21.

### Klarheit V22
Nahaufnahme V21 zeigt breite Farbübergänge am Schnörkel trotz nativer 3D-Auflösung. In Asset-Skripte/rinde.py die gemalten Übergänge für Holz und Schnittflächen verengt, Lichtkanten auf weichen Schatten gesetzt. Spiel/art/atelier/holz.png in Blender 5.3.1 neu erzeugt. Das exportierte stamm.glb blieb bytegleich. Spiel/project.godot nutzt 4× MSAA, 8× anisotrope Filterung und einen leichten Mipmap-Bias von −0,22. Keine nachträgliche Schärfung des HUD.
Godot 4.7.2 auf Apple M3 in isolierter Menü-Testwelt Rinde18_33. Identische Kameras bei 1280 × 800 vor und nach der Änderung, Einstellungen zur Laufzeit geprüft. Nahvergleich ohne Skalierung unter Asset-Skripte/Klarheit-V22/vor22.png und neu22.png. Abbau mit beiden Werkzeugen, Speichern und Laden bestanden. Höhere GPU-Last möglich, keine belastbare FPS-Messung in Retina-Vollbild.

### Stilreferenzen und Kamerafahrt
STILREFERENZEN.md verbindet die gestalterischen Entscheidungen mit Spielbildern und Quellen. AGENTS.md und GESTALTUNG.md verweisen für künftige Aufgaben darauf. Keine neue Modelländerung. Godot 4.7.2, Apple M3, isolierter Menüstart unter Rinde18_33 bei 1280 × 800. Kamerafahrt über 61 Bilder abgeschlossen. Anfang, Mitte und Ende zeigen durchgehend erkennbare Rinde und geschlossene Anschlüsse. Bilder und Test unter Asset-Skripte/Klarheit-V22. Einzelbilder belegen keine durchgängige Flimmerfreiheit. Vollbildleistung bleibt offen.

## Sonnenhain · Blockbruch V8 · 27.12.2026

Aus dem bereitgestellten Sonnenhain-V7-Generator entstanden in Blender 5.3.1 vier Modellreihen mit je vier Zuständen. In Asset-Skripte/Bruch-V8 liegen Generator, Blender-Szene (Bilder 1–100 Abbau, 110 Vergleich, 120 Steinbruch) und Bildvergleiche. Für einen erneuten Export im Hintergrund SONNENHAIN_OUT auf einen separaten Ausgabeordner setzen. Die Modelle liegen darin unter Bruchlabor/sonnenhain/modelle.

Spiel/main.gd und blocks.gdshader verwenden für normalen Naturstein wiederholbare blaue Gesteinsschichten und Relief aus Spiel/art/bruch_v8. Intakte Blöcke behalten das gemeinsame Terrain-Mesh. Spiel/survival.gd lädt beim ersten Treffer je Typ und Stufe das passende Bruchmodell und speichert das Mesh im Arbeitsspeicher. Die Aussenhaut bleibt im Weltmaterial, damit die Zeichnung beim Schlag erhalten bleibt. Der Kern ist abgesetzt. Mauerstein und Türkisziegel teilen sich die Steinbrick-Geometrie. Die Fasen werden pro Fragment berechnet und variieren leicht, damit ein schmaler Splitter den Schliff der grösseren Stücke nicht begrenzt. Werkzeugwerte, Baum, Eisen und Speicherformat bleiben unverändert.

Geprüft in Godot 4.7.2 auf Apple M3, GL Compatibility, 1280 × 800, isoliertes user:// Rinde18_33. Über das Menü neue Insel gestartet, Testreihe per Skript platziert und Treffer über _apply_impact ausgelöst. Fünf Blocktypen, drei Bruchstufen, erneuter Geometrieaufbau, vierter Treffer, Beutezuwachs und Inventar nach erneutem Öffnen bestanden. Scharfkantiger Stein an hartem Material blockiert. Steinaxt auf Erde und Gras aus sechs Richtungen je zwei Treffer. GLB-Grenzen und Flächen auf sechs Seiten geprüft. Vergleich in Bewegung mit identischer Kamerafahrt. Offen bleiben die visuelle Abnahme, Sonderklimata und eine Messung möglicher kurzer Ladepausen beim ersten Treffer.

## Sonnenhain · Eisenerz V1 · 27.12.2026

Beobachtung aus den bereitgestellten Nahaufnahmen und dem Video bei 4,5–5,5 und 6,33–6,59 Sekunden. Breite Metallstücke unterschiedlicher Höhe bleiben am aufbrechenden Gestein. Die Färbung variiert in kleinen, teils versetzten Vierecken. Ein kurzer Lichtreflex erfasst nacheinander die erhabenen Flächen.

Umsetzung in Spiel/iron.gd und iron.gdshader. Acht wiederverwendete Anordnungen aus vier Grundmustern, ein Mesh pro freier Seite, abgerundete Kanten mit annähernd konstanter Breite. Die Platten sind Kinder von Visual und übernehmen dessen Schlagbewegung. Der weisse Streifen wandert in Blickkoordinaten mit je Block versetzter Phase, gewählter Abstand 4,5 Sekunden. Spiel/main.gd und survival.gd verwenden für reguläres Eisen dieselben Terrain- und Bruchmeshes und Splitter wie für Naturstein V8. Die Beute bleibt Erz. Spiel/veins.gd enthält nur noch die bisherige Schlüsselsteinzeichnung.

Test über Menü und neue Insel im isolierten Rinde18_33 unter Godot 4.7.2, Apple M3, GL Compatibility. Kontrollierte Kamerafahrt und vier Steinaxt-Schläge mit bewegtem Handmodell, drei Bruchstufen, unveränderte Metallmeshes nach Geometrieaktualisierung, +1 Erz im Inventar auch nach erneutem Laden. Scharfkantiger Stein abgewiesen. Sechs Seiten verdeckt und erneut freigelegt. Getrennte Darstellung für Schlüsselstein, Gold und ein regionales Erz geprüft. Keine vollständige Expeditionsrunde. Bildabnahme offen. Unter Asset-Skripte/Eisenerz-V1 liegt ein sechssekündiger stummer Spielmitschnitt der Testreihe.

## Sonnenhain · Eisenerz V2

Die Nahaufnahme und das Video bei 4,83–5,22 s zeigen unterschiedlich tiefe Metallgruppen an den Steinrändern. In Spiel/iron.gd liegen Riegel mit verschiedenen Fronttiefen teilweise übereinander. Jede Ecke erhält einen eigenen reproduzierbaren Radius. Spiel/iron.gdshader mischt zwei versetzte Grössen von Metallfacetten mit kurzen polierten Stellen an der Rundung. Einzelne Stücke haben einen gezeichneten, spitz auslaufenden Riss mit heller Gegenkante. Die kleinen Risse bleiben beim Schlag unverändert. Der Stein nutzt weiter die drei V8-Stufen.

Godot 4.7.2 im isolierten Rinde18_33 über neues Menüspiel geprüft. Gleiche Kamerafahrt wie V1, acht Varianten auf seitliche Grenzen und Dreiecksorientierung geprüft, sechs Seiten verdeckt und freigelegt, Schlüsselstein, Gold und Regionalerz separat geprüft. Scharfkantiger Stein blockiert, drei Zwischenzustände mit gleichen Metallmeshes, vierter Axtschlag gibt ein Erz, Beute nach Laden erhalten. Sechs Sekunden Testfahrt unter Asset-Skripte/Eisenerz-V2. Sichtprüfung bei Tageslicht, Höhlenlicht bleibt offen.

## Sonnenhain · Eisenerz V3 · Beleuchtung

Referenzvideo um 7,48 s und 39,65–42,38 s. Im Fackellicht nehmen die zugewandten Metallflächen warme Farben an, die abgewandten Seiten bleiben dunkel. In V2 waren die polierten Kanten selbst im Kontrollbild ohne Licht sichtbar. Spiel/iron.gdshader berechnet in V3 den gerichteten Glanz pro Lichtquelle mit Lichtfarbe, Abschwächung, Einfallswinkel, Blickwinkel und lokaler Rauheit. Intensive Reflexe werden weich begrenzt. Der diagonale Glanz hat keine konstante Eigenleuchtkraft mehr. Unveränderte Geometrie, Fackel und Weltbeleuchtung.

Godot 4.7.2, GL Compatibility, Apple M3. Vergleich in einer separaten Menüwelt Rinde18_33 bei Sonne, Höhlenschatten, warmer Lichtenergie 0,25 / 1,1 / 2,2, kaltem Punktlicht und verschiedenen Abständen. Kontrolltest ohne Licht in abgeschlossener Kammer. In der echten Burgkeller-Geometrie bei (5, −6, −21) Kamerafahrt mit Handfackel und vier Steinaxt-Treffern. Drei Bruchzustände, Beute und erneutes Laden geprüft. Aufnahme unter Asset-Skripte/Eisenerz-V3. Andere Renderer nicht getestet.

## Erdreich V2 und helleres Eisen

Asset-Skripte/erde.py erzeugt aus den V42-Pinseln eine umlaufende Textur für fünf mal fünf Blöcke mit unverändert 512 Pixeln pro Block. Abstände, Auswahl und Grössen der Schnörkel variieren reproduzierbar. Spiel/art/atelier/erde.png und Spiel/blocks.gdshader gemeinsam aktualisieren. Wand und Boden verwenden kontinuierliche Weltkoordinaten. Die Erdschicht unter Gras teilt die Abbildung mit normaler Erde. Grashalme variieren in Breite und Höhe, Wiesentöne in grossen Bereichen. Spiel/iron.gdshader verwendet hellere Silbertöne bei unveränderter Lichtberechnung.

Godot 4.7.2, Apple M3, GL Compatibility, isolierte Menüwelt Rinde18_33. Vergleich einer 19 Blöcke breiten Testwand, gemischter Flächen, Nahansicht und Kamerafahrt. Gegenüberliegende Pixel der Erdtextur weichen je Kanal höchstens 3 von 255 ab. Eisen bei Sonne, Schatten, Fackel und kaltem Licht geprüft. Grössere Erdtextur mit höherem Speicherbedarf, keine Leistungsmessung.

### Grünes Schlüsselsteinerz V1
- Die fünf Nutzervorlagen zeigen ruhige Schieferflächen neben grün durchzogenen Quadern und ein längliches Rohfragment. Eigene Geometrie und Shader in Spiel/veins.gd und veins.gdshader mit acht ortsfesten Varianten, drei eckigen Motiven und laufenden Helligkeitswechseln. Nur freie Flächen tragen Erz. Die Adern leuchten selbst und sind keine Lichtquellen für die Umgebung.
- Spiel/main.gd und survival.gd verwenden Naturstein V8 für Träger, Erschütterung und alle Brüche. Der Fund fliegt als Modell zum Rucksack. Spiel/crafting.gd verweist auf die neuen Modelle und Miniaturen in art/finds/green_fragment und green_key. Spiel/campaign.gd nennt grüne Fragmente. Rezept, IDs, Portal und Speicherformat bleiben erhalten.
- Blender 5.3.1 im Hintergrund mit Asset-Skripte/Schluesselstein-V1/funde.py erzeugt GLB und PNG neben dem Skript. Nur die vier Ausgaben nach Spiel/art/finds übernehmen.
- Godot 4.7.2, M3 Compatibility, 1280×800, isoliertes user:// Rinde18_33 über Menü. Vergleich mit Fackel bei gleicher Kamera, Kamerafahrt ohne Fackel. Am Kellerblock (3,-6,-27) Treffer per Testskript ausgelöst. Scharfer Stein blockiert, drei V8-Bruchnetze samt stabilem Erz nach Neuberechnung geprüft, vierter Axttreffer gibt ein Fragment. Zwei Testfragmente ergänzt, Waldschlüssel geschmiedet und Schlüsselbestand sowie abgebauten Block nach Neuladen geprüft. Portalreise und andere Schlüsselvarianten nicht getestet. Abschliessende Farbwortkorrektur im Hinweis separat vorgenommen.

### Schlüsselsteinerz V2
Die Nahaufnahme zeigt leicht schiefe, stellenweise ineinander gewachsene Quader. V1 wirkte zu regelmässig. Spiel/veins.gd variiert Neigung, Grösse und Lage in 24 ortsfesten Kombinationen. Unterschiedliche Tiefen bei überlappenden Stücken halten die Vorderflächen getrennt. Spiel/veins.gdshader zeichnet versetzte Schichten, kurze Bruchlinien und gerichtete Lichtimpulse entlang der eckigen Kanäle. Die dunkleren Stücke bleiben frei von Runen. Fund und Rezept unverändert.
Godot 4.7.2 auf M3, Compatibility, 1280 × 800, isolierter Menüstart in Rinde18_33. Vergleich mit V1 aus gleicher Kamera mit und ohne Fackel, Nahfahrt, Werkzeugblockade, vier Axttreffer, Mesh-Erhalt bei Neuberechnung, Ertrag, Schmieden und Neuladen bestanden. Kein Leistungstest bei grossen Erzfeldern.

### Schlüsselstein V3
Schiefer im Erzshader veins.gdshader auf 39 % des bisherigen Schichtkontrasts reduziert. crafting.gd lädt für die zwei grünen Funde Szenen unter art/finds mit keystone_flow.gd und gemeinsamem Shader. Modellkoordinaten halten das bewegte Licht beim Tragen am Objekt. survival.gd passt Grösse und Lage an. Blender 5.3.1 mit Asset-Skripte/Schluesselstein-V3/funde.py erzeugt GLB und statische PNG für den Rucksack.
Godot 4.7.2 Compatibility 1280 × 800 in isolierter Kopie über Menü. Kellerabbau, Schmieden mit ergänzten Testfragmenten, beide Hände, Inventar und erneutes Laden geprüft. Andere Seitenverhältnisse und Portalreise offen.

### Eisenfund V1
Das Inventarbild zeigt einen kompakten Stapel. Fünf leicht versetzte Metallstücke mit hellen Fasen und dezenten rechteckigen Farbflächen bilden einen Fund. Blender 5.3.1 mit Asset-Skripte/Eisenfund-V1/eisen.py erzeugt ore.glb und die konturierte Miniatur ore.png für Spiel/art/finds. Spiel/survival.gd verwendet das Modell im Flug und auf der offenen Hand. Erzblock und Barren bleiben unverändert.
Godot 4.7.2 Compatibility, 1280 × 800, Menü mit isoliertem user:// Rinde18_33. Testblock per vier Axttreffern abgebaut. Ausbeute eins, für den Rucksackvergleich auf 14 ergänzt. Beide Hände bei Tageslicht, Rucksack, Schmelzen eines Barrens und Erzbestand nach erneutem Laden geprüft. Höhlenbeleuchtung am Fund offen.

### Laub V2
Spiel/waldrinde.gd erzeugt je natürlicher Blattgruppe zwei bis vier kleinere, leicht geneigte Würfel mit versetzten Höhen. So bleiben Lücken zum Stamm. Bodenbewuchs, Laubzellen, Kollision und Holz bleiben unverändert. Godot 4.7.2 Compatibility, isolierter Menüstart Rinde18_33, 1280 × 800. Vergleich desselben zehn Blöcke hohen Testbaums aus drei festen Blickwinkeln. Keine separate Abbauprüfung.

### Laub V3
Spiel/hain.gd versetzt äussere Gruppen zum Stamm und ergänzt an unteren Ästen seitliche Blattbüschel als Teil des Astes. Spiel/waldrinde.gd erzeugt für innere Gruppen versetzte Blätter zu beiden Nachbarseiten. Keine neuen Blockzellen. Isolierter Menüstart Godot 4.7.2 Compatibility, 1280 × 800. Zehn Block hoher Testbaum aus fünf Winkeln geprüft. Baumabbau nicht erneut getestet.

### Laub V4
Spiel/hain.gd verteilt die vorhandenen Blattzellen auf versetzte Kreisabschnitte und verkürzt Äste auf 55 Prozent. Versatz als Vector3 in tree_shapes. waldrinde.gd und hain.gdshader runden Blattwürfel stärker und variieren Grünflächen. main.gd und survival.gd berücksichtigen die neuen Positionen für Markierung und Falllogik. Speicherzellen und Zuordnung zu Ästen bleiben erhalten. Godot 4.7.2 Compatibility über isolierten Menüstart bei 1280 × 800. Fünf Perspektiven am Testbaum, 34 Trefferzentren geprüft, direkt ausgelöste Fällroutine ab Höhe vier entfernt alle Blätter. Keine Spielstandmigration oder manuelle Klickprüfung.

### Laub V5
Vier gewölbte Schirme und ein eigener Blattschopf. Spiel/hain.gd verteilt bestehende Blattzellen auf vier Höhen und richtet die Gruppen radial aus. Spiel/waldrinde.gd senkt die äusseren Würfel ab. Spiel/survival.gd erkennt die neuen Transform3D-Einträge beim Fällen. Godot 4.7.2 Compatibility im isolierten Menüstart, 1280 × 800. Fünf Blickwinkel, 34 Trefferzentren und Fallroutine am zehn Blöcke hohen Testbaum geprüft. Alte Spielstände nicht separat getestet.

### Laub V6
Spiel/hain.gd variiert Neigung, Höhe, Breite und Lücken pro Schirm mit lokalem, standortabhängigem Zufall. Spiel/waldrinde.gd erzeugt ein bis vier Blattwürfel pro Gruppe mit Einzelblättern, Seiten und Hängespitzen. Blockzahl und Abhängigkeiten bleiben gleich. Godot 4.7.2 Compatibility, isolierter Menüstart, drei gleich hohe Testbäume. 95 Trefferzentren geprüft, Fallroutine für alle drei ab Höhe vier erfolgreich. Kein separater Test alter Spielstände.

### Laub V7
Spiel/hain.gd variiert Höhe und Breite der Schirme stärker und wählt standortabhängige Zwischentriebe. Spiel/waldrinde.gd ergänzt einzelne Blätter und kurze hängende Gruppen zum Stamm hin. Sie gehören zum vorhandenen Blattmesh ohne eigene Trefferfläche. Godot 4.7.2 Compatibility im isolierten Menüstart, drei Testbäume, 95 Trefferzentren und Fallroutine geprüft.

### Laub V8
Spiel/hain.gd wählt für 11 von 16 statt 9 von 16 Zufallswerten Zwischentriebe. Schirmform unverändert. Godot 4.7.2 isoliert über Menü, drei Testbäume mit V7 verglichen, 95 Trefferzentren und Fällroutine geprüft.

### Teamübergabe nach Laub V8
Laub V8 ist gestalterisch freigegeben. UEBERGABE.md bündelt den aktuellen Stand der Grafik, Quelldateien, Prüfungen und offenen Punkte. README.md und AGENTS.md verlinken den Einstieg. Spielstände bleiben lokal.

Frischer Import des vorgemerkten Spielordners mit Godot 4.7.2 Compatibility in isoliertem Nutzerverzeichnis ohne gemeldete Importfehler. Testwelt über Menü gestartet, 95 Blattgruppen und Fällroutine geprüft. Alle Links in UEBERGABE.md mit Git-Dateiliste abgeglichen. Kein vollständiger Durchspieltest.
