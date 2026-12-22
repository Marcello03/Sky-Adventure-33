# Laufendes Ladefenster im Lichtwald

Diese Messung untersucht die Lebensdauer des Geländes. Sie ersetzt keine Weltarchitektur im Hauptprojekt. Es gibt zwei getrennte Experimente.

## Lichtwald

Der Generator lightwood.gd erzeugt Seed 77 einmalig in einem lokalen Dictionary. Der Test teilt die Insel in Dateien zu je 16 × 16 Spalten inklusive Baumformen auf. Im Arbeitsspeicher bleiben der Verzeichnisindex und die geladenen Abschnitte. Der Generator läuft beim Wiederöffnen nicht noch einmal. Der Speichertest schreibt komplette geänderte Abschnitte erst in eine Zwischendatei und ersetzt dann das Ziel. Das ist weder eine Transaktion mit dem Inventar noch ein für bestehende Spielstände zugelassenes Format.

Das Ladefenster folgt dem gerundeten Blockzentrum. Innerhalb des Fensters haben nahe Bereiche Vorrang. Der Test entfernt zuerst überzählige Bereiche und bearbeitet einen Auftrag in kleinen Schritten. Beim Entladen werden Instanzgruppen und Kollisionsbereiche abgemeldet und die Einzelkörper explizit freigegeben. Bei Änderungen am Rand werden exponierte Nachbarflächen aktualisiert. 1,8 ms sind ein weiches Ziel. Lesen, Registrierung, Freigabe der Gruppen und Abschluss einer Teilmenge können das Ziel überschreiten.

Der Lauf startet über das Menü einer isolierten Kopie. Die Figur nutzt move_and_slide mit vorgegebener Geschwindigkeit statt Tastatureingabe. Die normale Spielphysikschleife ist während der Messung deaktiviert. Der Versuch setzt und entfernt Blöcke direkt über die Test-Schnittstelle im Ruhezustand. Auf jeder Rückkehr prüfen Strahlen die tatsächlichen Oberflächen an der entfernten und gesetzten Zelle. Der alte Körper muss ungültig und der neu geladene eine andere Instanz sein. Offene Gebiete vor der Figur müssen geladen sein, sonst hält der Test an und zählt die Warteframes.

## Grössentest

Die zweite Strecke nutzt ein eigenständiges Feld von 1000 × 1000 Spalten mit Hügeln und einem durchgehenden Weg. Es wird nur auf Anforderung erzeugt und hat keine gespeicherten Änderungen. Dies ist kein vergrösserter Lichtwald. Vor dem Wechsel muss die Zahl der Spielblöcke wieder den Ausgangswert auf Sonnenriff erreichen.

## Wiederholung

Nur in einer frischen Projektkopie mit eigenem config/name, neuem kit-Präfix im kopierten Menü und dazu passender Prüfung des Godot-Datenpfads in walk.gd. walk.gd, window.gd und ../ChunkDelta/delta.gd in die Wurzel der Kopie legen. Keine Änderungen an survival.gd nötig. Die beiden Godot-Debugprozesse nacheinander mit --fixed-fps 60 --quit-after 4800 -s walk.gd -- first und dann -- restart starten. Die Zeitmessung verwendet die reale Uhr. Die feste Simulationsrate ist keine FPS-Messung. Fehler, fehlende Endmarken und fehlgeschlagene Assertions machen einen Lauf ungültig.

## Einordnung und Quellen

[SkySaga-Technikbericht](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/) beschreibt distanzabhängige Voxelgrössen, vereinfachte Bäume und Sichtbarkeitsprüfung. Das konkrete Nachladen und die Speicherorganisation in diesem Versuch sind eigene Entscheidungen. [Voxel Tools Streams](https://voxel-tools.readthedocs.io/en/latest/streams/) bietet eine Alternative mit Hintergrundverarbeitung. Für den Vergleich wird der vorhandene MultiMesh-Adapter ohne zusätzliche Bibliothek weiterverwendet.

Das Testfenster enthält keine vereinfachte Fernansicht. Es kann sichtbare Kanten haben. Beim Verlassen eines Abschnitts wird nicht der ganze Godot-Prozessspeicher zurückgegeben. Material- und Mesh-Caches dürfen weiterleben. Gemessen wird die Lebensdauer der einzelnen Blockobjekte. Der Versuch verwendet noch einen Körper pro geladenem Block. Spielerinventar, NPCs, Lichtquellen aus der separaten Dekorationsphase, Portale und nicht geladene Projektile werden nicht gestreamt. Spielstände des Hauptprojekts dürfen nicht als Testeingabe verwendet werden.
