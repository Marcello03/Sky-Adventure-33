# Arbeitsregeln für Sky Adventure

[Aktuelle Team- und KI-Übergabe mit Spielstand, Quellen und Vergleichsbildern](UEBERGABE.md)

Aktive Teamversion ist Sky-Adventure-33 auf main. Nur [Spiel/project.godot](Spiel/project.godot) starten. Die anderen Projektkopien sind Archivstände. [Start und Asset-Build](README.md).

Ziel ist ein vollständiges, eigenständiges Fantasy-Abenteuerspiel mit veränderbaren Voxelwelten. Sichtbare, spielbare Fortschritte und der Erhalt bestehender Spielmechaniken haben Vorrang.

## Bei jedem Auftrag

1. Auf Deutsch kommunizieren. [Projektstand](PROJEKT.md), [Roadmap](ROADMAP.md) und bei Grafikaufgaben den [Inselplan](INSELPLAN.md) lesen. Prüfen, was seit dem letzten Eintrag geändert wurde. Nutzeränderungen bewahren.
2. Den kleinsten spielbaren Schritt mit beobachtbarem Ergebnis wählen. Freigegebene Arbeiten direkt in den Projektdateien durchführen und selbst testen. Codekopieren und manuelle Einrichtung möglichst vollständig übernehmen.
3. Vor grundlegenden Architekturänderungen und destruktiven Eingriffen ausdrücklich Zustimmung einholen. Dazu zählen der Wechsel des Voxel-Backends, dauerhafte Engine- oder Renderermigration, inkompatible Speicherformate und die Einführung einer Netzwerkarchitektur. Auswirkungen, Alternative und Rückweg verständlich erklären. Bereits erteilte Freigaben im vereinbarten Umfang nutzen.
4. Vor Eigenentwicklungen Bestand, gepflegte Bibliotheken und lizenzierte Assets auf Eignung, Exportfähigkeit und Wartung prüfen. Herkunft, Version, Lizenz und nötige Hinweise neuer Fremdinhalte dokumentieren. Zusätzliche KI-Werkzeuge nur bei klarem Zeit- oder Qualitätsgewinn empfehlen. Referenzbilder als Gestaltungshilfe behandeln, keine ungeklärten Fremdassets ausliefern.
5. Änderungen über den echten Menüpfad prüfen. Testdaten isolieren, niemals echte Spielstände für Experimente verwenden. Eine Projektkopie allein garantiert kein separates Godot-Nutzerverzeichnis. Vor dem Start das tatsächlich verwendete user:// prüfen. Keine beschädigten Speicherplätze probeweise öffnen. Kein Git-Rückweg voraussetzen.
6. Für Grafikänderungen gleiche Ausgangskamera, Auflösung und Lichtbedingungen verwenden. Vorher/Nachher aus Spielerhöhe und in Bewegung beurteilen. Reine Starttests ohne Grafik belegen keine Bildqualität. Bei Gameplayänderungen betroffene Interaktion und erneutes Laden prüfen.
7. Nach jedem Arbeitspaket in PROJEKT.md Entscheidung, Gründe, geänderte Dateien, Testumgebung, Ergebnis und offene Risiken ergänzen. ROADMAP.md aktualisieren. Im Abschluss klar zwischen geprüft und vermutet unterscheiden und genau einen nächsten Schritt empfehlen. Unvermeidbare Nutzeraufgaben nummeriert mit erwartetem Ergebnis erklären.

Aktueller Freigabestand steht im letzten Eintrag des Entwicklungsprotokolls. Neuere ausdrückliche Anweisungen des Nutzers haben Vorrang.

## Gestaltung und Referenzen

Vor neuen Items, Blöcken und Materialänderungen die [visuellen Stilreferenzen](STILREFERENZEN.md) öffnen. Passende Spielbilder und Quelldateien vergleichen. Freigegebene Merkmale erhalten und neue Abnahmen dort mit Bild und Versionsstand ergänzen.

Bei Grafik, Oberfläche, Weltaufbau und Spielmechaniken [Gestaltungsleitfaden](GESTALTUNG.md) heranziehen. Passende Referenzen selbst online ergänzen, Spielansichten von Werbung und Alpha-Versionen unterscheiden. Beobachtung, eigene Entscheidung und Test getrennt dokumentieren. Vorhandene Bilder müssen nicht erneut vom Nutzer angefordert werden.

## Gestaltungsentscheidungen
Das angestrebte Spielerlebnis hat Vorrang vor bisherigem Aufwand. Bestehende Entwürfe eigenständig hinterfragen und bei erkennbaren Schwächen überarbeiten oder ersetzen. Wesentliche Unterschiede in Bedienung, Bildkomposition und Spielablauf anhand von Spielansichten prüfen. Eigene Gestaltung entwickeln. Für grundlegende Architekturänderungen und destruktive Eingriffe gilt weiter Regel 3.
