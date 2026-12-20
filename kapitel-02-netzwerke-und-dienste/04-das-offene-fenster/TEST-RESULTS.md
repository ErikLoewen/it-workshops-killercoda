# Prüfbericht – v1.0-rc5

## Aktueller Repository-Stand

Paket- und Laufzeitversion v1.0-rc5; acht Illustrationen und Kapiteleintrag
sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung und
Teilnehmerpilot stehen aus. Die folgenden Abschnitte sind die Historie
der jeweils genannten Paket- und Repository-Prüfungen. Ältere Angaben zu
fehlenden Bildern oder einer noch nicht erfolgten Integration gelten nur
für die damalige Revision. Vorhandene Testnachweise bleiben erhalten.

## Historie der Paket- und Repository-Prüfungen

Datum: 16.12.2026. Implementierungsentwurf, keine Produktionsfreigabe.

## Tatsächlich durchgeführt (RC1)

Umgebung: Linux-Scratch-Executor, unprivilegiertes Konto agent (UID 1000), Bash, Python, curl, iproute2.

- 60 automatisierte Python-Tests erfolgreich, darunter 36 Verifier-/Parser-Fixture-Prüfungen, 10 Helper-/Argument- und Shell-Tests, 5 echte HTTP-Prozess-/curl-Loopback-Tests, 1 echter Bash-PTY-/Job-Control-Test und 8 Paketvalidator-Regressionstests.
- Die HTTP-Tests verwenden ausschließlich flüchtige Ports an 127.0.0.1 und 127.0.0.2 und führen das reale Python-HTTP-Modul sowie curl aus. Sie prüfen echte inhaltsgleiche Antworten, falsche Ressource (HTTP 404), falschen Inhalt, adressspezifische Verbindungsverweigerung und wiederholte Antwort.
- Ein echtes lokales interaktives Bash-Terminal (PTY) startet den temporären Loopback-Server im Hintergrund, prüft die HTTP-Antwort, holt ihn mit fg zurück in den Vordergrund und beendet ihn mit Strg+C. Anschließend wird die Verbindungsverweigerung nachgewiesen. Das ist kein Killercoda-UI-Test. Eine erste Gesamtausführung traf eine Timing-Lücke im PTY-Test (Ctrl+C vor dem tatsächlichen Wechsel der Vordergrund-Prozessgruppe). Der Test wartet jetzt auf den bestätigten TTY-Prozessgruppenwechsel; fünf Wiederholungen und die abschließende Gesamtausführung bestanden. Teilnehmeranleitung: nach fg die Vordergrundausgabe abwarten, dann Strg+C.
- Paketvalidator: positiver bildloser Modus; Negativtests für fehlendes ./, fehlende Bilddatei, leeren Alt-Text, syntaktisch defekte Bildreferenz, unreferenzierte Datei, ungültigen WebP-Header und fehlenden Schritt. Keine Bilddateien erzeugt; ausschließlich temporäre Testdaten ohne Bildinhalt.
- Der Argumentparser des tatsächlich eingebetteten Relay-Helfers wird direkt ausgeführt. Zusätzliche Argumente, Optionen und falsche URLs werden abgelehnt. sudoers-Regeltext, nicht die tatsächliche Root-Policy, wird lokal geprüft.
- Der in setup.sh eingebettete rohe TCP-Empfängercode entspricht bytegenau dem aus 02.03 RC3; gestartet wird nur die Rolle leitung-zwei.py.
- Netlink-Probe (ip address und unshare): Cannot open netlink socket: Operation not permitted. Keine vollständige Namespace-Erstellung, kein Setup als Root, kein sudo-/visudo-Live-Test und keine geroutete HTTP-Verbindung durchgeführt. Auf dem lokalen Executor ist sudo nicht installiert.

Paketstruktur, JSON, Rechte, Dateireferenzen, Markdown, Bash-/Python-Syntax, Shell- und Python-Testcode erfolgreich geprüft. Setup als Nicht-root und Verify ohne vorbereitetes Lab verweigern die Ausführung mit konkretem Fehler, Status 1. Keine Repository-Dateien geändert, keine Bilder generiert.

## Noch offen

- Praktische FREE-Sitzung mit drei Namespaces, Rückroute und tatsächlichem Client-Quellkontext.
- visudo, sudoers-Policy, root-eigener Helper, Rechte, unprivilegierte Ausführung, positiver und negativer Zugriff auf beiden Ports.
- Alle drei Bindungen im realen Lab (insbesondere 0.0.0.0), tatsächliches ss -p, Teilnehmer-Terminal, Job-Control, Reconnect, CHECK sowie Reset.
- 30-minütiges Zeitbudget im Pilot, tatsächliche Lernwirkung nicht gemessen.
- Illustrationen erst nach RC1-Stabilisierung generieren und in der Killercoda-Oberfläche prüfen.

## RC2 – Korrektur des Teilnehmerstarts

Angaben aus dem gelieferten RC2-Paket:

Praxishinweis aus Eriks Screenshot: Der gesamte Setup-Code wurde im Vordergrundterminal angezeigt, danach blieb root@ubuntu sichtbar; die erwartete Teilnehmer-Shell erschien nicht. Die genaue Ursache ist ohne Plattformprotokoll nicht nachgewiesen.

