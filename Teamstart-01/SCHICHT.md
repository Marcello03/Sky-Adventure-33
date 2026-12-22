# Übergabe 01 · Marcello an Kollegen

**Basis** team/uebergabe-01 enthält den Spielstand 25a347e und die Übergabedokumentation. Älterer lokal bekannter main war 55089f3. Online-Stand ungeprüft. Die nächste Aufgabe gehört dem Kollegen auf items/stock. Marcello arbeitet währenddessen nicht parallel.

## Was wir bauen

Eigenständiges, freundliches Fantasy-Voxelabenteuer. Spieler sollen an der Heimatinsel sammeln, bauen und herstellen, das Wrack reparieren, durch die Burgruine hinabsteigen, Eisen und Fragmente gewinnen und über das Portal in Abenteuerwelten reisen. Der Lichtwald ist der erste Schwerpunkt. Wüste, Dschungel, Tundra, Ausrüstung, PvE, PvP und Multiplayer sind langfristige Bereiche mit unterschiedlichem Reifegrad. Keine Engine-, Netzwerk- oder Speichermigration. Gemeinschaftsinsel zurückgestellt.

Marcello legt Wert auf sichtbare Qualität aus der Spielkamera. Werkbank und scharfkantiger Stein sind die positiv bewerteten Massstäbe. Bei Axt, Holz und Brettern gibt es bereits technische Tests. Eine abschliessende gestalterische Abnahme steht aus. Lieber ein Item von der Herstellung bis zur tatsächlichen Verwendung fertigstellen. Die Referenzen aus verschiedenen SkySaga-Alphas zeigen Proportionen, Bewegungen und Details. Eigene Modelle erstellen. Keine fremden Spielressourcen übernehmen. Wiederkehrendes Motiv ist der kantig eingerollte Wirbel. Gezielt für Maserung, Enden oder Beschläge verwenden. Grosse klare Silhouette, warme Fasen, wenige kräftige Akzente, lesbare Icons und gross genug sichtbare Bodenfunde.

## Was in der letzten Runde geändert wurde

- 034402e dokumentiert die Filmszenen. bd5a49c, cd88ca6 und 4958bb9 betreffen den grossen blauen Griffstein mit Spitze nach unten und die erste Werkzeugfolge. baf8594 bindet den Stein als Axtkopf an den Stiel. Die Steinaxt ist ein Universalwerkzeug. Keine zusätzliche Steinspitzhacke in den Einstieg einführen. Alte IDs können weiterhin vorkommen.
- 0108207 lässt Stammabschnitte und Späne sichtbar werden. Holz kann im Vorbeigehen aufgenommen werden. 25a347e führt das gebundene Brettmodell, das Icon und die längs gemaserten Blöcke ein. Getestet wurden links, Rezept, Platzieren und Neuladen. Rechts und grosse Bauflächen bleiben offen.
- Relevante Handrezepte laut crafting.gd sind 1 Holz → 4 Bretter, 1 Brett → 4 Stöcke, 1 Brett + 1 scharfkantiger Stein → Steinaxt. Für die Axt ist kein separater Stock erforderlich. Der Bogen braucht 3 Bretter und 2 Stöcke an der Werkbank. Die Fackel braucht 1 Stock und 1 Holz. Rezepte erhalten. Fünf Paare für beide Hände, Zweihänder und Rüstungsanzeige beim Test berücksichtigen.

## Arbeitskarte für heute Nacht

1. Lies VISION.md, ARCHITEKTUR.md, die jüngsten Abschnitte von PROJEKT.md und ROADMAP.md, INSELPLAN.md, GESTALTUNG.md, QUALITAETSSTANDARD.md, ASSET_WORKFLOW.md und FORMSPRACHE.md Abschnitt 6. Im aktiven Spielordner nach stick suchen. Vorhandene Verwendung und bisherige Darstellung prüfen. Vorherbild sichern.
2. Für den Stock die Materialrichtung der City-Theke um 00:36 und die Lesbarkeit der Axt bei GTimeTV 07:04 prüfen. Gegenprobe ist das deutlich breitere Spaltholz bei 02:55. Das sind Analogien, keine belegte Nahansicht des Stocks. DESIGNATLAS.html, Verlauf/Sonnenhain/VIDEOANALYSE.md und Referenzvergleich-1619.md liefern Kontext. Private Videos, alte Testbilder und Chatverlauf liegen nicht im Klon. Fehlende Sichtprüfung offen benennen.
3. Ein eigener schlanker, kantig geschnitzter Stock mit erkennbarer Stirnseite und ruhiger Maserung. In kleiner Ansicht klar von Brettstapel, Fackel und Axtstiel unterscheiden. Produktion/Bretter und Produktion/Steinaxt als technische Beispiele. Neue Quellen in Produktion/Stock. Alte Blender-Skripte vor Ausführung auf absolute Pfade prüfen. Exporte im aktiven Spiel, Icon in Rezept und Hotbar, Fundmodell über salvage_drop.gd und Handmodell über survival.gd prüfen. Nur tatsächlich unterstützte Ansichten nutzen. Keine neue Waffe oder neue Spielregel einführen.
4. Godot 4.7.2 Standard, GL Compatibility. Letzte Vergleichsaufnahmen 1152 × 720 auf Apple M3. In separater temporärer Kopie vor Start eindeutigen Profilnamen in project.godot und eigenen SAVE_PREFIX in menu.gd konfigurieren. Benutzerpfad vor Spielstandzugriff über OS.get_user_data_dir() prüfen. Niemals das Teamprofil für Tests verwenden. Über das Menü neue Welt anlegen. 1 Holz → 4 Bretter → aus einem Brett 4 Stöcke und 3 Bretter Rest. Rezept, Icon, Fund, beide Hände soweit verfügbar und Neuladen prüfen. Kamera und Licht konstant halten. Echte Beobachtungen, simulierte Aktionen und offene Prüfungen unterscheiden.
5. Übergabe nach TEAM.md. Ersetze den aktuellen Status oben durch den tatsächlichen Stand, gib genau eine nächste Empfehlung. Auch bei Zeitmangel einen nachvollziehbaren Zwischenstand abgeben.

## Orientierung

Nur Verlauf/Sonnenhain/Spiel ist aktiv. menu.gd verwaltet Weltplätze. campaign.gd erweitert survival.gd und dieses main.gd. crafting.gd enthält Itemdaten und Rezepte. Alte absolute Mac-Pfade in der Historie ignorieren. Lokale Konten teilen keinen Chatkontext. Diese Datei ist die gemeinsame Gedächtnisstütze.
