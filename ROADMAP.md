# Sky Adventure · Entwicklungsroadmap

[Projektstand und Protokoll](PROJEKT.md) · [Visuelle Abnahme](INSELPLAN.md) · [Arbeitsregeln](AGENTS.md)

Die Reihenfolge beschreibt spielbare Ergebnisse. Vorhandene Funktionen werden zuerst überprüft und dann erweitert. Die Nummern sind Meilensteine ohne feste Termine.

## M1 · Sonnenriff auf den ersten Blick verbessern — erste spielbare Fassung getestet, Bildabnahme offen

**Erster Lieferumfang.** Ein kurzer begehbarer Abschnitt vom Start bei (0, 2, 10) in Richtung Lagune bei (−6, 1) in der XZ-Ebene. Der tatsächliche Start kann durch die Respawn-Logik abweichen.

1. Isolierte Testumgebung und Ausgangsbilder mit aktuellem Renderer anlegen. Einen neuen Testslot und eine Kopie eines Teststands vergleichen. Startblick, seitliche Graskante und Blick über das Wasser festhalten.
2. Zuerst die großen Flächen bearbeiten. Gelbgrüne Lichtflächen, wärmere Erde, ungleichmäßige Grasüberhänge und kühle Schatten. Den Weg mit zwei verschieden hohen Pflanzengruppen rahmen. Werkbank, Sammelsteine und Ufer zugänglich halten.
3. Eine entfernte schwebende Felsform mit heller Dunstkante als Blickziel setzen. Den Effekt aus dem Laufen prüfen. Keine Änderung an Block-IDs, Speicherformat oder Kollision. Falls globale Shader geändert werden, auch Werft und Höhle vergleichen.
4. Vorher/Nachher, kurze Laufsequenz, gemessene Framezeiten und Ergebnis des Abbau-, Bau- und Ladetests vorlegen. Fehlende Messmöglichkeiten offen ausweisen.

**Abnahme.** In allen drei Ansichten bleibt der Weg lesbar. Gras und Erde gehen an mindestens drei benachbarten Kanten unterschiedlich ineinander über. Keine durchgehenden Fugen auf der Wiese. Die Ferninsel hebt sich vom Himmel ab. Nach Abbau und erneutem Platzieren stimmen sichtbare Fläche, Treffer und gespeicherte Zelle überein. Danach gemeinsam die Bildrichtung beurteilen.

## Weitere Meilensteine

| Etappe | Voraussetzung | Spielbares Ergebnis und Abnahme |
|---|---|---|
| M2 · Insel und Technik | M1 mit akzeptierter Bildrichtung | Rundweg, Felsbogen, Wald, Wasser und zwei Ferninseln gemäß Inselplan. Renderer und Voxel-Verfahren separat messen. Bestehenden Spielstand sicher laden oder mit verständlicher Meldung unverändert lassen. |
| M3 · Bauen und Handwerk | M2, geprüfte Zell- und Speicherdaten | Holz und Erz gewinnen, Werkzeug herstellen, mehrere Blockformen verbauen, Bauwerk nach Neustart weiterbearbeiten. Ressourcenbilanz und Kollision an Kanten prüfen. |
| M4 · Charakter und Ausrüstung | M3, stabile Gegenstandskennungen | Eigene Figur mit wiedererkennbarer Silhouette, Bewegung und sichtbaren Ausrüstungswechseln. Handmodell, Vorschau und Werte stimmen überein. Außenkamera zunächst separat erproben. |
| M5 · Reise und Kampf | M3–M4 | Schlüsselstein herstellen, Portal betreten, Gegner mit erkennbaren Angriffen bekämpfen, Wächter besiegen und Beute heimbringen. Tod, Rückruf und Laden während der Reise testen. |
| M6 · Fortschritt und Welten | M5 | Luftschiff, Werft, Gilden und weitere Abenteuerinsel verbinden. Eine Belohnung ermöglicht eine neue Bau- oder Reiseoption. Keine doppelten Belohnungen nach Laden. |
| M7 · Gemeinsames Spiel | Freigegebenes Netzwerkmodell und stabile Kernaktionen | Zwei Instanzen erkunden dieselbe Insel. Gleichzeitiger Abbau vergibt Beute einmal. Bauwerk, Kampfzustand und Inventar bleiben nach Wiederverbindung konsistent. |
| M8 · Veröffentlichung vorbereiten | Kernschleife und gewählter Mehrspielerumfang abgenommen | Neue Spieler schaffen die erste Reise ohne Entwicklerhilfe. Export, Lizenzliste, Eingabe, Grafikprofile, Speicherstandmigration und längere Spielsitzungen auf definierten Zielgeräten prüfen. |