- Setup als offizielles Killercoda-Background-Skript; es beendet sich nach Vorbereitung und schreibt atomar running/ready/error. Ein separates einzeiliges Foreground-Skript wartet maximal 240 Sekunden, prüft zusätzlich die RC2-Bereitschaftskennung und startet erst dann die interaktive Teilnehmer-Shell.
- Fehlerstatus mit Hinweis auf den fehlgeschlagenen Vorbereitungsschritt statt stiller Rückkehr. Die Teilnehmer werden ausdrücklich aufgefordert, nicht am Root-Prompt zu arbeiten.
- Netzwerk, Ports, Helper-Rechte, Challenge und Verify-Prüfkriterien unverändert; Verify-Kennung auf RC2 aktualisiert. Keine Bilder.
- 66 lokale Tests bestanden (60 bisherige Tests und 6 neue Starterprotokoll-Tests mit temporären Testpfaden/Stub). Paketvalidator erneut bestanden; Setup-/Verify-Negativtest ohne Root bzw. Lab weiterhin erfolgreich. Beide Startskripte mit Bash-Syntaxprüfung.
- Keine echte Killercoda-VM-Ausführung; insbesondere tatsächlichen Wechsel zu telegrafist, Netz-Namespaces und sudo-Policy im neuen Praxistest kontrollieren.

## RC3 – Ein Terminal für alle Aufgaben

Angaben aus dem gelieferten RC3-Paket:

Praxishinweis: Eriks Screenshot bestätigt den Teilnehmerprompt telegrafist in RC2. Der Python-Prüfdienst wurde mit & erfolgreich als Hintergrundjob gestartet, seine asynchrone Startmeldung überlagerte jedoch optisch den Prompt. Weitere Killercoda-Tabs können außerhalb des Stations-Namespace als Root starten.

- Alle Serverstarts in Anleitung, Challenge und Musterlösung jetzt mit -u und > LOGDATEI 2>&1 &. Start- und Zugriffsprotokoll bleiben sichtbar über cat; Logdateien befinden sich außerhalb der bereitgestellten Verzeichnisse. Nur Tab 1 erforderlich; hafen-curl stellt den entfernten Client-Kontext unverändert bereit.
- jobs und gezieltes kill %+ beim verifizierten eigenen Job ersetzen den bisherigen fg-/Strg+C-Pfad. ss kontrolliert anschließend, dass der Listener verschwunden ist. Bei mehreren Jobs konkrete Jobnummer wählen.
- 67 lokale Tests erfolgreich. Der zusätzliche interaktive PTY-Test führt die neue Variante für beide Logdateien mit einem echten Python-HTTP-Server aus, sendet curl im selben Terminal, kontrolliert die protokollierte Anfrage, das Ausbleiben von Serverausgaben am Prompt und die Verbindungsverweigerung nach kill %+. Der bisherige Job-Control-Test bleibt als Regression erhalten.
- Netzwerkaufbau, Ports, Helper-Rechte und CHECK-Prüfkriterien unverändert; Versionskennung auf RC3 aktualisiert. Keine Illustrationen oder Repository-Änderungen im gelieferten Paket.
- Vollständiger Killercoda-Praxistest weiterhin offen. Der lokale PTY-Test bestätigt das Bash-Verhalten, nicht die Plattformintegration oder das geroutete Lab-Netz.

## RC4 und RC5 – Angaben aus dem gelieferten RC5-Paket

RC4 entfernt Tab-Vorgaben und redundante Setup-/Prompt-Kommentare aus
Intro und Schritt 2. Netzwerk, Befehle und CHECK-Logik bleiben unverändert.

RC5 bindet acht bereitgestellte WebP-Dateien ein. Laut Paketbericht wurden
alle Bilder dekodiert und ihre Aussagen mit den Aufgaben abgeglichen.
Das Loopback-Schaubild folgt erst nach der Beobachtung in Schritt 3;
der Bind-Adressvergleich steht in der aufklappbaren Selbstkontrolle.
Der Paketbericht nennt 67 bestandene lokale Tests. Live-Darstellung,
vollständige FREE-Abnahme und Pilotierung bleiben offen.

## Repository-Integration am 16.12.2026 (RC1)

Auf Benutzerauftrag als viertes Szenario in Kapitel 02 eingebunden.
Kapitelstruktur sowie Repository- und Kapitelübersicht wurden ergänzt.
Die vorhandenen Szenarien bleiben unverändert.

Der leere Ordner `assets/` wird durch `assets/.gitkeep` in Git erhalten.
Der Paketvalidator ignoriert diese Verwaltungsdatei bei der Bildprüfung,
damit der bildlose RC1-Modus auch nach einem frischen Checkout funktioniert.

Erneut durchgeführt:

- Paketvalidator mit 60/60 erfolgreichen Tests, einschließlich echter
  HTTP-Loopback-Anfragen und Bash-PTY-Jobsteuerung.
