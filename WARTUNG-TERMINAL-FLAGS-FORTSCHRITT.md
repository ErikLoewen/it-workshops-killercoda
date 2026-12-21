# Wartungsstand: Terminal, Flags und Fortschritt

## Status

Die gezielte lokale Abschlussprüfung des Wartungspatches ist abgeschlossen.
Empfohlen wird die Übernahme in eine Killercoda-Testveröffentlichung nach
Freigabe durch den Verantwortlichen. Die Unterrichtsfreigabe bleibt vom
anschließenden Plattformtest abhängig. Es wurde weder ein Commit noch ein Push
ausgeführt. Kein Test wurde auf der tatsächlichen Killercoda-Oberfläche durchgeführt.

## Befunde

In einer Ubuntu-24.04-Docker-Umgebung mit echtem Pseudoterminal wurde reproduziert:
Nach `exec su - waerter` innerhalb eines vom Root-Terminal gestarteten Skripts
führen `exit` und Strg+D zurück zur darüberliegenden Root-Shell.
`exec` ersetzt nur den Skriptprozess, nicht automatisch die Plattform-Shell.
Strg+C allein führte im untersuchten Standardfall nicht zum Benutzerwechsel.

Die bisherigen Watcher sendeten SIGINT an eine zuvor ausgewählte Bash.
Die vorherigen Prozessprüfungen verhindern kein Rennen zwischen Prüfung und
Signalzustellung. Ein dadurch verursachter Root-Wechsel wurde nicht eindeutig
reproduziert. Die Signalzustellung wurde vorsorglich entfernt.

Frühere Testprotokolle, besonders 01.06 und 02.04, beschreiben Risiken
mehrzeiliger Foreground-Skripte. Der neue Foreground bleibt deshalb ein Einzeiler.

## Neue Architektur

Alle 16 Szenarien verwenden ein Background-Setup und denselben Foreground.
Die gemeinsame Quelle und Pflege beschreibt
`skills/labforge-runtime/README.md`.
Der Keeper ersetzt eine beendete Teilnehmer-Shell, ohne das Setup auszuführen.
Startdatei-Hooks erfassen neu gestartete interaktive Root-Shells.
Der Prompt verwendet weiterhin die tatsächliche Bash-Benutzeridentität.

Sechs Flag-Workshops, 01.03 bis 01.08, verwenden den neuen literalen
Teilzeichenfolgenvergleich. Die übrigen zehn Workshops haben keine entsprechende
Flag-Abgabe und benötigen dafür keinen künstlichen neuen Schritt.

## Bisherige lokale Funktionsprüfungen

Die folgenden Ergebnisse stammen aus den lokalen Docker-/tmux-Läufen dieser
Bearbeitung. Sie ersetzen keinen Plattformtest. Nach späteren Änderungen sind
erneute Läufe erforderlich.

| Workshop | Startkonto und Startverzeichnis | Strg+C, Strg+D, exit, neues Terminal | Flag-Matrix |
|---|---|---|---|
| 01.01 | lokal geprüft; Home-Pfad anschließend korrigiert | lokal geprüft | entfällt |
| 01.02 | lokal geprüft | lokal geprüft | entfällt |
| 01.03 | lokal geprüft | lokal geprüft | 16 Fälle und Wiederholung lokal geprüft |
| 01.04 | lokal geprüft | lokal geprüft | 16 Fälle und Wiederholung lokal geprüft |
| 01.05 | lokal geprüft | teilweise; auch `su - nachtwache` geprüft | 16 Fälle und Wiederholung lokal geprüft |
| 01.06 | lokal geprüft | lokal geprüft | 16 Fälle und Wiederholung lokal geprüft |
| 01.07 | lokal geprüft | lokal geprüft | 16 Fälle und Wiederholung lokal geprüft |
| 01.08 | lokal geprüft | lokal geprüft | 16 Fälle und Wiederholung lokal geprüft |
| 02.01 | lokal geprüft | lokal geprüft | entfällt |
| 02.02 | lokal geprüft | lokal geprüft | entfällt |
| 02.03 | lokal geprüft | lokal geprüft | entfällt |
| 02.04 | lokal geprüft | lokal geprüft | entfällt |
| 02.05 | lokal geprüft | lokal geprüft | entfällt |
| 02.06 | lokal geprüft | lokal geprüft | entfällt |
| 02.07 | lokal geprüft | lokal geprüft | entfällt |
| 02.08 | lokal geprüft | lokal geprüft | entfällt |

