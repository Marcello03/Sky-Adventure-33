# Sonnenhain · Übergabe an Team und KI

**Stand nach Freigabe von Laub V8.** Der Baum ist abgeschlossen. Die nächste Designaufgabe ist noch offen. Bei einem neuen Auftrag die Hinweise in [AGENTS.md](AGENTS.md) und die jüngsten Einträge im [Protokoll](PROJEKT.md) beachten. Frühere Varianten dienen dem Vergleich.

## Einstieg
In GitHub Desktop auf main aktualisieren. Nur [Spiel/project.godot](Spiel/project.godot) mit Godot 4.7.2 öffnen. Den Erstimport abwarten und F5 drücken. Alternativ den [Mac-Starter](Sonnenhain%20spielen.command) verwenden. Alle Laufzeitmodelle sind enthalten. Blender wird nur zur Bearbeitung benötigt.

## Aktuelle Grafik und Zuständigkeiten

| Bereich | Spielstand und Bild | Einstieg in Spiel/ |
|---|---|---|
| Bäume | [Laub V8](Asset-Skripte/Laub-V8/Wild8Gruppe.png) mit vier unregelmässigen Schirmen, Zwischentrieben und Spitze. Stamm und Fuss beibehalten. | hain.gd, waldrinde.gd, hain.gdshader |
| Gras und Erde | [Erdreich V2](Asset-Skripte/Erdreich-V2/Graskante.png) mit durchgehenden Übergängen | blocks.gdshader, art/atelier |
| Abbau | [Bruch V8](Asset-Skripte/Bruch-V8/Bruchstufen_V8.png) für Naturstein, Erde, Gras und Mauerstein | art/bruch_v8, survival.gd |
| Eisen | [Helleres Erz](Asset-Skripte/Erdreich-V2/Eisen.png) und [Fund V1](Asset-Skripte/Eisenfund-V1/Rucksack.png) aus fünf Metallstücken | iron.gd, iron.gdshader, art/finds/ore.glb |
| Schlüsselstein | [V3](Asset-Skripte/Schluesselstein-V3/Hand.png) mit dezentem Schiefer, leuchtenden Bahnen und zwei getrennten Fundmodellen | veins.gd, veins.gdshader, art/finds/keystone_flow.gdshader, crafting.gd |

## Was erhalten bleiben soll
- Runde Kanten, klare Voxel-Silhouetten und dezente materialtypische Farbflächen. Im Inventar kleine Renderbilder der 3D-Funde. [Stilreferenzen](STILREFERENZEN.md) vor Änderungen vergleichen.
- Beim Erz bricht der Naturstein in drei Stufen. Die Einschlüsse bleiben erhalten. Der vierte Steinaxt-Treffer gibt den Fund. Der scharfkantige Stein darf keine Erze abbauen.
- Die sichtbaren Blattgruppen sind an bestehende Erntezellen gebunden. Ihre Ableger gehören zum gleichen Modell. Bei Änderungen Trefferflächen, Fällen und Laden prüfen.
- Die Generatoren in Asset-Skripte/Eisenfund-V1 und Asset-Skripte/Schluesselstein-V3 erzeugen GLB und PNG neben dem Skript. Änderungen separat prüfen und nur gewünschte Ergebnisse nach Spiel/art/finds übernehmen.

## Prüfung und offene Punkte
Für Tests eine isolierte Kopie mit eigenem Godot-Nutzerverzeichnis verwenden. Den tatsächlichen Pfad vor dem Erstellen einer Testwelt prüfen. Lokale Spielstände sind nicht mitgeliefert. Die bisherigen Einzeltests sind in [PROJEKT.md](PROJEKT.md) dokumentiert. Noch offen sind unter anderem ältere Spielstände mit Laub V8 und die vollständige Portalreise mit dem aktuellen Waldschlüssel. Weitere Aufgaben stehen in der [Roadmap](ROADMAP.md).