- Gültige JSON-Strukturen und vorhandene Kapitel-/Szenarioreferenzen.
- Bytevergleich des eingebetteten Leitung-Zwei-Dienstcodes mit 02.03 RC3.
- `git diff --check`.
- Didaktische Sichtprüfung: Vorwissen aus 02.03 wird abgerufen,
  Bind-Adressen werden mit Vorhersage und kontrollierten Änderungen verglichen.
  Die Challenge überträgt die geübten Schritte auf Port 4281.
- Primärquellen erneut geprüft: Python dokumentiert `--bind`, `--directory`
  und die Beschränkung von `http.server` auf Testzwecke. Das sudoers-Handbuch
  bestätigt exakte Argumentvorgaben und das Escaping von Doppelpunkten.
  - https://docs.python.org/3/library/http.server.html
  - https://man7.org/linux/man-pages/man5/sudoers.5.html
  - Killercoda-Struktur und Ubuntu-Backend entsprechen der in dieser
    Integrationsserie geprüften Dokumentation: https://killercoda.com/creators

Das vollständige Setup wurde auf dem Entwicklungsrechner nicht ausgeführt.
Die praktische Killercoda-Abnahme einschließlich sudo-/Namespace-Prüfung,
Reconnect und Zeitmessung sowie die Illustrationen bleiben offen.

## Repository-Aktualisierung auf RC2 am 16.12.2026

Hintergrund-Setup, separaten Vordergrund-Launcher und sechs Starttests
übernommen. Versionsangaben und Kapitelübersicht wurden aktualisiert.
Die Git-Anpassung für `assets/.gitkeep` und die RC1-Integrationsnotizen
bleiben erhalten.

Erneut bestanden: Paketvalidator mit 66/66 Tests sowie `git diff --check`.
JSON- und Skriptreferenzen, Bash-/Python-Syntax und Ausführungsrechte
werden vom Paketvalidator geprüft. Die neuen Tests prüfen Bereitschaft,
Fehlerstatus, Timeout und veraltete Kennungen mit kontrollierten Testpfaden,
nicht mit echten Netzwerk-Namespaces.

Lernziele und Aufgabenprogression bleiben unverändert. Die Warteanweisung
verhindert, dass Lernende vor dem Teilnehmerstart am Root-Prompt arbeiten.
Background-/Foreground-Zuordnung entspricht dem in dieser Integrationsserie
geprüften offiziellen Muster: https://killercoda.com/creators

Die praktische Killercoda-Abnahme des Teilnehmerstarts und der sudo-Policy
sowie die Illustrationen bleiben offen. Das vollständige Setup wurde
auf dem Entwicklungsrechner nicht gestartet.

## Repository-Aktualisierung auf RC3 am 16.12.2026

Anleitung, Challenge und Musterlösung verwenden nun Logdateien und das
gezielte Beenden eigener Hintergrundjobs. Versionskennungen, Starttests
und Kapitelübersicht wurden aktualisiert. Integrationsnotizen und die
Git-Anpassung für den leeren Bildordner bleiben erhalten.

Erneut bestanden: Paketvalidator mit 67/67 Tests und `git diff --check`.
Der neue PTY-Test prüft beide Logdateien, HTTP-Anfragen im selben Terminal
und das Beenden des eigenen Jobs. Lernziele und CHECK-Kriterien bleiben
unverändert; die Ausgabeumleitung wird vor der Challenge erklärt.

Primärquelle erneut geprüft: Das Bash-Handbuch beschreibt `jobs` und
Job-Spezifikationen bei `kill` sowie SIGTERM als Standardsignal:
https://www.gnu.org/software/bash/manual/html_node/Job-Control-Builtins.html

Die vollständige Killercoda-Abnahme und die Illustrationen bleiben offen.

## Repository-Aktualisierung auf RC5 am 16.12.2026

RC5 einschließlich der redaktionellen Änderungen aus RC4 und acht
Illustrationen übernommen. Kapitelübersicht und Versionsangaben wurden
aktualisiert. Die bisherigen Integrationsnotizen bleiben erhalten.
`assets/.gitkeep` entfällt, da das Verzeichnis nun Bilder enthält;
der Validator prüft die acht Bilddateien ohne Sonderausnahme.

Erneut bestanden: Paketvalidator mit 67/67 Tests, acht vollständige
Bildreferenzen mit Alt-Text und WebP-Header-/Längenprüfung sowie
`git diff --check`. Alle acht Bilder wurden mit `ffmpeg` erfolgreich
dekodiert. Der erste Dekodierversuch mit Python/Pillow war wegen
`ModuleNotFoundError: No module named 'PIL'` nicht möglich.

Lernziele und CHECK-Kriterien bleiben unverändert. Technische Schaubilder
folgen der eigenen Beobachtung beziehungsweise stehen in der Selbstkontrolle.
Bildpfade verwenden das in dieser Integrationsserie anhand der offiziellen
Dokumentation geprüfte Muster: https://killercoda.com/creators
Keine neue Webrecherche; keine erneute visuelle Inhaltsprüfung.

Die Illustrationen sind jetzt integriert. Ihre Darstellung in Killercoda
und die vollständige praktische Abnahme bleiben offen.