Die Flag-Matrix umfasste vollständige Flag, Klammerinhalt, Präfix-/Klammerfreiheit,
zusätzliche Wörter, mehrere Argumente, leere Eingabe, falschen Wert, Teilwert,
nahezu richtigen Wert und Großschreibung. Negative Fälle erzeugten keinen Marker.
Bei 01.07 wurde die Reveal-Voraussetzung negativ geprüft. Für den anschließenden
isolierten Abgabetest wurde die Reveal-Datei als Testfixture erstellt; dies ist
kein vollständiger Musterlösungsdurchlauf.

Ein anfänglicher negativer Verify-Test für 01.04 entfernte den Marker im falschen
Arbeitsverzeichnis. Dieses Ergebnis darf nicht als bestandener Negativtest gelten.

## Statische Prüfungen

Nach dem bisherigen Stand wurden JSON-Syntax, Bash-Syntax, die synchronisierten
Laufzeitkopien, Fortschrittsanzeigen und `git diff --check` geprüft.
ShellCheck war auf dem Host nicht verfügbar.

## Grenzen der Abschlussprüfung

Der Folgeauftrag begrenzt neue Funktionsläufe auf 01.04, 01.05 und 02.04.
Die früheren Ergebnisse der übrigen Workshops wurden übernommen, nicht erneut
erzeugt. Vollständige Lösungsdurchläufe aller 16 Workshops, die umfassende
Überarbeitung historischer Testprotokolle und die Anpassung aller älteren
Python-Startup-Tests gehörten nicht zu dieser Abschlussprüfung.

Offen bleiben insbesondere Browser-Neuladen, Terminal-Reconnect, tatsächliche
Foreground-Ausführung, verzögerte Initialisierung und die visuelle Abnahme der
Positionsanzeigen auf Killercoda. Ein expliziter Neuaufruf bestehender
Kapitel-01-Setups kann weiterhin Aufgaben zurücksetzen; er ist kein
Wiederherstellungsweg. Die Wiederherstellung selbst ruft kein Setup auf.

## Plattformtest für jeden Workshop

1. Frische Sitzung starten und `whoami`, `id` und `pwd` protokollieren.
2. Einige Aufgaben lösen und Dateien beziehungsweise Konfigurationen sichern.
3. Strg+C mehrfach am Prompt und während laufender Befehle testen.
4. Strg+D und `exit` testen; das Startkonto muss zurückkehren.
5. Neues Terminal, Browser-Neuladen und Terminal-Reconnect testen.
6. Prüfen, dass weder Setup noch Aufgaben zurückgesetzt wurden.
7. Bei 01.03 und 01.04 Watcher während eines laufenden Befehls auslösen.
8. Vorwärts und rückwärts navigieren. Positionsanzeige mit `index.json` vergleichen.
9. Abschluss-CHECK zunächst fehlschlagen lassen, dann Musterlösung durchführen.
10. CHECK mehrfach ausführen. Erst sein Erfolg weist den technischen Abschluss nach.

Neue Browser-Sitzungen nach Ablauf der Plattform-Lebensdauer sind keine
Wiederherstellung derselben VM. Eine dauerhafte Speicherung ist hier nicht
implementiert.

## Nachprüfung des letzten Zwischenstands

