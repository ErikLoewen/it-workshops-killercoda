# Prüfbericht – v1.0-rc3

## Aktueller Repository-Stand

Paketversion v1.0-rc3, Laufzeitversion v1.0-rc1; sieben Illustrationen und
Kapiteleintrag sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung
und Teilnehmerpilot stehen aus. Die folgenden Abschnitte sind die Historie
der jeweils genannten Paket- und Repository-Prüfungen. Ältere Angaben zu
fehlenden Bildern oder einer noch nicht erfolgten Integration gelten nur
für die damalige Revision. Vorhandene Testnachweise bleiben erhalten.

## Historie der Paket- und Repository-Prüfungen

Datum: 16.12.2026. Lokale Prüfung; reale FREE-Abnahme offen.

## Tatsächlich durchgeführt (RC1)

Umgebung: Linux-Scratch-Executor als unprivilegierter Benutzer (UID 1000), Python 3, Bash, iproute2.

- Paketvalidator bestanden: JSON, fünf Schritte, abschließender CHECK, Dateireferenzen, Markdown-Grundstruktur, Bash-Syntax der drei Shellskripte und ausführbare Rechte.
- 35 Tests des tatsächlich eingebetteten Verifier-Codes bestanden (kontrollierte ss-Fixtures und reale lokale Testdateien, einschließlich FIFO, Symlink, ungültigem Encoding, Übergröße, wiederholtem Lesen, dynamischer PID und falscher Zuordnung).
- Drei Tests der tatsächlich eingebetteten Dienstquellen bestanden: Client-Syntax, reale TCP-Verbindung mit Empfangsfunktion auf einem flüchtigen Loopback-Port sowie reale TCP-/UDP-Sockets mit derselben flüchtigen Portnummer und UDP-Datengramm. Kein vollständiger Dienstprozess-/Namespace-Test.
- Summe: 38/38 Python-Tests.
- Zwei Shell-Negativtests: setup.sh als Nicht-root und verify.sh ohne vorbereitetes Lab, jeweils Status 1 mit verständlicher Fehlermeldung.
- Unshare-Probe: ip link/address im neuen Namespace scheitern mit "Cannot open netlink socket: Operation not permitted". Die produktive Plattformkonfiguration wurde nicht verändert. ss konnte lokal keine vollständigen Prozessinformationen liefern. Deshalb wurde das vollständige Setup nicht gestartet.

## Ergänzung RC2 – Bildintegration (16.12.2026)

Angaben aus dem gelieferten RC2-Paket:

- Paketvalidator erneut bestanden; alle 38/38 Python-Tests erfolgreich erneut ausgeführt.
- Sieben unterschiedliche WebP-Dateien dekodiert und sieben eindeutige relative Markdown-Bildreferenzen einschließlich Alt-Text aufgelöst.
- Bildmotive und Beschriftungen visuell kontrolliert; Beispielwerte im Text an das Schaubild angepasst.
- Shellskripte, Python-Tests und index.json bytegenau unverändert gegenüber RC1.
- Reale Darstellung in Killercoda noch nicht getestet.

## Ergänzung RC3 – Korrektur der Bildpfade (16.12.2026)

Angaben aus dem gelieferten RC3-Paket:

- Fehlerbefund aus dem Praxistest: RC2 zeigte Bilder nicht an. Vergleich mit dem funktionierenden Archiv 02.02 RC3: Dort beginnen alle Bildpfade in Markdown mit `./assets/`; in 02.03 RC2 fehlte das führende `./`.
- Alle sieben Pfade nach diesem vorhandenen Muster korrigiert.
- Paketvalidator wie in 02.02 verschärft: Präfix, Endung, Alt-Text, Dateiexistenz, WebP-Header, Vollständigkeit und Eindeutigkeit. Positivtest sowie gezielter Negativtest ohne führendes `./`.
- 38/38 Python-Tests erneut bestanden. Bilddateien, Setup, Verify und index.json unverändert.
- Erneuter realer Killercoda-Darstellungstest steht noch aus.

## Ausstehend

- Realer Namespace-Aufbau, Routing und Archiv-Verbindung über das Dachrelais.
- Echte Prozesssichtbarkeit mit ss -p unter telegrafist, ps-Ausgabe und kompletter CHECK in Killercoda.
- Wiederholtes Setup, frische Sitzung, Abschlussdarstellung, Terminal-Reconnect, tatsächliche Teilnehmerzeit.
- Darstellung aller sieben integrierten Illustrationen im realen Killercoda-Frontend prüfen.
- Kapitel 02.02 praktische FREE-Abnahme weiterhin ausstehend gemäß dessen Repository-Prüfbericht. Vor Veröffentlichung Projektfreigabe einholen.

Kein Szenario auf GitHub verändert oder veröffentlicht. Keine empirische Lernwirkung behauptet.

## Repository-Integration am 16.12.2026

Auf Benutzerauftrag aus `kapitel-02-workshop-0203-leitung-zwei-v1.0-rc1.zip`
übernommen und als drittes Szenario in Kapitel 02 eingebunden.

