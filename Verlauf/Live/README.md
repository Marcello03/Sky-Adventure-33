# Lichtwald mit laufendem Ladefenster

1. Im Finder „Lichtwald starten.command“ öffnen. Alternativ Spiel/project.godot als separates Projekt in Godot 4.7 öffnen und mit F5 starten.
2. Eine Testfigur und Welt erstellen. Nach der Ankunft auf Sonnenriff L drücken. Der Test gibt eine Grundausstattung und öffnet den Lichtwald mit Seed 77. Der reguläre Portalweg bleibt erhalten.
3. Auf Platz 1 liegen Schwert und Spitzhacke. Rechtsklick schlägt mit der Spitzhacke zu. Auf Platz 2 links mit Brettern bauen. Den gepflasterten Weg Richtung Burg gehen und wieder zurücklaufen.
4. Zum Fortsetzen das Abenteuer offen lassen und über das Spielmenü speichern. R mit bestätigter Heimkehr beendet die Instanz. Nicht mit einem blossen Speichern verwechseln.

Eigene Godot-Kennung Sky Adventure - Lichtwald Test und waldprobe-Spielstände. Das Produktivprojekt bleibt unverändert. Die zusätzliche Kopie ist ein gesonderter Entwicklungsstand. Änderungen nicht unkontrolliert in beide Varianten einpflegen.

## Was läuft

window.gd gruppiert die geladenen Geländeobjekte in 16er Abschnitte. delta.gd verwaltet MultiMeshes und Kollisionsbereiche. main.gd schreibt über das bestehende ConfigFile erst eine temporäre Datei und benennt sie dann um. Für die Abenteuerinsel stammen Blockdaten aus dem vollständigen Abschnittsindex. Dadurch beinhaltet die Datei auch entladene und teilweise aufgebaute Abschnitte. survival.gd übersetzt Treffer in Blockobjekte und gleicht Nachbarschaftsänderungen ab. campaign.gd verbindet Laden mit normaler Physik, Eingang, Rückkehr und Spielobjekten. Lose Beute und Stationen behalten logische Einträge. Die Darstellung wird bei Rückkehr neu erstellt. Pflanzen werden pro Standort deterministisch gewählt. Gegner werden ausserhalb aktiver Bereiche ausgeblendet und pausiert.

## Grenzen

Beim Einstieg und Laden wird zunächst die ganze kleine Abenteuerinsel erzeugt. Ihr kompakter Blockindex bleibt im Speicher. Speicherstände sind vollständige Momentaufnahmen. Der Versuch ist kein Nachweis für eine vollständig ausgestattete Welt mit 1000 × 1000 Spalten. Gegner, Truhe und Todesrucksäcke bleiben als Objekte vorhanden. Der bisherige Rückkehrablauf schliesst die Abenteuerinstanz. Keine Übernahme bestehender Spielstände. Weder ein vollständiger Bossdurchlauf noch alle Waffen, Tod und Wiederbelebung oder ein Langzeittest sind abgedeckt.

## Nachweis

check.gd ist ausschliesslich für frische, isolierte Debugkopien mit passender Testkennung und eigenem kit-Präfix. Die Tests verwendeten das Menü, reguläre Physik, eingespeiste W-Tastenereignisse und direkte Aufrufe der Maustastenbehandlung. Die Vergleichsroute setzte Startausrüstung, Beute und Werkbank und pausierte Gegnerphysik. c-first.log und c-restart.log dokumentieren zwei Prozesse mit demselben Testslot. quick.log dokumentiert einen separaten Lauf mit L, aktiven Gegnern, Abbau an der Grenze, vollständiger Kontrolle der gespeicherten Gelände-IDs während des Ladens und anschliessender Heimkehr. start.log betrifft den ausgelieferten Starter bis zum Menü. Die Debugkopie unterscheidet sich bei Projektkennung und Slotpräfix.