Nach Entfernung des SIGINT wurde 01.04 lokal erneut durchlaufen:
Reveal, Strg+C, Strg+D, neues Terminal, Job-Control mit Strg+Z und `fg` blieben
unter `waerter`. Ein zusätzlicher absichtlicher Setup-Neuaufruf entfernte die
Reveal-Datei wieder. Das bestätigt die dokumentierte Grenze: Ein Setup-Neuaufruf
ist kein zulässiger Wiederherstellungsweg. Die Datei im Home blieb erhalten.

Der Foreground-Einzeiler ersetzt jetzt die initiale Root-Shell mit `exec` und
fängt SIGINT sowie TSTP während des Wartens ab. Damit soll ein abgebrochenes
Warten keine darüberliegende Root-Arbeitsumgebung freilegen. Die konkrete
Killercoda-Ausführung dieses Einzeilers muss weiterhin getestet werden.

Die beiden nicht kanonischen Asset-Pfade in 01.06 wurden auf die relativen
Dateinamen innerhalb von `assets/` korrigiert.

## Dateiübersicht

Die vollständige aktuelle Liste einschließlich neuer Dateien liefern:

```bash
git diff --name-only
git ls-files --others --exclude-standard
```

Geändert sind insbesondere alle 16 `index.json`, die Szenario-Setups und
Foreground-Dateien, die Teilnehmer-Schritte mit Positionsanzeigen, sechs
Flag-Werkzeuge beziehungsweise deren eingebettete Varianten, zwei Reveal-Watcher
und die neuen standardisierten Laufzeitdateien.

## Gezielte Abschlussprüfung vom 21. Dezember 2026

### Identifizierte und behobene Fehler

- Die Reveal-Watcher von 01.03 und 01.04 waren nach Verlagerung der Vorbereitung
  ins Background-Setup nicht mehr ausdrücklich zur Auslieferung deklariert.
  Ihre Existenz neben dem ausgeführten Setup-Skript war damit nicht gesichert.
  Beide werden jetzt über `details.assets.host01` hochgeladen. Die Setups
  starten diese Asset-Kopien. Der bestehende Synchronisierer kopiert und prüft
  sie gegen die unveränderten Szenarioquellen.
- Der verbindliche Watcher-Skill enthielt trotz eines neuen Vorspanns weiterhin
  ausführbare SIGINT-Anweisungen, eine Ein-Argument-Regel und eine automatische
  Prompt-Neuzeichnung ohne Enter. Diese widersprüchlichen Regeln wurden entfernt.

Keine weitere Terminalarchitektur wurde eingeführt. Flag-Inhalte und
Verify-Skripte wurden in dieser Abschlussprüfung nicht verändert. Kapitel 02
hat weiterhin keine neue Flag-Mechanik.

### Neue lokale Funktionsergebnisse

Umgebung: vorhandenes Image `lfx-ubuntu:test` auf Basis Ubuntu 24.04,
Docker mit NET_ADMIN und SYS_ADMIN, Bash und tmux-Pseudoterminals.