- `./validate-package.sh` erneut bestanden: Paketstruktur, JSON, Dateireferenzen,
  Markdown-Grundstruktur, Bash-Syntax, Ausführungsrechte und 38/38 Python-Tests.
- Alle drei `structure.json`-Dateien im Repository auf gültiges JSON und
  vorhandene Szenario- beziehungsweise Kapitelziele geprüft.
- Didaktische Sichtprüfung: Abruf und Vorhersage, angeleitete Listener- und
  Prozessanalyse, selbstständige Übertragung in der Challenge sowie Reflexion
  bleiben erhalten. Die Geschichte schließt an das Finish von 02.02 an.
- Offizielle Killercoda-Beispiele für Gruppen, Foreground-Skripte und das
  Ubuntu-Backend erneut geprüft. Die verwendeten `ss`-Optionen mit dem
  iproute2-Handbuch abgeglichen:
  - https://github.com/killercoda/scenario-examples-groups/blob/main/structure.json
  - https://github.com/killercoda/scenario-examples/blob/main/foreground-background-scripts/index.json
  - https://github.com/killercoda/scenario-examples/blob/main/ubuntu-simple/index.json
  - https://man7.org/linux/man-pages/man8/ss.8.html

Das vollständige Setup wurde auf dem Entwicklungsrechner bewusst nicht
ausgeführt. Die oben genannten praktischen Prüfungen in einer frischen
Killercoda-VM, der Anfängerpilot und die Illustrationen bleiben offen.
Kapitel 01 und die Szenarien 02.01/02.02 wurden nicht verändert.

## Repository-Aktualisierung auf RC2 am 16.12.2026

RC2 ergänzt sieben Illustrationen mit Alt-Texten und passt die Beispielwerte
an die Schaubilder an. Lernziele, Challenge-Kriterien und technische Skripte
bleiben unverändert. Die RC1-Integrationsnotizen bleiben als Historie erhalten.

Bei der Integration erneut geprüft: Paketvalidator mit 38/38 erfolgreichen
Tests, sieben eindeutige Bildreferenzen mit Alt-Text und WebP-Dateikennungen
sowie `git diff --check`. Eine erneute visuelle Bildprüfung und ein
Killercoda-Lauf wurden dabei nicht durchgeführt. Keine neue Webrecherche,
da nur Illustrationen und zugehörige Texte übernommen wurden.

## Repository-Aktualisierung auf RC3 am 16.12.2026

Bildpfade und verschärften Paketvalidator übernommen, Versionsangaben
aktualisiert und bestehende Integrationsnotizen erhalten. Lernziele,
Aufgabenprogression und technische Dienstskripte bleiben unverändert.

Erneut bestanden: Paketvalidator mit 38/38 Python-Tests sowie
`git diff --check`. Ein gezielter Negativtest in einer temporären Paketkopie
bestätigt, dass der Validator einen Bildpfad ohne führendes `./` zurückweist.
Die offizielle Creator-Dokumentation zeigt das verwendete Muster
`![From subdirectory](./assets/image1.png)`:
https://killercoda.com/creators

Der erneute Darstellungstest in Killercoda bleibt offen.

## Korrektur der Prozesszuordnung am 22.12.2026

### Befunde und Änderungen

- Die bisherige Listener-Suche mit anschließenden PID-Einzelabfragen erschwerte die Zuordnung. Der vollständige Lösungsweg enthielt zudem keine ausführbare Detailabfrage mit PID.
- `ps -fp 1234` ist mit tatsächlicher PID gültig. Eine gekürzte Befehlszeile bei 80 Spalten wurde auf dem Entwicklungsrechner und unter Ubuntu reproduziert. Der lange Skriptpfad konnte deshalb unvollständig erscheinen. Ob dies die konkrete Unterrichtsstörung verursachte, lässt sich ohne damalige Ausgabe nicht abschließend belegen.
- Schritt 3 vermittelt nun Skriptname, Prozesssuche mit `ps aux` und `grep`, tatsächliche PID und Listener-Zuordnung mit `ss -ltnp`. Die Challenge gliedert sich in drei Teilaufgaben. Hilfen, vollständiger Lösungsweg, Musterlösung, Trainerleitfaden und Testplan folgen demselben Ablauf.
- Die Teilnehmer-Bash ergänzt intern unbegrenzte Ausgabebreite für `ps`. Die Lernenden benötigen keine weitere Option. Die Setup-Vorprüfung prüft nun auch vollständige Skriptnamen und übereinstimmende PIDs in der Prozessübersicht.
- Der Paketvalidator erwartete noch `setup.sh` als Foreground, obwohl `index.json` bereits Background-Setup und separaten Foreground verwendet. Die Prüfung kontrolliert jetzt beide tatsächlichen Einträge.
- CHECK-Kriterien, Feldnamen, Dateipfade, Portbelegung, Handlung und zweizeilige Fortschrittsanzeigen bleiben unverändert. Im Verifier wurden nur zwei Diagnosehinweise an den neuen Weg angepasst.
- Alle sieben Illustrationen wurden visuell geprüft. Keine widerspricht dem neuen Arbeitsweg; keine Bildänderung war nötig.

