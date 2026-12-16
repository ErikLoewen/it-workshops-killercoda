# Musterlösung – 02.02

Interne Trainerreferenz; nicht in index.json verlinkt. Die Adressen gehören zum isolierten Lab, keine Internetziele. Die öffentlich sichtbaren Hilfen sind gestaffelt.

## 1 – Subnetz

```bash
whoami
pwd
cat leitungsplan.txt
ip address
```

Benutzer telegrafist, Pfad /home/telegrafist/nachtstation. Schnittstelle dach0: 10.26.1.10/24 (Loopback getrennt). Nachtstation und Hafenrelais liegen in verschiedenen /24-Netzen, da sich der dritte Oktettwert unterscheidet.

## 2 – Routing

```bash
ip route
```

Direkt verbunden: 10.26.1.0/24 über dach0. Standardroute via 10.26.1.1, ebenfalls über dach0. Das Gateway liegt im direkt verbundenen Netz.

## 3 – Auswahl

```bash
ip route get 10.26.2.20
ip route get 10.26.1.1
```

Erwartet: erstes Ziel via 10.26.1.1 dev dach0 src 10.26.1.10; zweites Ziel dev dach0 src 10.26.1.10 ohne via. Route ist kein tatsächlicher Netzwerktest.

## 4 – Ping

```bash
ping -n -c 3 -W 1 10.26.1.1
ping -n -c 3 -W 1 10.26.2.20
```

Beide Ziele sollen Echo-Antworten liefern. Zeiten variieren. ICMP-Erfolg belegt nicht Anwendungsstatus oder Identität des Senders.

## 5 – Abschluss

```bash
cd ~/nachtstation
cat verbindungsprotokoll.txt
ip route get 10.26.2.26
ping -n -c 3 -W 1 10.26.2.26
ip route get 10.26.2.99
ping -n -c 3 -W 1 10.26.2.99
nano verbindungsprotokoll.txt
```

In vorgesehener Topologie ist das Protokoll:

```text
Zieladresse: 10.26.2.26
Ausgangsschnittstelle: dach0
Naechster Hop: 10.26.1.1
IPv4-Quelladresse: 10.26.1.10
ICMP-Antwort: ja
Kontrolladresse: 10.26.2.99
ICMP-Kontrollantwort: nein
```

Mit Strg+O, Enter speichern und Strg+X verlassen; anschließend cat verbindungsprotokoll.txt und CHECK. Beliebige Editoren und Feldreihenfolgen sind erlaubt. CHECK ermittelt die referenzierten Werte im tatsächlichen Netzwerk-Namespace und testet die Antwort erneut.

Das Kontrollziel ist in diesem Lab absichtlich nicht belegt; die gewählte Route ist dennoch vorhanden. Dies demonstriert, dass Erreichbarkeit getrennt vom Routing geprüft werden muss. In realen Netzen wäre ein nicht antwortendes Ziel auch bei anderen Ursachen möglich; aus der Echo-Antwort allein folgt keine menschliche Identität.
