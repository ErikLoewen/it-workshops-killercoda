# Musterlösung – 02.07 v1.0-rc3

Interne Trainerreferenz, nicht in der Teilnehmernavigation verlinkt.
Voraussetzung: Nachtstation bereit, Benutzer telegrafist, Arbeitsverzeichnis ~/nachtstation. Keine früheren Sitzungsdaten erforderlich.

## 1. Basiszustand

```bash
whoami
pwd
cat uebergabe.txt
ping -n -c 3 -W 1 10.26.2.26
getent hosts status.xebico.example
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Erwartet: ICMP-Antworten, 10.26.2.26, HTTP 200 mit XEBICO // LEITUNG BEREIT. DNS, Strecke und direkte HTTP-Anwendung funktionieren. Ein Ping allein beweist weder einen geöffneten Port noch eine gesunde Anwendung.

## 2. Startfehler des Prüfdienstes

```bash
dienstctl pruefdienst status
ss -ltnp
tail -n 20 protokolle/pruefdienst.log
cat wartungsanleitung.txt
cat dienste/pruefdienst.conf
```

Kein aktiver Prüfdienst, kein Listener auf 4280. Der tatsächliche Startversuch endete mit Exit 1; das Log enthält UPSTREAM_PORT muss eine Zahl sein. Die Datei enthält UPSTREAM_PORT=abc.

## 3. Geführte Reparatur

Einmalig sichern (existierende Original-Sicherung nicht überschreiben):

```bash
cp dienste/pruefdienst.conf dienste/pruefdienst.conf.bak
nano dienste/pruefdienst.conf
```

UPSTREAM_PORT=abc durch UPSTREAM_PORT=4282 ersetzen. UPSTREAM_HOST=xebico.example beibehalten. Speichern (Strg+O, Enter), Nano verlassen (Strg+X).

```bash
cat dienste/pruefdienst.conf
dienstctl pruefdienst check-config
dienstctl pruefdienst start
dienstctl pruefdienst status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4280/status
```

Erwartet: gültige Datei, Prozess aktiv (dynamische PID), lokaler Listener 4280, HTTP 200 und XEBICO // LEITUNG BEREIT. check-config selbst startet nichts. Optional bewusst stop, status, start, erneute Anfrage.

## 4. Hauptdienst untersuchen

```bash
curl -i --max-time 3 http://127.0.0.1:4281/status
dienstctl nachtzentrale status
ss -ltnp
```

Erwartet: HTTP 502, aktiver Prozess, Listener 4281. Die Anwendung nimmt eine HTTP-Anfrage entgegen, kann den eigentlichen Abruf aber nicht ausführen. PID bei Bedarf mit ps -fp PID (tatsächliche Nummer) untersuchen.

## 5. Challenge

```bash
tail -n 20 protokolle/nachtzentrale.log
cat wartungsanleitung.txt
cat dienste/nachtzentrale.conf
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Log zeigt einen echten Verbindungsfehler zu xebico.example:4283; der direkte Test liefert über den richtigen Zielport HTTP 200. Die Hypothese eines falschen Anwendungsziels wird gestützt; ein genereller Netzausfall ist damit keine passende Erklärung. Die Konfigurationsdatei ist formal gültig (Port 4283 ist eine zulässige Zahl), aber nicht für diesen Auftrag funktional richtig.

Vor der Änderung die Originaldatei sichern:
```bash
cp dienste/nachtzentrale.conf dienste/nachtzentrale.conf.bak
nano dienste/nachtzentrale.conf
```

UPSTREAM_PORT=4283 durch UPSTREAM_PORT=4282 ersetzen. Speichern.

```bash
cat dienste/nachtzentrale.conf
dienstctl nachtzentrale check-config
dienstctl nachtzentrale restart
dienstctl nachtzentrale status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4281/status
```

Die laufende Anwendung übernimmt die Datei erst beim Neustart. Erwartet: HTTP 200 mit XEBICO // LEITUNG BEREIT. CHECK starten. Im Finish Nachricht über http://127.0.0.1:4281/nachricht abrufen. Die Gegenstelle liefert den Inhalt, der lokale Dienst reicht ihn tatsächlich weiter. Keine Flag, keine Datei mit einer scheinbaren Anwendungsantwort.

Alternative gültige Wege: beliebiger Editor, Kommentare und Leerzeichen in der Konfiguration, gleichwertige curl-Optionen, stop und start statt restart nach erfolgreicher Validierung. Die Original-Sicherung ist eine Lernhandlung, nicht separates CHECK-Kriterium. Der Prüfdienst muss für die unabhängige Challenge nicht weiterlaufen.

## 6. Wiederherstellung / Grenzen

- Syntaxfehler: Datei anhand Sicherung wiederherstellen und erneut korrigieren. Sicherung enthält die ursprüngliche Störung.
- Datei gültig, Status noch 502: gespeicherte Werte, vor allem Zielport, prüfen; anschließend restart, Status und curl wiederholen.
- Lokaler Prozess fehlt: dienstctl NAME status, Protokoll lesen, gegebenenfalls start nach Validierung.
- Ausgangsinfrastruktur fehlerhaft, fremder Listener, falscher Kontext, fehlender PID-Zugriff: keine globalen Dienste oder Prozesse verändern; frische Sitzung bzw. Kursleitung.
- CHECK prüft tatsächliche Challenge-Einstellungen, zugeordneten Prozess, Listener und Antwort sowie die erforderliche Basisinfrastruktur. Er beweist weder Hilfefreiheit noch tatsächliche Durchführung der einzelnen Befehle/Erklärungen. HTTP-GETs sind lesend; Fehler können normale Betriebslogzeilen erzeugen.
