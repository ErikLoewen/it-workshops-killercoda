# Musterlösung – 02.08 v1.0-rc1

Interne Trainerreferenz. Voraussetzung: Nachtstation bereit, Teilnehmerkonto telegrafist, Arbeitsverzeichnis ~/nachtstation. Keine früheren Sitzungsdaten. Kein sudo. Alle HTTP-URLs sind Terminalziele im Lab.

## 1. Referenzzustand ermitteln

```bash
whoami
pwd
cat uebergabe.txt
cat wartungsanleitung.txt
ip address
ip route get 10.26.2.26
ping -n -c 3 -W 1 10.26.2.26
curl -i --max-time 3 http://10.26.2.26:4282/status
```

10.26.1.10/24, dach0, via 10.26.1.1, tatsächliche ICMP-Antwort und HTTP 200 mit XEBICO // LEITUNG BEREIT. Kein allgemeiner Netzausfall.

## 2. Namensfehler isolieren

```bash
dig @10.26.2.20 status.xebico.example A +short
getent hosts status.xebico.example
dig @10.26.2.20 xebico.example A +short
getent hosts xebico.example
cat /etc/hosts
```

DNS liefert beide Male 10.26.2.26, getent für xebico.example dagegen 10.26.2.20. Der lokale Treffer übersteuert DNS. Die richtige IP allein beweist keine Identität.

```bash
whoami
cp /etc/hosts ~/hosts-ausgang.txt
nano /etc/hosts
```

Originalsicherung einmalig. Nur die fehlerhafte Zeile xebico.example auf 10.26.2.26 ändern oder entfernen; localhost und nachtstation sowie Statusname bleiben semantisch korrekt. Bei eingebundenem Dateipfad und Editorproblemen Kopie bearbeiten und mit cat ~/hosts-entwurf.txt > /etc/hosts zurückschreiben (nur bestätigter Kontext). Kein mv/sed -i auf dem Mountpunkt.

```bash
getent hosts xebico.example
getent hosts status.xebico.example
curl -i --max-time 3 http://xebico.example:4282/status
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Beide HTTP 200, richtiger Body. CHECK scheitert noch an den Diensten.

## 3. Prüfdienst

```bash
dienstctl pruefdienst status
ss -ltnp
tail -n 20 protokolle/pruefdienst.log
cat dienste/pruefdienst.conf
dienstctl pruefdienst check-config
dienstctl pruefdienst start
dienstctl pruefdienst status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4280/status
```

Kontrolliert gestoppt; Konfiguration bereits gültig. UPSTREAM_HOST=xebico.example, UPSTREAM_PORT=4282; früherer Fehler im Log ist eine reale Probe des initialen Namensfehlers. Nach Start aktiver Prozess, Listener 4280, HTTP 200. Wenn zuerst gestartet, 502 bis zur Hosts-Korrektur; dann Status erneut abrufen. CHECK scheitert weiterhin an der Nachtzentrale.

## 4. Nachtzentrale

```bash
dienstctl nachtzentrale status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4281/status
tail -n 20 protokolle/nachtzentrale.log
cat dienste/nachtzentrale.conf
cat wartungsanleitung.txt
curl -i --max-time 3 http://xebico.example:4282/status
cp dienste/nachtzentrale.conf dienste/nachtzentrale.conf.bak
nano dienste/nachtzentrale.conf
```

Die aktuelle Antwort ist 502. Der Log nennt den tatsächlichen Abrufversuch auf Port 4283; die Gegenstelle antwortet auf Port 4282. Nur UPSTREAM_PORT=4283 durch UPSTREAM_PORT=4282 ersetzen. Original-Sicherung nicht überschreiben.

```bash
cat dienste/nachtzentrale.conf
dienstctl nachtzentrale check-config
dienstctl nachtzentrale restart
dienstctl nachtzentrale status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4280/status
curl -i --max-time 3 http://127.0.0.1:4281/status
```

Beide Dienste aktiv, Listener 4280 und 4281, HTTP 200 und erwarteter Inhalt. CHECK besteht.

## 5. Finale (Spoiler)

Im Finish:

```bash
curl -i --max-time 3 http://127.0.0.1:4281/nachricht
```

Die Anwendung der Gegenstelle erzeugt die Kontaktadresse aus self.client_address[0] der wirklichen Verbindung; 10.26.1.10 ist der erwartete Quellwert. Sie sendet den vollständigen Datensatz, der lokale Dienst reicht diesen weiter. SOL-III ist eine narrative Zuordnung, kein Schluss aus der IP. Der tatsächliche Netzwerkpeer des lokalen curl ist 127.0.0.1; der der direkten Anfrage ist 10.26.2.26. Diese Ebenen nicht gleichsetzen.

Erlaubte Alternativen: Löschen des fehlerhaften Hosts-Overrides bei funktionierendem DNS, Aliase in einer Zeile, Kommentare, andere Leerzeichen, beliebiger geeigneter Editor; Dienstaktionen stop/start statt restart. Der CHECK prüft keine Sicherung oder Befehlsreihenfolge. Sicherungen dienen der Reversibilität.

Bei Schreibfehlern in der isolierten Hosts-Datei aus der zuvor geprüften Kopie wiederherstellen und erneut korrigieren. Bei ungültiger Dienstkonfiguration Original aus der Sicherung wiederherstellen, korrigieren, validieren. Bei falschem Kontext oder geschützter Infrastruktur fehlgeschlagen: frische Sitzung; kein eigenständiges privilegiertes Eingreifen.