**Multiplayer früh berücksichtigen.** Schon bei M2 dokumentieren, wie Welt, Zelle, Spieler und Gegenstand identifiziert werden und wer Änderungen auslöst. Bei M3 einen kleinen Zwei-Instanzen-Test für konkurrierenden Abbau als separate Architekturentscheidung vorlegen. Erst danach über Host, dedizierten Server und dauerhafte Weltspeicherung entscheiden. M7 umfasst die Integration ins gesamte Spiel.

Bei einem reproduzierten Datenverlust oder Startfehler hat dessen Behebung Vorrang vor dem nächsten Ausbau.

### Konkretisierung nach M1

Für M2 zuerst die Lagunenruine als zusammenhängenden Vergleich von Material, Orientierung und Interaktion prüfen. [Gestaltungsleitfaden mit Bildatlas und Abnahmepunkten](GESTALTUNG.md) auch für M3–M7 heranziehen. Die dort skizzierten neuen Mechaniken sind Vorschläge.

**M2.1 umgesetzt** – Lagunenruine, Uferstufe, Wasserlinie und Schutz vor fehlerhaften Grunddaten. [Testbilder und Grenzen](PROJEKT.md). Für M2.2 Kontaktabdunklung, Schatten und farbiges Umgebungslicht an derselben Ruine vergleichen. Die vollständige Inselabnahme bleibt offen.

**M2.2 umgesetzt** – [Lichtvergleich](Verlauf/M2.2/Vergleich.html), Kontaktabdunklung und Portalzustände geprüft. Compatibility bleibt Standard. Nächster Abschnitt ist der Waldsaum mit zwei Baumsilhouetten. Offene Abnahme für Performance in Full HD und die komplette Insel bleibt bestehen.

**M2.3 umgesetzt** – [Waldsaum](Verlauf/M2.3/Vergleich.html) mit zwei Kronenformen, Wind und Farnen. Nächster Schritt ist die Messung von Zeichenaufrufen, Schatten und sichtbaren Flächen während des Waldschwenks, um die langsamen Frames gezielt zu reduzieren.

**M2.4 umgesetzt** – [Lichtere Kronen](Verlauf/M2.4/Vergleich.html) und Schattenmessung. Als Nächstes die Zeichenaufrufe im Schattenpass nach Objektgruppen aufschlüsseln und für die teuerste Gruppe eine vereinfachte Schattengeometrie testen.

**M2.5 umgesetzt** – [Geländeschatten](Verlauf/M2.5/Vergleich.html) gebündelt. Als Nächstes wiederkehrende sichtbare Geländeflächen mit Godot MultiMesh in einer Kopie testen, einschliesslich Trefferanimation und Abbau. Ziel bleibt eine gleichmässige Bildzeit unter 16,67 ms.

**M2.6 Gestaltungstest** – [Spielleiste](Verlauf/M2.6/Neu0.png). MultiMesh zurückgestellt. Als Nächstes die Werkbank als Muster für Modell, Material und Icon nach GESTALTUNG.md ausarbeiten.

**M2.7 vorbereitet** – [Werkbank](ASSET_WORKFLOW.md). Nach Blender-Einrichtung zuerst GLB-Export und Import in Testkopie prüfen.

**M2.7 Formstudien getestet** – Windwerft als Favorit zur Auswahl. Danach Materialausarbeitung und Passform im Spiel.

**M2.8 umgesetzt** – Windwerft mit Laterne und Werkzeugwand. Nächster Schritt ist die Materialgestaltung von Holz und Messing direkt am Startplatz.

**M2.9 umgesetzt** – [Materialien der Windwerft](Verlauf/M2.9/Werft0.png). Als Nächstes das Werkbanksymbol aus Modell 03 für Inventar und Rezept gestalten und in kleinen Grössen prüfen.

## Arbeitsbereiche ab M3.1

[Inventar und Herstellung](Verlauf/M3.1/Inventar.png) sind als erstes Teilpaket umgesetzt. Die übrigen Abnahmen der Meilensteine bleiben offen.

