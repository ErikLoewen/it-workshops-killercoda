# Musterlösung – 02.06

Interne Trainerreferenz; nicht in index.json verlinkt.

Voraussetzung: Nachtstation bereit, Teilnehmerkonto telegrafist, Arbeitsverzeichnis ~/nachtstation. Format der Befehle ist nicht prüfungsrelevant; das tatsächliche Ergebnis zählt.

## 1. Vergleich

```bash
cat uebergabe.txt
curl -i --max-time 3 http://10.26.2.26:4282/status
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Per IP: 200 und XEBICO // LEITUNG BEREIT. Per Statusname: curl 7, keine HTTP-Antwort. Namensauflösung ist Hypothese, nicht bereits bewiesene Ursache.

## 2. DNS

```bash
dig @10.26.2.20 hafenrelais.example A
dig @10.26.2.20 status.xebico.example A
dig @10.26.2.20 status.xebico.example A +short
```

A-Record des Hafenrelais: 10.26.2.20; Statusname: 10.26.2.26. +short zeigt Antwortdaten, nicht die Fehlerdiagnose. Keine externe DNS-Anfrage.

## 3. NSS

```bash
getent hosts status.xebico.example
cat /etc/hosts
grep '^hosts:' /etc/nsswitch.conf
cat /etc/resolv.conf
```

Getent liefert 10.26.2.20. Der lokale Treffer (files) übersteuert DNS; dnsmasq liest die lokale Hosts-Datei nicht. Die Anwendung läuft nur auf 10.26.2.26:4282, nicht auf 10.26.2.20:4282.

## 4. Geführte Korrektur

```bash
nano /etc/hosts
```

Nur den Statusnamen auf 10.26.2.26 ändern. Bei Editorproblemen Kopie in ~/hosts-entwurf.txt bearbeiten und mit cat ~/hosts-entwurf.txt > /etc/hosts in die vorhandene eingebundene Datei schreiben (siehe Teilnehmertext).

```bash
getent hosts status.xebico.example
curl -i --max-time 3 http://status.xebico.example:4282/status
dig @10.26.2.20 status.xebico.example A +short
```

NSS: 10.26.2.26; HTTP 200 und Statusmeldung; DNS unverändert. CHECK scheitert noch an der zweiten Zuordnung.

## 5. Challenge

```bash
dig @10.26.2.20 xebico.example A +short
getent hosts xebico.example
cat /etc/hosts
nano /etc/hosts
```

Gültiger Endzustand beispielsweise:

```text
127.0.0.1 localhost
10.26.1.10 nachtstation
10.26.2.26 status.xebico.example
10.26.2.26 xebico.example
```

Gültig sind auch beide Namen als Aliase in einer Zeile, Kommentare, andere Leerzeichen sowie das Entfernen eines oder beider veralteter Overrides, sofern DNS korrekt auflöst. Kein falscher zusätzlicher Eintrag, kein Ändern der Ausgangseinträge localhost und nachtstation.

```bash
getent hosts xebico.example
curl -i --max-time 3 http://xebico.example:4282/register
```

Erwartet: HTTP 200, STATIONSREFERENZ: H-26, PERSONALREFERENZ: JOHN MORGAN. CHECK muss unmittelbar und wiederholt erfolgreich sein. Namenszuordnung und Registerantwort sind keine Authentifizierung einer Person.

## 6. Abschluss

```bash
cat stationsregister.txt
cat archiv/vorfall-H-26.txt
```

Fiktive Unterlagen bestätigen Morgans Tod vor vier Tagen. Der Bericht ist unabhängig von der DNS-Abfrage bereitgestellt. Keine Todesursache oder kosmische Erklärung.

CHECK bestätigt den aktuellen technischen Endzustand, nicht die tatsächliche Durchführung der einzelnen Befehle oder das Lesen der Akten.
