# Die Quellinsel · Plan für den begehbaren Grafikprototyp

**Status – Erste M1-Fassung umgesetzt und lokal getestet.** Vier Referenzbilder ausgewertet. Die Quellinsel ist das gestalterische Ziel für Sonnenriff. [M1 der Roadmap](ROADMAP.md) zieht einen ersten sichtbaren Abschnitt vor die umfangreiche Technikprobe. Der folgende Gesamtplan beschreibt den weiteren Ausbau. Kurzmessung in PROJEKT.md. Kein Enginewechsel.

## Bildregie anhand der vier Nutzerreferenzen

Nummerierung nach Upload-Reihenfolge. Die Beschreibungen dokumentieren die Beobachtungen unabhängig von den externen Bilddateien.

| Bild | Beobachtung | Übertragung und Prüfansicht |
|---|---|---|
| 1 · Figuren auf dem Platz | Große Köpfe, kompakte Gliedmaßen, deutlich getrennte Haar- und Rüstungsformen. Goldene Beschläge heben sich von kühlen Gebäudeschatten ab. | Für M4 eine eigene Figur mit markanter Frisur und klaren Ausrüstungsteilen entwerfen. Vor der Werft müssen Werkzeug und Schulterform auch als kleine Silhouette erkennbar bleiben. |
| 2 · Blaue Schwebewelt | Dunkle Seiten rahmen einen hellen Luftraum. Eine lange, nach unten verjüngte Ruine schwebt zwischen gestaffelten Felswänden. Wenige orange Lichtquellen bündeln den Blick. | Beim Blick vom Bogen Luft unter der Insel lassen. Nahe Kanten dunkel, Ferne zunehmend cyan und kontrastarm. Den starken Blau-Orange-Kontrast für eine spätere Abenteuerwelt reservieren. Das Bild ist ein Stimmungsziel, kein Nachweis für Echtzeitleistung. |
| 3 · Tageslicht mit HUD | Die wichtigste Landschaftsreferenz zeigt große gelbgrüne Wiesenflächen, einen breiten rotbraunen Erdbereich, kurze kantige Grasbüschel, klare Stufen und eine blassblaue Fernsilhouette. | In M1 den Weg über Farbflächen führen. Den bisherigen Ockerton Richtung gebrannter Erde verschieben. Auf gleicher Höhe sollen mehrere Zellen zusammenhängend wirken. Stufen behalten eine deutliche Silhouette. Aus der vorhandenen Ego-Perspektive zusätzlich mit HUD beurteilen. |
| 4 · Portalhalle | Ungleich lange Graszipfel greifen über die Erdseiten. Blätter stehen in flachen kantigen Gruppen ab. Schmale Lichtkanten betonen gefaste Steine. Das leuchtende Portal rahmt eine andere Landschaft. | M1 übernimmt Grasränder und Blattgruppen. In M5 einen eigenständigen Portalrahmen mit heller Kontur und lesbarem Zielmotiv prüfen. Eine vorbereitete Zielansicht genügt für den ersten Test. Die Helligkeit darf benachbarte Steindetails nicht auslöschen. |

**Priorität für den ersten Vergleich** – Bild 3 bestimmt Flächen und Lesbarkeit, Bild 4 die Nahdetails. Bild 2 liefert die Tiefenstaffelung. Bild 1 bleibt für die Figurenentwicklung erhalten. Der erste Vergleich zeigt dieselbe Spielkamera vor und nach der Änderung. Keine Außenkamera oder neue Lichttechnik als Voraussetzung für M1.

## Ein Weg durch die Insel

Vom hellen Wiesenrücken sieht man zwischen zwei gebogenen Baumstämmen die türkisfarbene Lagune. Hinter ihr ragt ein heller, gebrochener Felsbogen auf. Ein ockerfarbener Pfad führt durch kühlen Waldschatten zum flachen Ufer. Über eine bewachsene Felstreppe erreicht man den Bogen. Erst hier öffnet sich der Blick unter die Wolkendecke auf die hängenden Wurzeln und gestuften Unterseiten zweier Nachbarinseln. Ein zweiter Weg führt am Klippenrand zurück. Eine spielbare Insel, zwei räumliche Fernmodelle, ein fester später Vormittag. Keine Reise zwischen Inseln im ersten Durchlauf.

Die Voxel geben Maßstab und Rhythmus vor. Im Fernbild dominieren große asymmetrische Formen, in mittlerer Entfernung zusammenhängende Graspolster, Felsbänder und Baumkronen. Erst aus der Nähe erscheinen Pinselspuren, Blattadern und feine Steinbrüche. Gras greift unterschiedlich weit über Erdkanten. Felsbänder durchlaufen mehrere Zellen. Freie Wiesenstücke zwischen dichten Pflanzengruppen halten den Weg sichtbar. Gleichmäßige Fugen, schwarze Konturen, allseitig identische Würfel und flächiges Pixelrauschen vermeiden.