1. Gegenstände und Kernmechaniken. Als Nächstes eine zusammenhängende Werkzeugserie aus Axt, Spitzhacke und Schwert für Hand, Beute, Gurt und Rezept. Abnahme über Fällen, Erzabbau und Trefferfeedback.
2. Charakter und Ausrüstung. Griffpunkte und Animationen der Werkzeugserie an der eigenen Figur prüfen.
3. Weltgestaltung und Generierung. Inselkonturen, Biome und Ressourcen vor Gebäudeplatzierung und sicheren Zugängen prüfen. Gleicher Startwert soll dieselbe begehbare Insel liefern.
4. PvE und Fortschritt. Gegnerverhalten, Gefahren, Belohnungen und Rückkehr mit nutzbarer Beute verbinden.
5. Multiplayer und PvP. Nach Freigabe des Netzwerkmodells zuerst gemeinsames Bauen und Besitz prüfen. Danach getrennte Arena mit fairer Ausrüstung und reproduzierbaren Treffern erproben.

Performance, Speicherstände, visuelle Lesbarkeit und Bedienbarkeit in jedem Paket mitprüfen.

**M3.2 Prioritätsänderung** – Vor der Werkzeugserie zuerst echte Zweihandbedienung und Gurt gemeinsam erproben. Zwei separat zuweisbare Plätze, unabhängige Aktionen und sichtbare Auswahl. Mit Fackel und Spitzhacke, Schwert und Block sowie leerer Hand testen. Bestand, Platzieren, Essen, Wechsel, Speichern und alte Spielstände absichern. Erst dann Griffpunkte und endgültige Werkzeuge festlegen.

**M3.2 umgesetzt** – [Beide Hände](Verlauf/M3.2/Spiel/Paar.png) mit Gurt und gemeinsamer Inventarlogik. Als Nächstes M3.3 mit einer einheitlichen Werkzeugserie für Axt, Spitzhacke und Schwert. Zuerst Schneiden und Griffe in beiden Händen im Sonnenlicht und an der Höhlenwand prüfen, dann dieselben Modelle für Beute und Inventarsymbole verwenden.

**M3.3 umgesetzt** – [Werkzeugserie und Sturmstahl](Verlauf/M3.3/Sturm.png), [Rezeptvorschau](Verlauf/M3.3/Vorschau.png), Aufwertungen und herstellbarer Harnisch. Die drei Materialstufen bilden die Grundlage für weitere Ausrüstung.

**M3.4 als Nächstes** – Rüstung am Reisenden. Harnisch sichtbar anlegen, wechseln und ablegen, Schutz nur für getragene Stücke berechnen und beim Laden alter Spielstände den bisherigen Schutz erhalten. Erstes zusätzliches Teil für den Kopf mit eigenem Rezept. Vorschau, Treffer und erneutes Laden gemeinsam testen.

**Weitere Arsenalziele** – Schilde für die zweite Hand, Bögen mit Munition und spezialisierte Werkzeuge. Jede Familie erhält eine eigene Funktion, auffindbare Rohstoffe, Station, erkennbare Form und einen messbaren Vorteil. Beute aus Expeditionen und regionale Materialien einbeziehen. PvP-Werte getrennt beurteilen.

**M3.4 umgesetzt** – [Vier sichtbare Rüstungsteile](Verlauf/M3.4/Gear.png), [Zweihandhammer](Verlauf/M3.4/Heavy.png) und [aktiver Schild](Verlauf/M3.4/Shield.png) samt Rezepten und Speicherung. Sturmstahl aus der vorherigen Stufe wird für Manschetten und Hammer genutzt.

