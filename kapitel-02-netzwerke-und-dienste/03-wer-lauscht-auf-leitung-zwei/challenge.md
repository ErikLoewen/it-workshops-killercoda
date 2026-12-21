# Wer lauscht auf Leitung Zwei?

> **Fortschritt:** Abschnitt 5 von 5 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

![Aufgeschlagenes historisches Dienstregister neben einem Telegraphenapparat.](./assets/0203-06-dienstregister.webp)

Ein Blick ins Dienstregister könnte den Widerspruch aufklären.

## Dein Auftrag

Lies `~/nachtstation/dienstregister.txt`. Identifiziere den dort genannten Empfangsdienst anhand des tatsächlichen Prozess- und Netzwerkzustands. Überprüfe, ob er auf TCP-Verbindungen wartet, und ob für seinen lokalen Endpunkt aktuell eine aufgebaute TCP-Verbindung (ESTAB) vorliegt.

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

Du suchst nicht nur einen Port, sondern die Beziehung zwischen Empfangsdienst, Prozess und TCP-Listener. Prüfe danach, ob zusätzlich eine aufgebaute Verbindung existiert.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

`cat` für das Register, `ss -ltnp` für Listener und Prozessinformationen, `ps -fp` für das ausgeführte Programm und `ss -tan` für den Verbindungszustand.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Untersuche die PIDs der Listener mit `ps -fp`. Finde den Prozess mit dem im Register genannten Skriptnamen. Übertrage lokale IPv4-Adresse, Port und PID aus genau seiner Listener-Zeile.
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
ss -ltnp
```

Der Eintrag nennt `leitung-zwei.py`. Verwende `ps -fp` mit den tatsächlich ausgegebenen PIDs, bis du genau diesen Skriptnamen in `CMD` findest. Lies in der zugehörigen `ss`-Zeile Adresse und Port ab.

```bash
ss -tan
nano dienstprotokoll.txt
```

Erwartete Fassung (PID aus deiner Sitzung einsetzen):

```text
Dienst: leitung-zwei.py
Protokoll: tcp
Lokale IPv4-Adresse: 127.0.0.1
Port: 4272
PID: (tatsächliche Nummer)
TCP-Verbindung (ESTAB): nein
```

In Nano mit Strg+O und Enter speichern, mit Strg+X verlassen.

```bash
cat dienstprotokoll.txt
```

Vergleiche die gespeicherten Angaben mit deinen Befunden. Starte dann den CHECK. Dieser prüft das Protokoll gegen den aktuellen Lab-Zustand, nicht deinen Editor oder deine Befehlsfolge.
</details>

**Erkläre:** Was beweist der Listener von Leitung Zwei? Was kannst du anhand dieses Befunds noch nicht über die Nachrichten oder Morgan feststellen?
