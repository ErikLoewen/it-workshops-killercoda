# Die Verbindung zum Hafen

> **Fortschritt:** Abschnitt 5 von 5 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

![Eine kleine Backstein-Relaisstation am menschenleeren Hafen bei Nacht.](./assets/0202-07-hafenrelais-im-nebel.webp)

Morgan meldet sich wieder. Neben der bereits geprüften Adresse besitzt das Hafenrelais eine zweite Prüfadresse. Du sollst den Weg dorthin und die Antwort im Verbindungsprotokoll festhalten. Eine weitere Adresse dient zum Vergleich.

## Deine Abschlussaufgabe

Untersuche zwei Adressen:

- **Prüfadresse:** `10.26.2.26`
- **Kontrolladresse:** `10.26.2.99`

Ermittle für beide Adressen die von Linux ausgewählte Route. Führe für beide einen Ping mit genau drei Anfragen aus. Die Kontrolladresse hilft dir zu beurteilen, ob eine vorhandene Route allein schon ausreicht, um eine Antwort zu erhalten.

Öffne die vorbereitete Datei `~/nachtstation/verbindungsprotokoll.txt`. Trage deine tatsächlichen Befunde in die sieben vorhandenen Felder ein.

| Feldname | Was trägst du ein? |
|---|---|
| Zieladresse | Die Prüfadresse |
| Ausgangsschnittstelle | Der Anschluss für die Prüfadresse (`dev`) |
| Naechster Hop | Die Gateway-Adresse für die Prüfadresse (`via`) |
| IPv4-Quelladresse | Die eigene IP für diesen Weg (`src`) |
| ICMP-Antwort | `ja`, wenn die Prüfadresse mindestens einmal antwortet, sonst `nein` |
| Kontrolladresse | Die Kontrolladresse |
| ICMP-Kontrollantwort | `ja`, wenn die Kontrolladresse mindestens einmal antwortet, sonst `nein` |

Lass die sieben Feldnamen unverändert. Schreibe jeweils genau einen Wert hinter den Doppelpunkt. Verwende IP-Adressen ohne `/24` oder anderes Präfix, Schnittstellennamen ohne Zusatz hinter `@` und bei den Antworten nur `ja` oder `nein`.

Du kannst einen beliebigen Texteditor und eine beliebige Reihenfolge der Felder verwenden. Belasse die Datei als normale UTF-8-Textdatei (maximal 32 KiB). Ändere nur das Protokoll, nicht die Netzwerkeinstellungen.

Lies die gespeicherte Datei zur Kontrolle und klicke dann auf **CHECK**. Ist etwas falsch, korrigiere den Befund.

## Hinweise

<details>
<summary>Hinweis 1 – Was muss ich herausfinden?</summary>

Erst den ausgewählten Weg zu jeder Adresse feststellen, danach prüfen, ob von ihr eine Echo-Antwort zurückkommt.

</details>

<details>
<summary>Hinweis 2 – Welche Werkzeuge helfen?</summary>

`ip route get` für den gewählten Weg, `ping` für die Antwort, `cat` und einen Editor wie `nano` für das Protokoll.

</details>

<details>
<summary>Hinweis 3 – Wo finde ich die Werte?</summary>

Lies bei der Route zur Prüfadresse die Werte hinter `via`, `dev` und `src` ab. Beim Ping bedeutet eine Zahl größer als null bei `received`, dass mindestens eine Echo-Antwort angekommen ist. Eine Fehlermeldung allein zählt nicht als Echo-Antwort.

</details>

<details>
<summary>Hinweis 4 – Fast vollständiger Arbeitsablauf</summary>

Lies das Protokoll. Ermittle zuerst den Weg zur Prüfadresse und teste sie mit den Ping-Optionen aus Schritt 4. Wiederhole beides für die Kontrolladresse. Trage die Befunde in die Datei ein, speichere sie und überprüfe den Inhalt.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
cd ~/nachtstation
cat verbindungsprotokoll.txt
ip route get 10.26.2.26
ping -n -c 3 -W 1 10.26.2.26
ip route get 10.26.2.99
ping -n -c 3 -W 1 10.26.2.99
nano verbindungsprotokoll.txt
```

Vergleiche deine Ergebnisse mit dieser erwarteten Fassung:

```text
Zieladresse: 10.26.2.26
Ausgangsschnittstelle: dach0
Naechster Hop: 10.26.1.1
IPv4-Quelladresse: 10.26.1.10
ICMP-Antwort: ja
Kontrolladresse: 10.26.2.99
ICMP-Kontrollantwort: nein
```

Die Prüfadresse sollte antworten, die Kontrolladresse nicht. Linux wählt trotzdem für beide Ziele den Weg über das Dachrelais.

Speichere in Nano mit Strg+O und Enter. Verlasse den Editor mit Strg+X.

```bash
cat verbindungsprotokoll.txt
```

Prüfe alle Angaben noch einmal und starte den CHECK. Entscheidend ist dein dokumentierter Befund, nicht deine genaue Befehlsreihenfolge.

</details>

## Eine letzte Frage

Linux zeigt für beide Ziele das gleiche Gateway an. Warum bedeutet das nicht, dass beide Adressen antworten? Erkläre den Unterschied zwischen Route und Antwort in eigenen Worten.
