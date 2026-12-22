Schritt 3/5  
████████████░░░░░░░░

# Der Prozess hinter dem Port

Welches Programm betreibt den Empfänger auf Port 4101?

Ein **Prozess** ist ein gerade ausgeführtes Programm. Linux weist ihm eine Kennnummer zu, die **PID**. Mehrere Prozesse können dasselbe Programm ausführen und dennoch unterschiedliche Aufgaben übernehmen.

![Ein laufender Prozess stellt einen Nachrichtendienst bereit und besitzt einen TCP-Listener, der auf mögliche Verbindungsanfragen wartet. Beispielport 9000.](./assets/0203-04-dienst-und-prozess.webp)

Der Port 9000 im Schaubild ist nur ein Beispiel, nicht der Port deiner aktuellen Aufgabe.

## Vom Skriptnamen zur PID

Der Archivdienst verwendet das Skript `archivdienst.py`. Suche zuerst den Prozess, der dieses Skript ausführt.

`ps aux`{{exec}}

`ps aux` zeigt eine allgemeine Übersicht der sichtbaren Prozesse, auch solcher ohne eigenes Terminal. Für deine Untersuchung brauchst du nur diese Spalten:

| Spalte | Bedeutung |
|---|---|
| `USER` | Benutzerkonto, unter dem der Prozess läuft |
| `PID` | Prozessnummer |
| `COMMAND` | Ausgeführter Befehl einschließlich Skriptname |

Die vorbereitete Prozessübersicht zeigt Befehlszeilen ungekürzt. In einem schmalen Terminal können sie über mehrere Bildschirmzeilen laufen. Der Benutzername `telegrafist` kann in `USER` verkürzt erscheinen.

Grenze die Übersicht auf den bekannten Skriptnamen ein:

```bash
ps aux | grep archivdienst.py
```

Das Zeichen `|` gibt die Ausgabe von `ps aux` an `grep` weiter. `grep` zeigt nur Zeilen, die den gesuchten Text enthalten.

Gekürzte Beispielausgabe; die übrigen Spalten sind hier ausgelassen:

```text
USER         PID  ... COMMAND
telegra+    1234  ... /usr/bin/python3 -I /var/lib/labforge-0203/programs/archivdienst.py
telegra+    1250  ... grep archivdienst.py
```

Die Kopfzeile dient hier zur Orientierung; die gefilterte Ausgabe zeigt sie nicht. **Die PIDs `1234` und `1250` sind Beispiele und variieren zwischen Sitzungen.**

Die Zeile mit Python und `archivdienst.py` gehört zum Dienst. Auch der Suchbefehl `grep archivdienst.py` kann erscheinen, weil sein eigener Befehl den Suchtext enthält. Ignoriere diese Zeile. Falls weitere Treffer erscheinen, wähle den Python-Prozess unter dem Teilnehmerkonto, nicht einen startenden `runuser`-Prozess.

## Von der PID zum Listener

Ergänze bei `ss` einen weiteren Buchstaben:

`ss -ltnp`{{exec}}

Die Option `-p` zeigt verfügbare Prozessinformationen an. Suche nach `pid=` mit der zuvor in `ps` abgelesenen Nummer.

Gekürzte Beispielausgabe mit derselben beispielhaften PID `1234`:

```text
State   Local Address:Port   Process
LISTEN  10.26.1.10:4101      users:(("python3",pid=1234,fd=3))
```

**Die PID ist das gemeinsame Identifikationsmerkmal zwischen `ps` und `ss`.** Dieselbe PID ordnet hier den Python-Prozess seinem Listener zu. Lies erst in dieser Zeile die lokale IPv4-Adresse und den Port ab. `fd` brauchst du heute nicht.

## Dein Auftrag

Suche den Python-Prozess für `archivdienst.py` und lies seine tatsächliche PID ab. Finde anhand derselben PID seinen TCP-Listener. Bestätige den bekannten Port 4101. Notiere gedanklich die fünf Angaben: Dienstskript, Protokoll, lokale IPv4-Adresse, Port, PID.

<details>
<summary>Hinweis 1 – Konzept</summary>

Beginne beim bekannten Skriptnamen. Verbinde danach Prozess und lauschenden Endpunkt über dieselbe PID.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

`ps aux` zeigt Prozesse, `grep` grenzt die Ausgabe ein. `ss -ltnp` zeigt TCP-Listener mit Prozessinformationen.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Lies die PID in der Python-Zeile mit `archivdienst.py`, nicht in der `grep`-Zeile. Suche genau diese Nummer hinter `pid=` bei `ss`.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ps aux | grep archivdienst.py
```

Lies die PID des Python-Prozesses ab und ignoriere den Suchbefehl. Zeige anschließend die Listener an:

```bash
ss -ltnp
```

Suche nach derselben PID. Erwarteter Befund:

```text
Dienst: archivdienst.py
Protokoll: tcp
Lokale IPv4-Adresse: 10.26.1.10
Port: 4101
PID: (deine ermittelte Nummer)
```

Übernimm die PID aus deiner Sitzung. Das vorbereitete Teilnehmerterminal zeigt die Dienste ohne Benutzerwechsel oder zusätzliche Rechte.
</details>

<details>
<summary>Optional: Details zu einer bekannten PID</summary>

```bash
ps -fp 1234
```

Ersetze die Beispielnummer `1234` durch deine tatsächliche PID. `-p` wählt diesen Prozess aus, `-f` zeigt eine ausführlichere Darstellung. Dort heißt die Befehlsspalte `CMD` statt `COMMAND`. Diese Detailabfrage ist für die Zuordnung nicht nötig.
</details>

**Erkläre:** Warum könnte die Angabe `python3` allein zu ungenau sein?

<details>
<summary>Selbstkontrolle</summary>

Mehrere verschiedene Dienste können mit Python laufen. Erst die konkrete Prozessnummer und das ausgeführte Dienstskript erlauben hier eine eindeutige Zuordnung.
</details>
