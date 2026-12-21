# Gemeinsamer Laufzeitstandard

## Pflege

Killercoda-Szenarien müssen unabhängig starten. Deshalb enthält jedes Szenario
eigene Kopien der Laufzeitdateien in `assets/labforge/`.
Die verbindlichen Quelldateien liegen in diesem Ordner.

```bash
bash skills/labforge-runtime/sync.sh
bash skills/labforge-runtime/sync.sh --check
bash skills/labforge-runtime/progress.sh --check
```

`sync.sh` aktualisiert außerdem den identischen Foreground-Einzeiler.
Laufzeitänderungen werden nur hier vorgenommen und anschließend synchronisiert.
Der Asset-Upload wird in jeder `index.json` ausdrücklich eingetragen.
Die Szenarioquellen `reveal-*.sh` von 01.03 und 01.04 werden ebenfalls in
`assets/labforge/` synchronisiert. Das Setup startet die hochgeladene Kopie.
Es setzt nicht voraus, dass Killercoda unreferenzierte Repository-Dateien neben
dem Setup-Skript bereitstellt.

## Teilnehmerterminals

`setup.sh` läuft als administratives Background-Skript. Am Ende installiert
`labforge-install` den Keeper und die Startdatei-Hooks und veröffentlicht die
root-eigene `participant.conf` atomar.

`foreground.sh` wartet höchstens 300 Sekunden auf diese Konfiguration und startet
den Keeper. Ein bereits unter einem Teilnehmerkonto laufender Foreground-Aufruf
beendet sich ohne weiteren Benutzerwechsel.

Der Keeper startet eine echte Bash unter dem vorgesehenen Konto. Netzwerk-Labs
wechseln vorher in ihren Stations-Namespace. Nach `exit` oder Strg+D startet
eine neue Teilnehmer-Shell. Dabei werden keine Aufgaben, Statusmarker oder
Szenariodateien neu erstellt. Das Arbeitsverzeichnis wird auf das Startverzeichnis
zurückgesetzt; ungespeicherte Eingaben bleiben nicht erhalten.

Hooks in `/etc/bash.bashrc`, `/etc/profile.d/labforge-participant.sh`,
`/root/.bashrc` und `/root/.bash_profile` erfassen neue interaktive Root-Shells.
Nichtinteraktive Prozesse bleiben unberührt. `sudo`-Shells mit `SUDO_USER`
und ausdrücklich mit `LABFORGE_ADMIN` gestartete Shells bleiben administrativ.
Diese Hooks sind eine Bedienhilfe, keine Sicherheitsgrenze gegenüber Root.

Nach fünf unmittelbar endenden Teilnehmerprozessen stoppt der Keeper, statt
unbegrenzt Neustarts zu versuchen. Ein vollständiger Sitzungsneustart kann
Teilnehmerdaten verlieren und ist keine Wiederherstellung.

## Asynchrone Hinweise

Watcher schreiben begrenzte Hinweise mit Zeilenumbrüchen auf das Teilnehmer-TTY.
Sie senden weder SIGINT noch andere Signale an Shells und injizieren keine
Tastatureingaben. Nach einer Meldung kann Enter den Prompt erneut anzeigen.
Eine verzögerte oder fehlende Terminalmeldung darf die freigelegte Datei oder
die Abgabe nicht ungültig machen.

## Flag-Abgabe

`flag-submit.lib` vergleicht den vollständigen erwarteten Klammerinhalt literal
mit den durch Leerzeichen verbundenen Argumenten. Präfix, Klammern,
Anführungszeichen und zusätzliche Wörter sind nicht entscheidend.
Groß- und Kleinschreibung bleiben entscheidend. Es gibt weder `eval` noch
einen aus der Flag gebildeten regulären Ausdruck.

Die Werkzeuge behalten ihre jeweiligen Reveal-Voraussetzungen und Marker.
Ein erfolgreicher Marker wird über `mktemp` und `mv` atomar veröffentlicht.
Verify bleibt lesend und wiederholbar. Nicht geschlossene Anführungszeichen
behandelt Bash; das Werkzeug erhält in diesem Fall noch keinen Aufruf.

## Navigationsanzeige

`progress.sh` zählt `details.steps`, einschließlich Abschlussaufgabe.
Intro und Finish zählen nicht als zusätzliche Abschnitte.
Die Prozentzahl beschreibt die aktuelle Position, keinen nachgewiesenen
Lernerfolg. Rückwärtsnavigation zeigt wieder die Position des geöffneten
Abschnitts. Die letzte Aufgabe nennt ausdrücklich den CHECK als Entscheidung.
Der Abschluss enthält keine unbedingte neue Erfolgsmeldung.

Die Creator-Dokumentation beschreibt Foreground, Background, Assets und Verify,
aber keinen verlässlichen Hook für jeden Browser-Reconnect und kein dokumentiertes
frei konfigurierbares Fortschrittswidget. Deshalb sind echte Plattformtests nötig:

- https://killercoda.com/creators
- https://killercoda.com/creators/get-started
- https://github.com/killercoda/scenario-examples

## Freigabestatus

Diese Änderung ist noch nicht freigegeben. Siehe
`WARTUNG-TERMINAL-FLAGS-FORTSCHRITT.md` im Repository-Hauptverzeichnis.
