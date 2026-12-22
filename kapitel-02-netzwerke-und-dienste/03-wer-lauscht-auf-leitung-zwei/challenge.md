Schritt 5/5  
████████████████████

# Wer lauscht auf Leitung Zwei?

![Aufgeschlagenes historisches Dienstregister neben einem Telegraphenapparat.](./assets/0203-06-dienstregister.webp)

Ein Blick ins Dienstregister könnte den Widerspruch aufklären.

## Dein Auftrag

### Teilaufgabe 1 – Den gesuchten Dienst finden

Lies `~/nachtstation/dienstregister.txt` und finde heraus, welches Dienstskript du untersuchen sollst.

Suche den laufenden Python-Prozess, der dieses Skript ausführt, und lies seine PID ab.

### Teilaufgabe 2 – Den Netzwerkendpunkt untersuchen

Finde den TCP-Listener, der zu diesem Prozess gehört. **Ordne Prozess und Listener über dieselbe PID zu.**

Ermittle das verwendete Protokoll, die lokale IPv4-Adresse und die Portnummer. Prüfe anschließend, ob für genau diesen lokalen Endpunkt aktuell eine aufgebaute TCP-Verbindung (`ESTAB`) besteht. Vergleiche dafür die vollständige lokale Adresse samt Port.

### Teilaufgabe 3 – Den Befund dokumentieren

Öffne anschließend `~/nachtstation/dienstprotokoll.txt`. Trage sechs Befunde in die vorbereiteten Felder ein:

| Feldname | Einzutragender Wert |
|---|---|
| Dienst | Dateiname des ausgeführten Dienstskripts, inklusive `.py` |
| Protokoll | `tcp` |
| Lokale IPv4-Adresse | Adresse des Listeners, ohne Port oder Präfix |
| Port | Portnummer des Listeners |
| PID | Zugehörige tatsächliche Prozessnummer |
| TCP-Verbindung (ESTAB) | `ja` oder `nein`, bezogen auf den ermittelten lokalen Endpunkt |

Jedes Feld muss genau einmal als `Feldname: Wert` vorhanden sein. Belasse die Feldnamen unverändert; Reihenfolge und Editor sind frei. Die Datei bleibt eine normale UTF-8-Textdatei bis 32 KiB. Ändere nur das Dienstprotokoll, keine Programme oder Netzwerkeinstellungen.

Lies das gespeicherte Protokoll zur Kontrolle und klicke auf **CHECK**. Bei einer falschen Angabe kannst du den Befund korrigieren und erneut prüfen.

<details>
<summary>Hinweis 1 – Konzept</summary>

Gehe vom Skriptnamen im Register zum laufenden Prozess. Dessen PID führt dich zum zugehörigen TCP-Listener. Prüfe danach, ob zusätzlich eine aufgebaute Verbindung existiert.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

`cat` liest das Register. `ps aux` zeigt Prozesse; mit `grep` kannst du nach dem Skriptnamen suchen. `ss -ltnp` zeigt Listener mit Prozessinformationen, `ss -tan` die TCP-Verbindungszustände.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Lies in der gefilterten Prozessliste die PID des Python-Prozesses ab. Ignoriere den Treffer des `grep`-Suchbefehls. Suche bei `ss -ltnp` nach genau dieser Nummer hinter `pid=`. Übertrage Adresse und Port aus derselben Listener-Zeile.
</details>

<details>
<summary>Hinweis 4 – Kontrolle</summary>

Vergleiche bei `ss -tan` die komplette lokale Adresse samt Port. Gibt es für diesen Endpunkt eine Zeile mit `ESTAB`? Übertrage `ja` oder `nein` in das Protokoll.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
cd ~/nachtstation
cat dienstregister.txt
```

Das Dienstregister nennt `leitung-zwei.py`. Suche den laufenden Prozess:

```bash
ps aux | grep leitung-zwei.py
```

Lies die PID der Zeile ab, die Python mit `leitung-zwei.py` unter dem Teilnehmerkonto ausführt. Ignoriere die Zeile des `grep`-Befehls und mögliche `runuser`-Treffer.

```bash
ss -ltnp
```

Suche nach derselben PID hinter `pid=`. Die übereinstimmende PID verbindet den Prozess mit seinem Listener. Lies aus genau dieser Zeile die lokale IPv4-Adresse und den Port ab. Die Option `-t` wählt TCP; trage als Protokoll `tcp` ein.

```bash
ss -tan
```

Prüfe, ob eine Zeile mit `ESTAB` für die ermittelte **lokale** IPv4-Adresse samt Port existiert. Eine Verbindung an einem anderen lokalen Endpunkt zählt nicht.

```bash
nano dienstprotokoll.txt
```

Erwarteter Befund im regulären Ausgangszustand:

```text
Dienst: leitung-zwei.py
Protokoll: tcp
Lokale IPv4-Adresse: 127.0.0.1
Port: 4272
PID: (tatsächliche Prozessnummer)
TCP-Verbindung (ESTAB): nein
```

Ersetze `(tatsächliche Prozessnummer)` durch die PID aus deiner eigenen Sitzung, ohne Klammern. Bestimme den Verbindungszustand anhand deiner tatsächlichen Ausgabe: mit passender `ESTAB`-Zeile `ja`, ohne passende Zeile `nein`.

Fülle in Nano die vorhandenen Felder aus. Speichere mit **Strg+O**, bestätige den Dateinamen `dienstprotokoll.txt` mit **Enter** und verlasse Nano mit **Strg+X**.

```bash
cat dienstprotokoll.txt
```

Vergleiche die gespeicherten Angaben mit deinen Befunden. Starte dann den CHECK. Dieser prüft das Protokoll gegen den aktuellen Lab-Zustand, nicht deinen Editor oder deine Befehlsfolge.
</details>

**Erkläre:** Was beweist der Listener von Leitung Zwei? Was kannst du anhand dieses Befunds noch nicht über die Nachrichten oder Morgan feststellen?
