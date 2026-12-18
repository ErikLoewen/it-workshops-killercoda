# Musterlösung – 02.06 v1.0-rc2

Interne Trainerreferenz; nicht in index.json verlinkt. Voraussetzung: Nachtstation bereit, Teilnehmerkonto telegrafist, Arbeitsverzeichnis ~/nachtstation. Es sind keine Daten einer früheren Sitzung erforderlich.

## 1. Namen und IP-Adressen

```bash
cat uebergabe.txt
curl -i --max-time 3 http://10.26.2.26:4282/status
```

HTTP 200 mit XEBICO // LEITUNG BEREIT. Derselbe Statusdienst als URL mit Name: http://status.xebico.example:4282/status. Die URL wird erst in Schritt 4 praktisch getestet. Name, IP-Adresse, Port und Pfad unterscheiden.

## 2. Lokales Verzeichnis

```bash
cat /etc/hosts
getent hosts nachtstation
getent hosts localhost
```

Erwartet: 10.26.1.10 nachtstation und 127.0.0.1 localhost. Beide vorgegebenen Namen werden lokal aufgelöst. Die Hosts-Datei bleibt unverändert.

## 3. DNS

```bash
dig @10.26.2.20 status.xebico.example A +short
dig @10.26.2.20 hafenrelais.example A +short
getent hosts hafenrelais.example
```

DNS meldet für Statusname 10.26.2.26. Der DNS-only-Name hafenrelais.example liefert mit beiden Werkzeugen 10.26.2.20. Der DNS-Server und die HTTP-Gegenstelle sind unterschiedliche Adressen im selben Hafenrelais-Namespace.

Optional: dig ohne +short zeigt Antwortdetails und TTL; unbekannt.example liefert NXDOMAIN. Keine verpflichtende Untersuchung der Resolver-Konfiguration.

## 4. Fehlersuche und Korrektur

```bash
dig @10.26.2.20 status.xebico.example A +short
getent hosts status.xebico.example
cat /etc/hosts
grep '^hosts:' /etc/nsswitch.conf
curl -i --max-time 3 http://status.xebico.example:4282/status
```

DNS .26, Systemauflösung .20; hosts: files dns. Der lokale Treffer übersteuert DNS; auf .20:4282 lauscht kein HTTP-Dienst. Curl meldet Fehler 7 ohne HTTP-Antwort, kein DNS-NXDOMAIN.

```bash
whoami
nano /etc/hosts
```

Nur als telegrafist im vorgesehenen Stationskontext bearbeiten. Nur die Zeile für status.xebico.example auf 10.26.2.26 ändern. Falls Nano nicht speichern kann, Kopie im Home bearbeiten und kontrolliert in die isolierte eingebundene Datei zurückschreiben (siehe Teilnehmertext).

```bash
getent hosts status.xebico.example
curl -i --max-time 3 http://status.xebico.example:4282/status
dig @10.26.2.20 status.xebico.example A +short
```

NSS: 10.26.2.26; HTTP 200 plus Statusmeldung; DNS unverändert. CHECK scheitert noch an der zweiten Zuordnung. Freiwillig: /etc/resolv.conf lesen, nicht bearbeiten.

## 5. Challenge

```bash
dig @10.26.2.20 xebico.example A +short
getent hosts xebico.example
nano /etc/hosts
```

Gültiger Endzustand beispielsweise:

```text
127.0.0.1 localhost
10.26.1.10 nachtstation
10.26.2.26 status.xebico.example
10.26.2.26 xebico.example
```

Gültig sind auch beide Namen als Aliase in einer Zeile, Kommentare, andere Leerzeichen sowie das Entfernen eines oder beider veralteter Overrides, sofern DNS korrekt auflöst. Kein falscher zusätzlicher Eintrag, keine Änderung der Ausgangseinträge localhost und nachtstation.

```bash
getent hosts xebico.example
curl -i --max-time 3 http://xebico.example:4282/register
```

Erwartet: HTTP 200, STATIONSREFERENZ: H-26, PERSONALREFERENZ: JOHN MORGAN. CHECK muss unmittelbar und wiederholt erfolgreich sein.

## 6. Abschluss

```bash
cat stationsregister.txt
cat archiv/vorfall-H-26.txt
```

Fiktive Unterlagen bestätigen Morgans Tod vor vier Tagen. Der Bericht ist unabhängig von der Namensauflösung bereitgestellt. Namenszuordnung, IP-Adresse und Signatur authentifizieren keine Person. Der CHECK bestätigt den technischen Endzustand, nicht die tatsächliche Durchführung der einzelnen Befehle oder das Lesen der Akten.
