# Lichtwald Ost

„Lichtwald Ost starten.command“ im Finder öffnen. Alternativ Spiel/project.godot mit Godot 4.7 öffnen und F5 drücken. Eine Testfigur und Welt anlegen. Nach der Ankunft auf Sonnenriff führt L zum Testwald mit Startausrüstung und Startwert 77. Auch die normale Waldreise am Portal verwendet die neue Generierung.

Am Landeplatz zwei Schritte geradeaus gehen, dann rechts auf den hellen Steinweg abbiegen. Er führt über die Laternenstege zum Sonnenhof. Für die Mine links abbiegen, für die Burg geradeaus. „Speichern & Hauptmenü“ unterbricht die Reise. R und anschliessende Bestätigung schliessen die Abenteuerinsel wie bisher.

Die Godot-Kennung „Sky Adventure - Lichtwald Ost“ und das Slotpräfix ostwald-v1 sind getrennt vom Hauptspiel und von der vorherigen Testversion. Keine alten Spielstände in diesen Entwicklungsstand kopieren. Rückweg zur bisherigen Fassung über ../Live/Lichtwald starten.command.

## Verfahren

- grove_plan.gd bestimmt einmalig die wenigen gemeinsamen Entscheidungen über Burg, Minengänge, Erzstellen und Baumanker. Dafür wird die bisherige kleine Kernfläche nach Kandidaten durchsucht. Es entsteht kein kompletter Weltblockbestand. Die östlichen Höhen, Inselränder und Vorkommen werden mit Weltkoordinaten und Startwert berechnet.
- window.gd fordert nur die benötigten 16er-Abschnitte an. Jeder Abschnitt berechnet einen Rand von drei Zellen für Baumkronen. Nur der Kern wird übernommen. Damit können sich zwei Abschnitte eine Krone teilen, ohne dass die Reihenfolge das Ergebnis ändert.
- Der erste Abschnitt unter der Figur ist synchron verfügbar. Weitere Abschnitte folgen in Teilschritten. In Bewegungsrichtung liegende Abschnitte haben bei gleicher Entfernung Vorrang. Am Rand liegen vereinfachte Geländemodelle ohne Kollision, die bei Übernahme des Detailmodells entfernt werden.
- Der Index der detaillierten Bereiche wird beim Entladen verkleinert. Spielereingriffe liegen separat pro Abschnitt vor. Ein leerer Eintrag entfernt einen generierten Block, ein Datensatz ersetzt ihn. Beim Neuladen folgen diese Eingriffe auf die ursprüngliche Generierung. Der Generatorstand 1 ist an diese isolierte Fassung gebunden. Eine spätere Generatoränderung benötigt eine explizite Versionsstrategie.
- Der Sonnenhof ist eine optionale Wächterprüfung. Der bestehende Boss bleibt in der Wachtburg. Die Fernformen sind gröber als das spielbare Terrain und bilden Bäume, Bauten und Änderungen erst in der Nähe korrekt ab. Richtungswechsel können sichtbare Übergänge verursachen.

## Quellen und Abgrenzung