**M3.5 als Nächstes** – Bogen und Pfeile. [Emma Smiths Portfolio](https://ladyknowles.artstation.com/projects/GXrr3) belegt einen Bogen als historische Referenz. Eigenes Modell mit gespannter Sehne, Zweihandbelegung, Werkbankrezept, zwei herstellbaren Pfeilarten und sichtbarem Verbrauch. Flugbahn und Kollision an Mauern, bewegten Zielen und auf Inselkanten prüfen. Erst danach weitere Spezialwerkzeuge und regionale Ausrüstung ausbauen.

**M3.5 umgesetzt** – [Windbogen](Verlauf/M3.5/Storm.png) mit zwei Munitionstypen, Flugbahn, Zweihandsteuerung, Zielring, Trefferprüfung und Federhandel. [Details und Tests](PROJEKT.md).

**M3.6 als Nächstes** – Einen Ruinenschützen mit eigenem einfachem Bogen in der Portalexpedition erproben. Schuss deutlich ankündigen, Sichtlinie und Deckung prüfen, Schildblock und Ausweichen ermöglichen. Einen Begegnungsbereich mit alternativen Wegen ausstatten. Treffer hinter Mauern ausschliessen, Belohnung und Heimkehr testen. Vorbild für die Rollenverteilung ist der [Gegnerbogen von Emma Smith](https://ladyknowles.artstation.com/projects/GXrr3).

## M4 · Vier Schlüsselwelten

[Umgesetzt und getestet](PROJEKT.md#m4--reisende-und-vier-schlüsselwelten) wurden Figur und Weltplätze, erweitertes Sonnenriff für neue Welten, Handpaare, Doppelhieb und die vier regionalen Reisen mit Klinge und Brustpanzer. Der geplante Ruinenschütze aus M3.6 ist zurückgestellt.

**M4.1 als Nächstes** – Den Lichtwald als erste vollständige Abenteuerroute ausarbeiten. Vom Start ohne Testmaterial bis zur Rückkehr mit Hainstahl spielen. Einen Seitenpfad zu einem Erzstollen, eine lesbare Wolfsroute und eine eigene Dornfang-Arena mit Deckung bauen. Bei mindestens drei Startwerten müssen beide Pfade begehbar sein, Warnung und Ausweichen funktionieren und die Truhe nach dem Laden erreichbar bleiben. Danach über weitere regionale Werkzeuge, Rüstungen und differenzierte Bossbewegungen entscheiden.

**M4.1a umgesetzt** – Ruinenschütze aus M3.6 mit Deckung und seitlichen Wegen im Lichtwald. Weiter mit dem Erzstollen als alternativer Route zur Wachtburg und einem Durchlauf ohne Testvorräte.

**M4.1 umgesetzt** – [Lichtwald](Verlauf/Lichtwald/Landing.png) mit Hainstollen, Wachtburg, Patrouillen und Wurzelangriff. Nächster Schritt ist ein freier Kampfdurchlauf mit gleichzeitig aktiven Wölfen, Schütze und Dornfang. Anhand der Resultate Verfolgung um Säulen, Angriffspausen und Startausrüstung abstimmen.

**M4.2 umgesetzt** – [Lichtwaldkampf](Verlauf/Lichtkampf/Pack.png) mit Wolfssprüngen, Wegfindung, Schildkonter, versetzten Angriffen und Dornfangs zweiter Kampfphase. Als Nächstes den Erstbesuch mit Steinschwert und ohne Regionalmetall über beide Zugänge ausbalancieren, einschliesslich der beiden Hofwölfe und der Rückkehr zur Truhe.

**M4.3 umgesetzt** – [Erste Lichtwaldreise](Verlauf/Erstreise/Ready.png) über Tor und Stollen mit selbst hergestelltem Steinschwert geprüft. Als Nächstes die Rückkehr mit Hainstahl zur ersten Sonnenwüstenreise ausbauen, mit einer verständlichen Wahl zwischen Ausrüstung und Schlüssel sowie einem eigenen Einstieg ins Sonnengrab.

## Nach dem ersten Lichtwald-Besuch
- Erster Durchgang für Trefferbewegung, Wolfsmodelle, Charaktervorschau, Blockschaden, automatische Blockbeute und vier regionale Baustoffe umgesetzt. Siehe PROJEKT.md.
- Als Nächstes isolierter Godot-Test für eine 1000 × 1000 grosse Insel mit abschnittsweisem Laden. Sichtweite, Framezeiten, Speicher, Kollisionsaufbau und Erhalt von Änderungen nach Rückkehr messen. Vor Umbau der Weltarchitektur Freigabe einholen.
- Danach Lichtwald mit detaillierter Holz-Stein-Burg, weiterer Figurenbewegung und Gegnerreaktionen vertiefen. Wüstenmumien als gestalterischen Massstab erhalten. Weitere regionale Architektur erst nach dem Grössentest.

## Chunklabor
Erster Höhenfeldvergleich abgeschlossen. Nächster Test isoliert mit 16 × 16 Abschnitten im Lichtwald, echten Materialien, Höhle und Abbau an einer Abschnittsgrenze. Vor einem Backendwechsel Freigabe einholen. Erzgestaltung anhand kommender Nahaufnahmen separat beurteilen.

## Fundstellen und Minengang
Eisen und Fragmentlager im Hauptspiel überarbeitet. Zwei 16er Gruppen in Lichtwald-Testkopie geprüft. Als Nächstes Abschnittsdaten lokal indizieren und Grenzänderungen ohne kompletten Doppelaufbau testen. Keine Migration freigegeben. Gestaltung offen für Handmodelle, Symbole und Abbauziel.

## Lokale Chunk-Aktualisierung
16er Grafikgruppen mit 4er Kollisionsbereichen im Test bevorzugt. Als nächstes einen beweglichen Ladebereich im isolierten Lichtwald mit echten Entladevorgängen und Wiederherstellung der Änderungen nach Neustart prüfen. Produktiver Backendwechsel weiter freigabepflichtig.

## Wanderndes Ladefenster
Isolierter Lichtwald und synthetische Langstrecke mit tatsächlicher Freigabe geprüft. Nächster Test im isolierten Fenster mit regulärer Spielersteuerung und Werkzeugen beim Überqueren der Ladegrenze, inklusive gemeinsamem Speichern von Inventar und Gelände. Hauptspiel unverändert.

## Spielbare Lichtwald-Kopie
Reguläre Steuerung, Treffer, Inventar und Rückweg im getrennten Projekt Verlauf/Live/Spiel verbunden. Als nächstes den vollständigen Anfangsaufbau durch abschnittsweises Erzeugen beim Betreten und Laden ersetzen. Startzeit, Spitzenbedarf und Wiederherstellung gegen den aktuellen Stand testen. Keine Migration des Hauptspiels ohne Freigabe.

## Lichtwald Ost
Prozedurale 16er-Abschnitte, Baumüberlappung, Oststrecke und Wiederherstellung aus Änderungen im separaten Projekt Verlauf/Generation getestet. Nächster Schritt ist ein spielbarer Sonnenhof mit eigener Begegnung, Belohnung und über Entladen und Neustart erhaltenem Fortschritt. Hauptprojekt und alte Slots bleiben separat.

## Sonnenhof spielbar
Zwei Sonnensiegel, optionale gleichzeitige Wächter, Schatz und Geheimnis in Lichtwald Ost umgesetzt. Nächster Schritt ist ein durchgehender Balance-Test vom Landeplatz über den Ostweg bis zur Herstellung der Hainstahlklinge auf Sonnenriff mit regulärer Startausrüstung.

## Lichtwald Ost · Rundreise geprüft
Vom Waldschlüssel bis zur gespeicherten Klinge bestanden. Nächster Schritt ist der Verlust- und Wiederaufnahmefall im Lichtwald. Tod auf dem Ostweg und im Burghof, Rückholung des Rucksacks nach Chunk-Wechsel und Neustart sowie einmalige Belohnungen prüfen.

## Sonnenhain · Grafik zuerst
Begehbare Baumstudie mit Blender-Modulen und identischem Vorher-Nachher-Standort vorhanden. Nächster Schritt ist der Übergang vom Stamm zum Boden mit modellierten Wurzelansätzen, Graskanten, Kontaktschatten und einer Prüfung der Kollisionen auf dem Weg zur Werkbank. Der Verlustfall im Lichtwald bleibt zurückgestellt.

## Sonnenhain · Holzschlag spielbar
Schnittstufen, Späne, Werkzeugwechsel, niedrigere Wurzeln mit Gras und begehbare Flanken umgesetzt. Als Nächstes die Graskanten und Kontaktschatten zwischen Boden und Wurzeln beim Graben und Wiederaufbauen prüfen und gestalten.

## Sonnenhain · Wiesenränder umgesetzt
3D-Graskanten, Erdstruktur, lokale Kontaktschatten und Bearbeitungsprobe abgeschlossen. Als Nächstes die Pflanzen am Waldboden als zusammengehörige Gruppe aus Farnen, Pilzen und Gräsern ausarbeiten und an derselben Terrasse prüfen.

## Referenzprüfung vor weiterer Gestaltung
Nach Bereitstellung der Folge den Einstieg und die Bewegung mit Zeitangaben untersuchen. Wurzelform vor weiterer Bepflanzung bei vergleichbarer Kameradistanz prüfen.

## Videovergleich abgeschlossen · Sonnenhain

[Analyse und Abnahme](Verlauf/Sonnenhain/VIDEOANALYSE.md) · [72 lokale Szenen](Verlauf/Sonnenhain/Szenen.html). Nächster Schritt ist eine spielbare Holzernte am Weg zur Werkbank. Referenz 16:14–16:21 für Treffer und Beute, 16:34–16:45 für Wurzeln und Krone. Gleiche Kamera, Flanke begehbar, Treffer am Holz, Späne und Ton synchron, eine Gutschrift und korrekter Zustand nach Neuladen. Weitere Bodenpflanzen warten bis zur Prüfung der Stammform.

## Sonnenhain · Holzernte
Stamm, Wurzeln, Treffer und Bruch überarbeitet und im isolierten Menütest geprüft. Als Nächstes die schwebende Krone nach dem letzten tragenden Schnitt auflösen. Fremde Baumteile und Spielerbauten erhalten, Beute und Neuladen ohne Verdopplung prüfen.

## Sonnenhain · Fällschnitt getestet
Krone und Astlaub lösen sich beim Abbau, Wurzeln erst am Stammfuss. Nächster Schritt ist der erste spielbare Weg vom scharfkantigen Stein über den freigegrabenen Aufstieg zum Wrack. Neue Holzmenge in der Startökonomie prüfen.

## Sonnenhain · Bruchlandung spielbar
Neue Welt bis zur ersten Steinspitzhacke geprüft. Nächster Schritt ist der Weg vom Wrack in den verschütteten Burgkeller bis zur ersten Eisenader, mit einer sichtbaren Lichtspur und eindeutiger Aufgabe nach dem Handwerk.

## Sonnenhain · Erstes Kellereisen
Weg bis zum ersten Erz samt Rückweg getestet. Nächster Schritt ist die Verarbeitung der ersten Erzcharge im Keller mit sichtbarem Schmiedevorgang und einem konkreten Reparaturziel für das Luftschiff.

## Sonnenhain · Zwillingsburg
Neue Startinsel und Rundweg durch den Keller umgesetzt. Als Nächstes den Weg vom ersten Fragment über die Schmiede bis zur Portalreise und zurück in die Halle durchspielen und abstimmen.

## Teamstart
Lokale Teamkopie vorbereitet. Nächster Schritt ist die private Veröffentlichung über GitHub Desktop. Danach zweiten Klon einrichten und getrennte Musteraufgaben für Baum und Steinspitzhacke abstimmen. Die Portalrunde bleibt offen.

## Sky-Adventure-33 · Hauptversion

[Spiel/project.godot](Spiel/project.godot) ist der gemeinsame Stand. Der Mac-Starter öffnet ihn ohne verschachtelten Klon. Gras V42, Stamm V17 und Fackel V22 samt Quellen sind integriert. Godot 4.7.2, Apple M3, isoliertes Profil. Menü, neue Insel, 341 Stammsegmente, 24 Feuerphasen, Handfackel, platzierte Fackel und Speichern geprüft. Windows und bestehende Spielstände ungeprüft. [Anleitung und Bild](README.md).

## Performance · Startinsel und Lichtwald

Terrainbündelung und verteilte Verarbeitung der Chunkgrenzen im Spieltest geprüft. Messwerte in PROJEKT.md. Nächster Messpunkt ist der Aufbau der 21533 Blockkörper beim Weltstart.

## Startinsel · Blockkörper

8 092 verdeckte Blockkörper beim Start eingespart. Freilegen und erneutes Laden geprüft. Als Nächstes die Kosten des verbleibenden Weltaufbaus nach Teilschritten messen.

## Laden und Bruchlandung

Mac-Import bei unverändertem Projekt eingespart. Blockgeometrie wiederverwendet und doppeltes Speichern beim Erstellen entfernt. Rindenfarben und Boden unter den Holzstapeln korrigiert. Nächster Messpunkt ist die erste Darstellung der Insel im Compatibility-Renderer.

## Nahansicht

Gras und Erde aus kurzer Distanz überarbeitet und mit der Fernansicht verglichen. Nächste Sichtprüfung an Höhlenwänden.

## Erde V42

Normale Erdblöcke an die Graskante angeglichen. Nächster Abgleich für Hand und Inventar.

- Erde und Gras teilen ein durchgehendes Muster. Bei neuen Grasfarben die Trennung von Grün und Braun in blocks.gdshader erneut an der Testwand prüfen.

- Bei Reliefmustern auch die Lichtkante aus der Nähe prüfen. Einzelne Kreisstempel hinterlassen sichtbare Wellen. Referenz ist Erde-Nahaufnahme.png.

- Stein V5, Erde und Gras mit räumlichen Bruchstufen und Werkzeugfortschritt eingebaut. Nächster Schritt ist der visuelle Abgleich der Erzadern mit dem V5-Bruch beim Abbau.

- Stamm V18 im Spiel geprüft. Als Nächstes Übergang von den Wurzeln zur neuen Rinde prüfen.

- Wald V19 auf der Startinsel getestet. Als Nächstes die Bildrate im dichtesten Teil des Waldes mit V18 vergleichen.

- Wald V20 mit zweiblockigem Fuss, neuen Ästen und Laub im Spiel geprüft. Als Nächstes die Wiederholung der Rindenmotive an benachbarten Bäumen beurteilen.

- Wald V21 mit vier dreistufigen Vorsprüngen geprüft. Nächster Sichttest am Stammfuss aus normaler Spielerhöhe.

- V22 Holzdetails und globale Bildqualität verglichen. Nächster Test ist die Bildruhe bei langsamer Kamerafahrt im Vollbild.

- Visuelle Stilreferenzen in STILREFERENZEN.md hinterlegt. Kamerafahrt im Fenster geprüft. Nächster Schritt ist der Vollbild-Leistungstest im Wald.

### Sonnenhain · V8
- Naturstein, Erde, Gras und Steinbrick mit drei weich gefasten 3D-Bruchstufen im Hauptspiel integriert und lokal getestet. Vor der Übertragung auf Erze die Bruchkanten im normalen Spiellicht abnehmen.

### Sonnenhain · Eisenerz V1
- V8-Bruch, räumliche Metallauflagen und diagonaler Glanz integriert. Abbau und Inventar lokal geprüft. Visuelle Abnahme in der Höhle offen.

### Sonnenhain · Eisenerz V2
- Überlappende Metallstücke, variierende Rundungen und überarbeitete Lichtkanten im Spiel getestet. Gestalterische Abnahme offen.

### Sonnenhain · Eisenerz V3
- Material im Burgkeller mit Handfackel geprüft und Reflexe auf die jeweilige Beleuchtung abgestimmt. Visuelle Abnahme offen.

### Erdreich V2 und helleres Eisen
- Weltübergreifende Texturkoordinaten für Erde und Gras lokal geprüft. Sichtabnahme der neuen Verteilung und der helleren Eisenfarbe offen.

### Schlüsselsteinerz V1
- Im Burgkeller spielbar. Abbau, Rucksack, Schmiederezept und Neuladen geprüft. Sichtabnahme der Leuchtstärke und Formen offen.

### Schlüsselsteinerz V2
- Schichtung, Neigungen und animierte Lichtbahnen im Keller getestet. Visuelle Abnahme offen.

### Schlüsselstein V3
- Modelle und Rucksack aktualisiert. Sichtabnahme der dezenten Schichtung offen.

### Eisenfund V1
- Abbau, beide Hände, Rucksack und Ofen geprüft. Sichtabnahme offen.

### Laub V2
- Lockerere Kronen aus drei Blickwinkeln geprüft. Sichtabnahme im Wald offen.

### Laub V3
- Rundumverteilung im Spiel geprüft, Sichtabnahme offen.

### Laub V4
- Kreisförmige Abschnitte und kürzere Äste getestet. Sichtabnahme offen.

### Laub V5
- Vier gewölbte Schirme mit abgestufter Breite und kleiner Spitze. Sichtabnahme offen.

### Laub V6
- Variation der vier Schirme an drei Standorten geprüft. Sichtabnahme offen.

### Laub V7
- Blätter zwischen Schirmen ergänzt, Sichtabnahme offen.

### Laub V8
- Zwischenräume leicht aufgefüllt, Baumgestaltung abgeschlossen.

### Teamstand nach Laub V8
- Baum freigegeben. Aktueller Einstieg und offene Prüfungen in [UEBERGABE.md](UEBERGABE.md).
