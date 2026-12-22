# Sky Adventure gemeinsam weiterentwickeln

## Heute Abend

Marcello gibt den Stand nach den Brettern ab. Der Kollege übernimmt allein den Stock. Morgen prüft Marcello die Rückgabe. Im Zweifel gilt immer die jüngste bestätigte Übergabe in [SCHICHT.md](SCHICHT.md). Ältere Aufgaben zu Baum und Steinaxt sind überholt.

### Schnellstart mit dem ZIP

1. ZIP vollständig entpacken. Git, Codex mit deinem eigenen Konto und Godot 4.7.2 Standard bereithalten. Für Modellarbeit verwenden wir Blender 5.3.1. GitHub Desktop ist optional. Auf Windows nach der Git-Installation ein neues Terminal öffnen. Keine Passwörter oder Konten teilen.
2. Im entpackten Ordner mit SkyAdventure.bundle das Terminal öffnen. Alternativ diesen Ordner in Codex öffnen und Codex die folgenden drei Befehle ausführen lassen. Ein vorhandenes Projekt unverändert lassen. Bei belegtem Ziel einen neuen Ordnernamen wählen.

```sh
git clone -b team/uebergabe-01 SkyAdventure.bundle Sky-Adventure-Nacht
cd Sky-Adventure-Nacht
git switch -c items/stock
```

3. **Sky-Adventure-Nacht** als neues Projekt in Codex öffnen. Dort müssen AGENTS.md, SCHICHT.md, Produktion und Verlauf direkt sichtbar sein. Falls Git beim Commit eine Identität verlangt, dort den eigenen Namen und die eigene GitHub-Noreply-Adresse lokal mit git config user.name und git config user.email setzen.
4. Den folgenden Auftrag in einen neuen Codex-Chat einfügen.

> Du übernimmst die Nachtschicht für Sky Adventure. Lies AGENTS.md, README.md, TEAM.md und SCHICHT.md und die dort genannten Fachdateien. Prüfe Branch, Arbeitsbaum und ob 25a347e ein Vorfahr ist. Auf items/stock mit sauberem Start und passender Basis darfst du den Stock gemäss Arbeitskarte vollständig umsetzen. Arbeite auf Deutsch. Übernimm Einrichtung, Blender, Godot-Tests und Dokumentation selbst. Schütze echte Spielstände. Halte die Übergabe aktuell. Committe nur deine zugehörigen Dateien lokal und erstelle das geprüfte Rückgabebundle neben dem Projekt. Keine externe Veröffentlichung. Bei abweichendem Stand zuerst erklären, was fehlt.

5. Zum Spielen in Godot Verlauf/Sonnenhain/Spiel/project.godot importieren, den Import abwarten und F5 drücken. Eine neue Welt in einem freien Platz verwenden. Ufer, Wrack und Ruine sind die Orientierungspunkte. Für reine Tests gelten die isolierten Profile aus SCHICHT.md. Die Mac-Startdatei ist optional.

## Abgabe vor dem Schlafengehen

1. Codex soll SCHICHT.md mit Besitzer, Aufgabe, Basis, Ergebnis, offenen Risiken, Tests und nächstem Schritt aktualisieren. PROJEKT.md und ROADMAP.md nachführen. Änderungen kontrollieren, Quellen samt Exporten, Icons, .uid und .import mitnehmen. Keine Spielstände, Chatverläufe, Zugangsdaten, Testprofile oder .godot-Ordner. Nur eigene Änderungen committen. Auch einen unvollständigen Stand klar als Entwurf kennzeichnen.
2. Bei Übergabe per Datei im Projektordner nach dem Commit ausführen. Die erste Zeile muss items/stock zeigen, die zweite keine Änderungen. Bei Abweichung zuerst klären. Für weitere Runden jeweils neue Branch- und Dateinamen wählen.

```sh
git branch --show-current
git status --short
git log -1 --oneline
git bundle create ../Stock-Rueckgabe.bundle refs/heads/items/stock
git bundle verify ../Stock-Rueckgabe.bundle
```

3. Marcello die Datei **Stock-Rueckgabe.bundle** zusammen mit der letzten Commit-ID direkt schicken. Das Bundle enthält die Projektgeschichte. Nur im Team weitergeben. Den eigenen Ordner behalten, bis Marcello den Empfang bestätigt hat.

## Morgen bei Marcello

Datei neben den bestehenden Ordner Sky-Adventure legen. Genau diesen Projektordner in Codex öffnen und den folgenden Auftrag geben.

> Prüfe zuerst git status, die aktuelle Übergabebasis und ../Stock-Rueckgabe.bundle mit git bundle verify und git bundle list-heads. Importiere mit git fetch ../Stock-Rueckgabe.bundle refs/heads/items/stock:refs/heads/review/stock-01 in einen frischen lokalen Branch. Vergleiche die Commit-ID mit der Rückmeldung. Prüfe git merge-base --is-ancestor team/uebergabe-01 review/stock-01 und git diff --stat team/uebergabe-01...review/stock-01. Bei Abweichungen, bestehenden gleichnamigen Branches oder lokalen Änderungen nichts überschreiben. Lies die neue SCHICHT.md auf dem Prüfbranch, kontrolliere Änderungen inklusive Skripten und teste isoliert. Erkläre die Ergebnisse vor der Übernahme. Kein Push, Reset oder automatischer Merge.

Nach Abnahme auf dem geprüften Stand einen neuen Aufgabenbranch beginnen. Für die nächste Übergabe wieder ein vollständiges Bundle des aktuellen Aufgabenbranches erzeugen oder den GitHub-Weg verwenden. Die Startdatei der ersten Nacht bleibt ein historischer Stand.

## Dauerhaft über GitHub

- Marcello prüft im [Repository](https://github.com/Marcello03/Sky-Adventure) unter Settings → Collaborators den Schreibzugriff. Bei Bedarf den GitHub-Namen des Kollegen einladen. Dieser nimmt mit seinem Konto an. Jeder nutzt sein eigenes Codex-Abo. Das lokale Projekt genügt für Codex.
- Beim Klonen einer Bundle-Datei verweist origin zunächst auf die Datei. Für GitHub zuerst git remote -v prüfen. Nur wenn origin die Bundle-Datei ist, mit git remote rename origin paket umbenennen und mit git remote add origin https://github.com/Marcello03/Sky-Adventure.git GitHub hinzufügen. Bei einem vorhandenen GitHub-Klon origin beibehalten. Danach git fetch origin. Keine Tokens in URLs.
- Sobald beide Zugriff haben, den vollständigen geprüften Aufgabenbranch auf ausdrücklichen Wunsch veröffentlichen. Beim ersten Mal den Vergleich mit origin/main prüfen, da auch der bisher nur lokal bekannte Fortschritt enthalten sein kann. Pull Request nach main mit Ziel, Bildern, Tests und Risiken. Der andere prüft und übernimmt. Bei abweichender Historie gemeinsam klären. Niemals force-pushen.
- Danach in GitHub Desktop vor jeder Runde main auswählen, Fetch origin, Pull origin, New Branch. Falls die letzte Runde noch offen ist, direkt vom vereinbarten Übergabebranch starten. Nach der Arbeit Changes prüfen, Commit, Publish branch oder Push origin und Pull Request. Pro Runde einen Übergabeweg vereinbaren, um doppelte Übernahmen zu vermeiden.
- Immer nur eine Person pro .blend, .glb oder gemeinsamem Skript. Vor Parallelbetrieb survival.gd, campaign.gd, crafting.gd und project.godot ausdrücklich aufteilen. Bei Dokumentkonflikten beide Beiträge erhalten.
