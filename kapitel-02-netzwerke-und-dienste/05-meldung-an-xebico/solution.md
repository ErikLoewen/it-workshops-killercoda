# Musterlösung – 02.05

Interne Trainerreferenz; nicht in index.json verlinkt.

Voraussetzung: Nachtstation bereit, Teilnehmerkonto telegrafist, Arbeitsverzeichnis ~/nachtstation. Die HTTP-Anwendung läuft im Hafenrelais-Namespace.

## 1. Gegenstelle

```bash
cat uebermittlungsauftrag.txt
ip route get 10.26.2.26
ping -n -c 3 -W 1 10.26.2.26
```

Erwartet: via 10.26.1.1 dev dach0 src 10.26.1.10, drei Echo-Antworten. Ping bestätigt ICMP, nicht eine bestimmte HTTP-Anwendung.

## 2. Request/Response

```bash
curl --max-time 3 http://10.26.2.26:4282/status
curl -v --max-time 3 http://10.26.2.26:4282/status
curl -i --max-time 3 http://10.26.2.26:4282/status
```

GET /status HTTP/1.1, Host- und weitere Request-Header, kein Request-Body; Response HTTP/1.1 200 OK, Content-Type text/plain; charset=utf-8, Body XEBICO // LEITUNG BEREIT. -v diagnostiziert beide Richtungen; -i zeigt Antwort-Header und Body.

## 3. Kontrollierte Fehler

```bash
curl -i --max-time 3 http://10.26.2.26:4283/status
curl -i --max-time 3 http://10.26.2.26:4282/archiv
curl -i --max-time 3 http://10.26.2.26:4282/probe
```

Erster Aufruf: TCP-Verbindungsfehler (curl 7 im Lab), kein HTTP-Status. Zweiter Aufruf: 404. Dritter Aufruf: 405 mit Allow: POST. Eine empfangene 4xx-Antwort zeigt, dass die HTTP-Anwendung geantwortet hat. curl behandelt 4xx standardmäßig nicht als Übertragungsfehler.

## 4. POST, Content-Type, Body

```bash
curl -i --max-time 3 -d 'PRUEFMELDUNG' http://10.26.2.26:4282/probe
curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'PRUEFMELDUNG' http://10.26.2.26:4282/probe
curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'TEST' http://10.26.2.26:4282/probe
curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'PRUEFMELDUNG' http://10.26.2.26:4282/probe
```

Erwartet: 415, 200 mit XEBICO // PRUEFMELDUNG EMPFANGEN, 400, erneut 200. -d verwendet bei HTTP normalerweise POST und ohne eigenen Header application/x-www-form-urlencoded. -H setzt Content-Type. Header beschreibt Datenformat, Body enthält Daten.

## 5. Challenge

```bash
curl -i --max-time 3 http://10.26.2.26:4282/auftrag
curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'NACHTSTATION EMPFAENGT.' http://10.26.2.26:4282/meldung
```

Die erste Antwort enthält den Übermittlungsauftrag. Anschließend HTTP 200 mit dem Body:

```text
NACHTSTATION // MORGAN

MELDUNG EMPFANGEN.

BITTE BLEIBEN SIE AUF DER LEITUNG.
```

CHECK muss unmittelbar und wiederholt bestehen. Gleichwertige Anfragen sind zulässig (lange Optionsnamen, vertauschte Optionsreihenfolge, explizites POST, ggf. ein abschließender Zeilenumbruch). Die Anwendung prüft Methode, exakten Ressourcenpfad, Content-Type und Nachrichteninhalt. Keine vorgeschriebene Befehlsform oder Reihenfolge zwischen den beiden erfolgreichen Nachweisen. Der Teilnehmer soll beide Antworten ausdrücklich beurteilen.

## Diagnose und Wiederherstellung

Keine Änderungen an Empfänger, Netzwerk oder Xebico-Server durch Teilnehmer. Bei curl-Fehler zuerst Zieladresse/Port und Route prüfen, bei 404 Pfad, bei 405 Allow, bei 415 Content-Type, bei 400 Body. Bei dauerhaft nicht erreichbarem vorbereitetem Dienst frische Sitzung bzw. Kursleitung. Keine Flag, keine Abgabe einer Datei.

Der CHECK bestätigt ausschließlich, dass die Anwendung aus der Nachtstation den Auftrag erfolgreich verarbeitet und die Meldung angenommen hat. Er beweist weder, dass der Teilnehmer die Antworten gelesen hat, noch unabhängige Bearbeitung oder Verständnis. Ein späterer Fehlversuch entwertet eine bereits angenommene Meldung nicht.