Das [Interview zum Adventure Director](https://mcvuk.com/development-news/inside-skysagas-adventure-director/) beschreibt gezielte Wegführung und Ziele innerhalb prozeduraler Abenteuer. Der [Rendering-Bericht](https://interplayoflight.wordpress.com/2015/04/08/the-rendering-technology-of-skysaga-infinite-isles/) beschreibt Distanzstufen. Die konkreten Regeln, Abstände und Speicherentscheidungen sind eigene Entwürfe. Der Versuch baut auf der vorhandenen Godot-Implementierung mit FastNoiseLite und MultiMesh auf. [Voxel Tools](https://voxel-tools.readthedocs.io/en/latest/generators/) bleibt eine Alternative für die spätere Architektur.

## Testverfahren

Tests nur in isolierten Kopien mit eigenem Godot-Nutzerordner und frischem kit-Präfix. Keine Skripte auf vorhandene Slots richten. Tests/verify.gd vergleicht das ursprüngliche Gebiet vor Hinzufügen des Ostwegs mit Tests/original.gd und prüft zusätzlich die erweiterte Welt in umgekehrter Reihenfolge. Tests/check.gd startet über das Menü und nutzt gerichtete W-Eingaben. first und restart gehören zusammen, ebenso east und far. quick nutzt einen eigenen leeren Slot. Bei der Vergleichsroute und der langen Strecke ist die Gegnerphysik ausgesetzt. quick verwendet aktive Gegner. Die Tests sind Debugläufe mit festem Simulationsschritt, keine FPS-Messung.

## Die beiden Sonnensiegel

Gehe im Sonnenhof zu den beiden Schalen an den Seiten, schaue auf die Schale und drücke E. Jede weckt einen Wächter. Beide können gleichzeitig aktiv sein. Beobachte die Vorwarnung vor dem Sprung. Wenn beide Siegel am Sonnenrad leuchten, öffnet E die Truhe. Die Zutaten reichen am Amboss für eine Hainstahlklinge. Für die Heimkehr ist Dornfang weiterhin ein eigenes Ziel. R mit Bestätigung schliesst die Expedition und setzt den Hof für die nächste Reise zurück.

Die Skripte unter Tests/Sonnenhof sind nur für separate Debugkopien mit neuen Testkennungen und Testslots vorgesehen. trial.gd verwendet drei Prozesse für ersten Kampf und Entladen, zweiten Kampf und Belohnung sowie erneute Öffnung und Heimkehr. dual.gd testet die umgekehrte Reihenfolge, beide aktiven Wächter, erneute Interaktion und Teilgesundheit nach Neustart. Die Prüfung setzt die Figur an Testpositionen und ruft den E- und Schwertablauf gesteuert auf. Im Doppeltest wird der Teilschaden direkt gesetzt.

## Lichtwald als Rundreise

Für die normale Reise drei Fragmente in der Schlüsselsteinschmiede verarbeiten und am Tiefentor den Lichtwald auswählen. Für beide Ziele sind Steinschwert, Spitzhacke und vier Portionen gegrilltes Fleisch ein guter Start. H heilt, sofern Proviant vorhanden ist. Die Blickrichtung oben links hilft nach Kämpfen beim Orientieren.

1. Vom Landeplatz nach Osten über die Stege gehen. Am Sonnenhof die Feuerschalen einzeln mit E entzünden, jeweils den Wächter besiegen und die Truhe am Altar öffnen. Sie liefert den Stock und zwei Hainstahl für die Klinge. Dieser Umweg ist freiwillig.
2. Nach Westen zur Kreuzung zurücklaufen. Nach Norden durch das Tor in den Burghof gehen. Deckung vor dem Schützen suchen und bei Dornfang seitlich ausweichen.
3. Nach dem Sieg die Truhe westlich des Tors mit E öffnen. „Alles einpacken“ nimmt den gesamten Inhalt mit, auch selbst abgelegte Gegenstände. Für einzelne Stapel bleiben Klick und Umschalt-Klick verfügbar. Lose Beute separat einsammeln.
4. R zeigt vor der endgültigen Rückkehr die offenen Schätze. „Weiter erkunden“ bricht die Heimkehr ab. Nach der Rückkehr an der Schlüsselsteinschmiede oder am Amboss die Hainstahlklinge wählen. Falls der Sonnenhof ausgelassen wurde, liefert ein Brett im Handwerk vier Stöcke.

### Prüfungen unter Tests/Reise

Nur in separater Debugkopie starten. Projektname und Prüfung auf das Godot-Nutzerverzeichnis in den Tests gemeinsam auf eine neue Kennung ändern. In menu.gd für jeden frischen Test einen neuen SAVE_PREFIX mit user://kit- am Anfang verwenden. Für restart denselben Testpräfix wie für portal beibehalten. Niemals echte Slots verwenden. Ein Godot-Fenster zur Zeit, feste Simulationsrate für den reproduzierbaren Test, keine FPS-Messung.

- run.gd mit -- first nutzt L. Mit -- portal bereitet das Skript Figur, drei Fragmente und Ausrüstung an der Schmiede vor. Ab dort läuft die Figur mit simuliertem W, Blicksteuerung und echten Kollisionen. Der Test löst Tasten und Spielaktionen über die vorhandenen Handler aus. Kein manueller Klicktest.
- run.gd mit -- restart prüft das Wiederöffnen des Testslots nach der Rückkehr.
- edge.gd setzt den Bossstatus kontrolliert für die Sonderfälle Sperre, Teilleerung, Abbruch und fehlender Stock. Kein Kampftest.