| Workshop | Gezielte Prüfung | Ergebnis |
|---|---|---|
| 01.04 | Originaldatei und Originalordner nicht beschreibbar; vorzeitige Flag abgewiesen; negativer CHECK | bestanden |
| 01.04 | Reveal während eines sieben Sekunden laufenden Vordergrundbefehls; Befehl läuft vollständig durch | bestanden |
| 01.04 | Strg+C, Strg+D, `exit`, neues Terminal; Kopie und bearbeitete Datei bleiben erhalten; Konto `waerter` | bestanden |
| 01.04 | 16 Flag-Fälle, wiederholte Abgabe, positiver und wiederholter CHECK, anschließend Marker am absoluten Pfad entfernt und negativer CHECK | bestanden |
| 01.04 | Marker-Metadaten vor/nach wiederholtem Verify unverändert | bestanden |
| 01.04 | Nach Asset-Korrektur: Watcher läuft nachweislich aus `/tmp/workshop-0104-assets/labforge/`; Reveal, zeilenbegrenzter Hinweis mit Enter-Aufforderung, Abgabe und CHECK | bestanden |
| 01.05 | Anfangs verweigerte Ausführung (126), gezieltes Ausführungsrecht, `su - nachtwache`, danach `su - mrs_ah` mit den vorgesehenen Lab-Passwörtern | bestanden |
| 01.05 | Flag durch ausführbare letzte Nachricht entdeckt und mit mehreren Argumenten eingereicht; CHECK zweimal erfolgreich | bestanden |
| 01.05 | `exit` kehrt zuerst zu `nachtwache`, dann zu `waerter` zurück; Strg+D und neues Terminal bleiben `waerter`; Ausführungsrecht erhalten | bestanden |
| 02.04 | Stationsadresse `10.26.1.10/24` auf `dach0`, Route und Ping zum Hafenrelais | bestanden |
| 02.04 | Loopback-HTTP lokal erfolgreich, Hafenrelais-Zugriff darauf mit curl 7 abgewiesen | bestanden |
| 02.04 | Freigabedienst an `10.26.1.10:4281` aus beiden Perspektiven erreichbar; CHECK zunächst negativ, danach zweimal positiv | bestanden |
| 02.04 | Strg+C, Strg+D, `exit`, neues Terminal; Konto `telegrafist`, Stations-Namespace, Arbeitsdatei und Dienst erreichbar | bestanden |
| 02.04 | Runtime-Installationsprüfung erfolgreich; kein `flag-einreichen` installiert | bestanden |

Beim Docker-Setup von 02.04 erschienen Hinweise auf schreibgeschützte
`net.ipv4.ip_forward`- und `net.ipv4.ping_group_range`-Sysctls. Der vorhandene
Containerzustand erlaubte dennoch den tatsächlich geprüften Routing-, Ping- und
HTTP-Verkehr. Das ist keine Bestätigung der Sysctl-Konfiguration einer
Killercoda-VM.

### Repositoryweite statische Prüfung

- 19 JSON-Dateien syntaktisch gültig; Strukturpfade vorhanden.
- 107 Bash-Dateien einschließlich der Laufzeit- und Reveal-Kopien mit `bash -n`
  erfolgreich geprüft.
- 247 Szenario-, Skript- und Asset-Referenzen vorhanden.
- Alle 16 Foreground-Dateien und 64 gemeinsamen Runtime-Kopien synchron;
  zusätzlich beide Reveal-Asset-Kopien synchron.
- Positionsanzeigen aller 16 Workshops stimmen mit `details.steps` überein,
  einschließlich Abschlussaufgabe. Prozentzahlen sind gerundet; die Anzeige
  bescheinigt keinen fachlichen Erfolg.
- `git diff --check` erfolgreich.
- Die Bildreferenzprüfung meldete ausschließlich `./assets/image1.png` in
  `03-wer-lauscht-auf-leitung-zwei/TEST-RESULTS.md:104`. Dort steht die Syntax
  als Inline-Code-Beispiel, nicht als tatsächliche Abbildung. Die übrigen
  87 geprüften Bildverweise sind vorhanden.
- ShellCheck ist nicht installiert und wurde nicht als bestanden gewertet.

### Nachweise und Empfehlung

Die lokalen Protokolle liegen unter `/tmp/opencode/final-0104.log`,
`final-flags.log`, `final-0104-check.log`, `final-0105.log`, `final-0204.log`,
`final-watcher-asset.log` und `final-static.log`.
Diese temporären Dateien sind keine dauerhaft versionierten Testartefakte.

Die lokale Prüfung ergibt keinen weiteren bestätigten Funktionsblocker.
Empfehlung: Freigabe für eine beaufsichtigte Killercoda-Testveröffentlichung,
noch keine uneingeschränkte Unterrichtsfreigabe. Dort die oben aufgeführten
Plattformtests durchführen. Besonders Reconnect, neue Tabs, Initialisierung
und die tatsächliche Ausführung des Foreground-Einzeilers bleiben offen.