### Tatsächlich durchgeführte lokale Tests

1. `./validate-package.sh` auf dem Entwicklungsrechner unter UID 1000 bestanden: Paketstruktur, JSON, Referenzen, Markdown-Grundstruktur, Bildreferenzen, Bash-Syntax, Rechte und **43/43 Python-Tests**.
2. Darunter fünf neue Prozessregressionstests mit echten lokalen Prozessen und Sockets: ursprüngliches Abschneiden, vollständige `ps aux`-Ausgabe bei 60/80/120 Spalten, gefilterte Skriptsuche, optionale Detailabfrage und identische PID bei `ps` und `ss`. Alle Sockets dieser Tests verwenden flüchtige Loopback-Ports.
3. Vollständiges Setup in einem temporären Container auf Basis des lokal vorhandenen Images `lfx-ubuntu:test` mit Ubuntu 24.04 ausgeführt. Eigenes PID-, Mount- und Netzwerk-Namespace, Docker-Netzwerk `none`, Szenario nur lesend eingebunden. Für verschachtelte Netz-Namespaces wurden `SYS_ADMIN`, `NET_ADMIN` und `NET_RAW` freigegeben; AppArmor und Seccomp waren für diesen Container deaktiviert. Kein Host-Netz, keine Host-PIDs und keine beschreibbaren Host-Systemverzeichnisse eingebunden. `/proc/sys` wurde ausschließlich im Container schreibbar remountet.
4. Unter dem echten Konto `telegrafist` im Stations-Namespace alle drei Python-Dienstskripte mit vollständigen Namen gefunden. Ihre PIDs stimmen mit den Listenern überein. Prozesssichtbarkeit und lesbare Kommandozeilen sind gegeben. Der PID-Namespace ist gemeinsam; die getrennten Netzwerk-Namespaces sind keine Prozesssichtbarkeitsgrenze.
5. Den neuen Ablauf ausgeführt: `cd`, Register lesen, Prozesssuche bei 60/80/120 Spalten, Listener-Zuordnung, `ss -tan`, Bearbeitung mit echtem Nano am Pseudo-Terminal, Strg+O, Enter, Strg+X, `cat`, CHECK. Die Teilnehmerbefehle liefen ohne zusätzliche Rechte oder Benutzerwechsel.
6. Leeres und falsch ausgefülltes Protokoll abgelehnt; korrektes Protokoll akzeptiert. Zweimaliger CHECK ließ das Dokument bytegleich. Sowohl der unprivilegierte Aufruf im Stationsnetz als auch der administrative CHECK-Einstieg bestanden.
7. Mit einer real aufgebauten Verbindung zum Ziel akzeptiert CHECK `ja` und lehnt den veralteten Befund `nein` ab. Nach Schließen der Testverbindung wird `nein` wieder akzeptiert.
8. Wiederholtes Setup bestand und erhielt das Protokoll bytegleich. Die Prüfung der installierten Terminal-Laufzeit mit `labforge-install --check` bestand.
9. Paketvalidator zusätzlich im Ubuntu-Container bestanden, einschließlich **43/43 Python-Tests**.
10. `git diff --check`, Bash-Syntax sämtlicher Szenarioskripte und Laufzeit-Assets sowie Asset-Dateireferenzen bestanden. Vergleich mit dem Ausgangsstand bestätigt: Fortschrittszeilen und sechs Tabellenfelder sind identisch; die eingebettete CHECK-Logik ist bis auf die Diagnosehinweise strukturell unverändert. Im eigentlichen Challenge-Auftrag steht keine Portlösung.

Die ersten Container-Testversuche deckten Grenzen des Testaufbaus auf: zunächst schreibgeschütztes `/proc/sys`, anschließend fehlende Root-Berechtigung zum Lesen fremder Namespace-Links und falsch codierte Nano-Tastatureingaben. Diese wurden im Testaufbau behoben: containerlokaler Remount, Namespace-Abfrage unter dem Teilnehmerkonto und Enter als Wagenrücklauf. Danach bestand der vollständige Lauf. Dafür waren keine weiteren Produktänderungen nötig.

### Grenzen und Quellen

Dies sind lokale Funktionsnachweise, **kein tatsächlicher Killercoda-Test**. Browserdarstellung, echter Plattform-Reconnect, frischer Plattformstart und Unterrichtszeit beziehungsweise Anfängerpilot bleiben offen. Der konkrete Fehler aus der Unterrichtssitzung lässt sich nicht nachträglich vollständig rekonstruieren.

Aktuell verifiziert:

- https://killercoda.com/creators
- https://gitlab.com/procps-ng/procps/-/raw/master/man/ps.1
- https://man7.org/linux/man-pages/man8/ss.8.html

Keine Änderungen an anderen Workshops, kein Commit und kein Push.
