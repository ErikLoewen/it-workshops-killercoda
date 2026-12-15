# Musterlösung – 02.01: Das Rufzeichen der Nachtstation

Interne Trainerreferenz. Die sichtbaren Schritte enthalten dieselben Hilfen in aufklappbarer Form. Diese Datei wird nicht in `index.json` referenziert.

## 1. Orientierung und Vermutung

```bash
whoami
pwd
ls
cat dienstanweisung.txt
cat uebergabeprotokoll.txt
```

Soll: `telegrafist`, `/home/telegrafist/nachtstation`, drei Textdateien. Falls nötig, zuerst `cd ~/nachtstation` ausführen. Die Übergabe enthält den Benutzernamen als Rechnernamen und die Loopback-Adresse als Gegenstationsadresse. Vermutung: Die Identitäten werden verwechselt. Die zweite Aussage wird später überprüft.

## 2. Rechnername überprüfen

```bash
hostname
whoami
nano uebergabeprotokoll.txt
```

Ersetze ausschließlich `Rechnername: telegrafist` durch `Rechnername: ` gefolgt von der tatsächlichen Ausgabe von `hostname`. Gewöhnlich lautet der Name `nachtstation`; falls die Plattform die Änderung des Hostnamens nicht zulässt, bleibt ihr tatsächlicher Hostname maßgeblich.

Nano: Strg+O, Enter, Strg+X.

```bash
cat uebergabeprotokoll.txt
```

Selbst-Erklärung: Der gewöhnliche Benutzerwechsel ändert nicht automatisch den Hostnamen. Benutzerkonto und Rechnername sind verschiedene Eigenschaften.

## 3. Schnittstellen und IPv4 untersuchen

```bash
ip address
```

Zähle die nummerierten Schnittstellenabschnitte. Lies pro Abschnitt alle `inet`-Zeilen, nicht `inet6`. Beispiel: `inet 10.0.2.15/24` bedeutet die IPv4-Adresse `10.0.2.15` mit Präfixlänge 24. Schnittstellen können mehrere Adressen besitzen oder keine IPv4-Adresse haben. Ein Zusatz hinter `@` ist nicht Teil des für das Register verwendeten Schnittstellennamens. Ein zugewiesener Adresswert beweist keine externe Erreichbarkeit.

Selbst-Erklärung: Eine Adresse wird anhand des Abschnitts ihrem Interface zugeordnet. Die tatsächlichen Namen, Adressen und die Zahl der Schnittstellen sind laufzeitabhängig.

## 4. Loopback zuordnen und Übergabe berichtigen

```bash
ip address
nano uebergabeprotokoll.txt
```

Finde den als `LOOPBACK` gekennzeichneten Abschnitt mit `inet 127.0.0.1/8` (Präfix kann variieren). Üblicher Name: `lo`. Korrigiere `Adresse der Gegenstation: 127.0.0.1` zu `Lokale Loopback-Adresse: 127.0.0.1`. Den korrekten Rechnernamen belassen. Speichere und verlasse Nano.

```bash
cat uebergabeprotokoll.txt
```

Vorgesehener Inhalt (Hostname exemplarisch):

```text
NACHTSTATION - SCHICHTUEBERGABE

Rechnername: nachtstation

Lokale Loopback-Adresse: 127.0.0.1
```

Selbst-Erklärung: Ein Ziel im Loopback-Bereich bezeichnet die eigene lokale Netzwerkumgebung, keine direkte entfernte Station. Die Angabe beweist weder eine Verbindung noch die Herkunft einer Nachricht.

## 5. Selbstständige Challenge

```bash
cd ~/nachtstation
cat stationsregister.txt
whoami
hostname
ip address
nano stationsregister.txt
```

Prüfe alle sechs Felder. Wähle eine Nicht-Loopback-Schnittstelle mit einer zugehörigen Nicht-Loopback-IPv4-Adresse. Übertrage beide Werte aus demselben Abschnitt. Trage die IPv4-Adressen ohne Präfix und Schnittstellennamen ohne `@`-Zusatz ein. Belasse bereits korrekte Felder.

Beispiel für ein vollständiges Register, **keine feste Lösung für eine reale Sitzung**:

```text
NACHTSTATION - STATIONSREGISTER

Benutzername: telegrafist
Hostname: nachtstation

Loopback-Schnittstelle: lo
Loopback-Adresse: 127.0.0.1

Weitere Netzwerkschnittstelle: ens3
IPv4-Adresse dieser Schnittstelle: 10.0.2.15
```

Nano: Strg+O, Enter, Strg+X.

```bash
cat stationsregister.txt
```

Mit den beobachteten Werten vergleichen, dann Killercoda-CHECK starten. Bei Fehlern den genannten Eintrag erneut untersuchen und korrigieren. Keine Netzwerkeinstellungen ändern. Alle fachlich passenden Interface-Adress-Paare sind gültig; Reihenfolge und Editor sind frei.

Der CHECK vergleicht den realen Zustand mit dem Register, nicht die Befehlsfolge. Er prüft das geführte Übergabeprotokoll absichtlich nicht zusätzlich: Diese Lernhandlung ist im Lernweg enthalten, nicht Teil des technischen Endzustands. Offene Erklärungen und selbstständige Bearbeitung sind nicht automatisch nachweisbar.

## 6. Abschlussfragen

1. `hostname` zeigt den lokalen Rechnernamen.
2. `inet` markiert eine IPv4-Adresse im Abschnitt ihrer Schnittstelle.
3. Zwei Rechner mit `127.0.0.1` bezeichnen damit jeweils ihre eigene lokale Netzwerkumgebung. Es ist nicht automatisch dieselbe Gegenstation.

Erst im Finish erscheint die fiktionale Nachricht von Leitung Zwei. In diesem Lab wird keine Netzwerkkommunikation mit Xebico aufgebaut.
