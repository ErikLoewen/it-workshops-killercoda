# Das Stationsregister

> **Fortschritt:** Abschnitt 5 von 5 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

Die Schichtübergabe ist korrigiert. Im offiziellen Stationsregister stehen allerdings noch die alten Angaben. Einige davon stimmen, andere nicht.

Zeit für eine letzte Kontrolle. Diesmal weißt du, wonach du suchen musst.

## Deine Abschlussaufgabe

Überprüfe sämtliche Angaben in `/home/telegrafist/nachtstation/stationsregister.txt` anhand des tatsächlichen Systemzustands. Korrigiere die falschen Werte; richtige Angaben dürfen stehen bleiben.

Die Datei enthält sechs Pflichtfelder:

- `Benutzername`: das Teilnehmerkonto, unter dem du arbeitest.
- `Hostname`: der aktuelle Rechnername.
- `Loopback-Schnittstelle`: die tatsächliche Loopback-Schnittstelle mit `127.0.0.1`.
- `Loopback-Adresse`: `127.0.0.1`.
- `Weitere Netzwerkschnittstelle`: eine andere, nicht als Loopback gekennzeichnete Schnittstelle mit einer IPv4-Adresse außerhalb des Loopback-Bereichs (`127.x.x.x`).
- `IPv4-Adresse dieser Schnittstelle`: eine solche IPv4-Adresse, die genau der gewählten Schnittstelle zugeordnet ist.

## Randbedingungen

- Verwende die realen Werte deiner Sitzung, nicht die Beispielwerte.
- IPv4-Adressen ohne den Teil hinter `/`; Schnittstellennamen ohne einen eventuellen Zusatz hinter `@`.
- Falls mehrere geeignete Schnittstellen oder Adressen vorhanden sind, ist jede passende Kombination gültig. Du musst nicht prüfen, ob sie von außen erreichbar ist.
- Lass jedes Pflichtfeld genau einmal als `Feldname: Wert` stehen. Der Feldname bleibt unverändert. Die Reihenfolge und der Editor sind frei.
- Das Register bleibt eine kurze, normale UTF-8-Textdatei (maximal 32 KiB).
- Verändere nur die Dokumentation, nicht die Netzwerkeinstellungen.

Lies anschließend das fertige Register zur Kontrolle und starte den **CHECK**. Ist etwas falsch, korrigiere den genannten Befund und prüfe erneut.

<details>
<summary>Hinweis 1 – Welche Informationen benötige ich?</summary>

Unterscheide Benutzeridentität, Rechneridentität und Netzwerkanschlüsse. Einige Werte können bereits stimmen. Vergleiche jedes Feld einzeln mit dem Ist-Zustand.

</details>

<details>
<summary>Hinweis 2 – Welche Werkzeuge helfen mir?</summary>

`whoami` zeigt den Benutzer, `hostname` den Rechnernamen und `ip address` die Schnittstellen und ihre Adressen. `cat` liest das Register, `nano` kann es bearbeiten.

</details>

<details>
<summary>Hinweis 3 – Wo finde ich die richtigen Werte?</summary>

Suche in `ip address` den Abschnitt mit der Loopback-Adresse `127.0.0.1`. Wähle anschließend einen anderen, nicht als `LOOPBACK` gekennzeichneten Abschnitt mit einer `inet`-Adresse außerhalb `127.x.x.x`. Übernimm die Adresse vor `/` und den Namen desselben Abschnitts.

</details>

<details>
<summary>Hinweis 4 – Fast vollständiger Arbeitsablauf</summary>

Lies das Register. Ermittle Benutzername, Hostname und Netzwerkadressen. Vergleiche alle sechs Felder. Öffne das Register, korrigiere die falschen Werte und speichere. Lies die Datei anschließend erneut und starte den CHECK.

</details>

<details>
<summary>Vollständige Musterlösung</summary>

```bash
cd ~/nachtstation
cat stationsregister.txt
whoami
hostname
ip address
nano stationsregister.txt
```

Übertrage die Ausgabe von `whoami` in das Feld `Benutzername` und die Ausgabe von `hostname` in `Hostname`. Suche im Loopback-Abschnitt `127.0.0.1` und trage den zugehörigen Schnittstellennamen und die Adresse ein. Wähle eine weitere Nicht-Loopback-Schnittstelle mit einer Nicht-Loopback-IPv4-Adresse und trage beide Werte in die letzten zwei Felder ein. Verwende nur die Werte aus deiner Sitzung.

In Nano: Strg+O, Enter, Strg+X.

```bash
cat stationsregister.txt
```

Vergleiche die gespeicherten Angaben mit den zuvor ermittelten Werten. Danach starte den CHECK. Die Lösung funktioniert, weil jede Angabe und insbesondere jede Interface-Adress-Zuordnung dem realen Systemzustand entspricht.

</details>