**Erste Farbstudie** – sonnenwarmes Gras #A6C958, Wald #347969, Kalkstein #E6C99A, Schatten #6977A1, Lagune #39BEBB, Himmel #79B9EA, kleine Blütenakzente #F47F68. Als Bildfarben unter Ziellicht prüfen. Keine pauschale Übernahme als Materialwerte.

Bei der Abnahme je Gegenansicht die gewünschte Wirkung und bewusste Abweichungen festhalten. Palette und Formen vor Serienproduktion gemeinsam bewerten.

## Technische Entscheidung

- **Bestand.** project.godot nennt 4.3 und GL Compatibility bei 1152 × 720. Die lokale Godot.app meldet 4.7.2. Das Projektmerkmal belegt keine tatsächlich eingesetzte Editorversion. Erst auf einer Arbeitskopie die ausführbare Version und den aktiven Grafiktreiber protokollieren. Änderungen am Hauptprojekt getrennt entscheiden.
- **Licht.** Dieselbe Szene mit identischer Kamera, Sonne, Belichtung und Auflösung in Compatibility und Forward+ vergleichen. Für den hochwertigen Desktop-Modus zuerst Forward+ mit weichen gerichteten Schatten (PCSS), dezentem SSAO und optional lokalem Volumennebel prüfen. In Compatibility gefilterte Schatten, Tiefen-/Höhennebel und im Mesh berechnete Eckabdunklung testen. SSAO ist versionsabhängig. In 4.3 nur Forward+, die aktuelle Tabelle nennt auch Compatibility. AO-Varianten einzeln bewerten, doppelte Abdunklung vermeiden. Dynamisches Sonnenlicht und Himmelsaufhellung erhalten die Veränderbarkeit der Welt. Keine fest eingebrannten Schatten auf abbaubarem Gelände. [Renderervergleich](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) · [Godot 4.3](https://docs.godotengine.org/en/4.3/contributing/development/core_and_modules/internal_rendering_architecture.html)
- **Terrain.** starter_island.gd enthält bereits Lagune und Erhebungen. voxel_mesh.gd rundet exponierte Kanten mit vier Segmenten ab. main.gd speichert Meshes zwischen, erzeugt aber pro Block Physikkörper, Kollision und Darstellung. Der Abbau liest cell und kind am getroffenen Körper. Vor einem Austausch eine gemeinsame Abfrage für Zielzelle, Nachbarzelle, Form und Material definieren. Bestehende IDs erhalten. Bei Schrägen Platzierung über explizite Anschlussseiten testen.
- **Vergleich auf demselben 16 × 16-Ausschnitt plus Nachbarrand.** A ist der Bestand mit reduzierter Kantensegmentzahl als Variante. B ist Godot Voxel Tools mit VoxelTerrain, VoxelMesherBlocky und eigener Formenbibliothek. Prüfen, ob passende macOS-arm64-Binaries und Exportvorlagen verfügbar sind. Die GDExtension 1.7 richtet sich an Godot 4.5+. Verdeckte Flächen und Kanten-AO sind bereits vorgesehen. Besonders kritisch sind nahtlose Rundungen bei wechselnden Nachbarn, UVs, Kollision und Änderungen an Abschnittsgrenzen. Keine automatische optische Gleichwertigkeit annehmen. [Releases](https://github.com/Zylann/godot_voxel/releases) · [Mesher](https://voxel-tools.readthedocs.io/en/latest/api/VoxelMesherBlocky/)
- **Entscheidungsregel.** A behalten, wenn Bild, Interaktion und Zeitbudget auf der ganzen Insel stimmen. B bevorzugen, wenn A an Terrainlast scheitert und B alle Tests einschließlich Export besteht. Nur wenn beide scheitern, einen begrenzten eigenen Ansatz kalkulieren, der vorhandene sichtbare Flächen abschnittsweise bündelt. Vorher Profil prüfen, denn bei teuren Schatten oder Vegetation bringt ein Mesherwechsel wenig. Glatte SDF-Landschaften passen schlecht zu einzeln adressierbaren Bauformen.
- **Shader.** blocks.gdshader nutzt bereits einen gepolsterten Pigmentatlas. Weltweite Farbvariation mit lokalen gemalten Flächen kombinieren. Bei gebündelten Meshes lokale Blockkoordinaten explizit erhalten. art/reef/sky.gdshader besitzt bereits Wolken und Lichthof. Sonnenrichtung abgleichen, Wolkenschichten langsam gegeneinander verschieben und bei Bedarf in halber Auflösung berechnen. art/reef/water.gdshader für Wellen und fallendes Wasser weiterverwenden. Ufermaske aus Geländehöhen, helle Schaumkante und zwei Tiefenfarben testen. Nach Abbau lokal aktualisieren. Bildschirmreflexionen erst bei sichtbarem Mehrwert prüfen. [Godot Sky Shader](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/sky_shader.html)
- **Pflanzen.** forest.gd, cedar_surface und grass_blades weiterverwenden. Gras und Blumen räumlich gruppiert per MultiMesh zeichnen, da Sichtbarkeit für die gesamte Gruppe gilt. Abbaubare Stämme individuell adressierbar halten. Wind an Wurzeln auf null setzen. Streuung aus Zellposition und Insel-Seed ableiten. [MultiMesh](https://docs.godotengine.org/en/stable/classes/class_multimesh.html)

## Arbeitspakete nach Zustimmung

| Paket | Voraussetzung | Ergebnis und Entscheidung | Personentage |
|---|---|---|---:|
| 0 · Ausgangslage | Freigabe | Arbeitskopie, Referenzgerät, Export, fünf feste Kameras, Messroute und Ausgangsbilder | 1–2 |
| 1 · Bildziel | 0 | Farb- und Formstudie, Weg und Ferninseln als grobe Volumen, Vergleich mit Bildern 3 und 4 | 2–3 |
| 2 · Technikprobe | 1 | Musterfläche mit Hang, Baum, Ufer und editierbarer Grenze. Renderer und Mesher getrennt vergleichen. Auswahl protokollieren | 3–5 |
| 3 · Gelände und Materialien | 2, Stilfreigabe | Rundweg, Klippenunterseite, Formenkatalog, Kollisionen und Übergänge. Abbau und Platzierung prüfen | 4–7 |
| 4 · Pflanzen und Felsen | 2, finale Verteilung nach 3 | Variantenbibliothek, Wind, Verteilungsregeln und vereinfachte Fernstufen | 3–5 |
| 5 · Licht und Wasser | 2, Ufer und Schatten nach 3–4 | Himmel, Wolkenmeer, Dunst, Wasser, Schatten und AO in zwei Qualitätsstufen | 3–5 |
| 6 · Abnahme | 3–5 | Export, Vergleichsbilder, Video, Messprotokoll, Regressionstests und dokumentierte Assetquellen | 2–4 |

Grobe Schätzung von 18–31 Personentagen für eine mit Godot und stilisierter 3D-Grafik vertraute Person. Nach Paket 2 neu schätzen. Größere Engine-Migration, eigener Mesher und vollständiges Streaming sind nicht eingerechnet. Erste Entscheidung nach 6–10 Personentagen anhand eines spielbaren Ausschnitts.

## Assetliste und Herstellung

| Bereich | Zielbestand einschließlich überarbeiteter vorhandener Assets |
|---|---|
| Gelände | Vollblock, Halbblock, Keil, Innen- und Außenecke mit passenden Kollisionsformen. Gras, Erde, Pfad, Kalkstein, dunkler Fels, Sand mit je zwei Varianten und drei Übergangsmasken |
| Vegetation | Zwei Baumarten mit je drei Silhouetten, zwei Büsche, drei Grasbüschel, vier Blumen, zwei Farne, zwei Wurzelformen |
| Fels und Ferne | Fünf Felsgruppen, ein modularer Bogen, zwei Ferninseln mit eigener Unterseite, vereinfachte Baumkronen |
| Atmosphäre | Zwei Wolkenmuster, eine Wasser-Normalmap oder prozedurale Wellen, Schaum- und Ufermaske, zwei Umgebungsprofile |

[Blender → GLB → Godot](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html) für organische Sonderformen. Einheitlicher Maßstab von einer Godot-Einheit pro Zelle, Pivot am Aufstandspunkt, geprüfte Normalen und getrennte einfache Kollisionen. [Material Maker](https://materialmaker.org/) für wiederholbare Grundmuster und Masken, manuelle Übermalung in Krita. Erst zwei benachbarte Materialfamilien über mehrere Mip-Stufen prüfen. Atlasbelegung bestehender Spielmaterialien sichern.

[ChatGPT Images](https://help.openai.com/en/articles/11084440-images-in-chatgpt) für Farbvarianten derselben eigenen Skizze und Studien zu Baumformen erproben. Drei Entwürfe nach Silhouette, Konsistenz und Nachbearbeitungszeit bewerten. Für verbindliche Geometrie bleiben kontrollierte Formen und UVs entscheidend. Keine automatische Übernahme generierter Inhalte. Quellmodell, Materialgraph, Textur, Lizenz, Herkunft und Exportparameter pro Asset erfassen.

## Abnahme im laufenden Spiel

Fünf unretuschierte Bilder aus Spielerhöhe ohne HUD sowie dieselbe Strecke mit HUD aufnehmen. Kamera, Sichtfeld, Tageslicht und Seed fixieren. Zusätzlich langsame Schwenks und einen Gang in beide Richtungen prüfen.

| Ansicht | Bestanden, wenn … |
|---|---|
| 1 · Startwiese | Lagune und Bogen gleichzeitig erkennbar sind und mindestens zwei von drei Testpersonen ohne Wegmarker den Pfad zum Ufer finden. |
| 2 · Waldsaum | Beide Baumarten im Gegenlicht an der Silhouette unterscheidbar sind. Gras, Blüten und Felsen bilden Gruppen mit offenen Zwischenräumen. Beim Schwenk schweben keine Pflanzen und keine Baumkrone verschwindet abrupt. |
| 3 · Hang aus 1–3 Zellen Abstand | Alle fünf Formen auf der Teststrecke vorkommen. An Gras–Erde, Pfad–Gras und Fels–Sand sind keine offenen Nähte, Atlasränder oder durchgehenden quadratischen Raster sichtbar. Auf einer Fläche von 4 × 4 Zellen wiederholt sich kein auffälliges Motiv in einer geraden Reihe über vier Zellen. |
| 4 · Ufer | Flachwasser und tiefe Mitte klar unterscheidbar bleiben. Schaum sitzt am Kontakt zum Land. Bei 30 Sekunden Bewegung gibt es keine flackernden Überlagerungen oder sichtbaren Lücken zum Ufer. |
| 5 · Aussichtsbogen | Zwei getrennte Inselkonturen mit sichtbarer Unterseite über den Wolken stehen. Vordergrund, mittlere Insel und Ferne verlieren stufenweise Kontrast. Der Weg bleibt frei von dichtem Nebel. |

**Licht und Stil** – Vergleich mit und ohne AO an Stammansatz, Felskontakt und Innenecke muss lokale Vertiefung zeigen. Offene Wiese bleibt hell. Kronenschatten haben weiche Ränder und lesbare Farbabstufungen. Keine wandernden dunklen Säume bei Kameradrehung. Drei Personen bewerten Farbklima, Formen, Materialwirkung, Licht und räumliche Tiefe anhand der freigegebenen Bildziele von 1 bis 5. Ziel je Kategorie mindestens 4 im Median. Die Bewertung der tatsächlichen Spielbilder steht noch aus.

**Spielbarkeit** – Rundweg ohne Hilfsflug oder erzwungenes Springen. Je 20 Abbau- und Platzierungsvorgänge, darunter Abschnittsgrenzen, Hang und Ufer. Keine falsche Zielzelle, unsichtbare Kollision, schwebende Dekoration oder verlorene Ressource. Bestehende Interaktionen mit Baum, Erz und Werkbank erneut prüfen.

**Vorgeschlagenes Leistungsziel** – Lokaler Apple-Silicon-Mac als erstes Testgerät. Chip, RAM, Treiber und tatsächliche Renderauflösung dokumentieren. Release-Export bei 1920 × 1080, nach 30 Sekunden Aufwärmen dreimal dieselbe 90-Sekunden-Route mit Fernblick, Wald, Wasser und Blockänderungen. Pro Lauf mindestens 60 FPS im Mittel, 95. Perzentil der Framezeit höchstens 18 ms, 99. Perzentil höchstens 25 ms, kein durch Blockänderung ausgelöster Frame über 50 ms. CPU-/GPU-Zeiten soweit verfügbar, Draw Calls, Dreiecke, Speicher und Startzeit vergleichen. Bei Überschreitung zuerst teuersten Anteil isolieren, dann Schattenreichweite, Wolkenauflösung oder Grasdichte einzeln variieren. Nach jeder Änderung Bildabnahme wiederholen.

**Übergabe an die Spielentwicklung** – Gelände- und Formdaten, Darstellung, Kollision sowie rein dekorative Instanzen getrennt halten. Stabile IDs und reproduzierbare Platzierung über Neustarts testen. Kameras, Messroute und Musterfläche als Regressionstest behalten. Weitere Biome, Wetter, dynamischer Tageslauf und Inselreisen folgen erst nach bestandener Abnahme.
