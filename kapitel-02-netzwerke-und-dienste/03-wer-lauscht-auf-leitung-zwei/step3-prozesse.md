# Der Prozess hinter dem Port

> **Fortschritt:** Abschnitt 3 von 5 · `██████░░░░` · 60 %

Welches Programm betreibt den Empfänger auf Port 4101?

Ein **Prozess** ist ein gerade ausgeführtes Programm. Linux weist ihm eine Kennnummer zu, die **PID**. Mehrere Prozesse können dasselbe Programm ausführen und dennoch unterschiedliche Aufgaben übernehmen.

![Ein laufender Prozess stellt einen Nachrichtendienst bereit und besitzt einen TCP-Listener, der auf mögliche Verbindungsanfragen wartet. Beispielport 9000.](./assets/0203-04-dienst-und-prozess.webp)

Der Port 9000 im Schaubild ist nur ein Beispiel, nicht der Port deiner aktuellen Aufgabe.

Ergänze bei `ss` einen weiteren Buchstaben:

`ss -ltnp`{{exec}}

Die Option `-p` zeigt verfügbare Prozessinformationen an. Suche in der Zeile von Port `4101` nach der Angabe `pid=`. Dahinter steht die tatsächliche Prozessnummer.

Eine solche Angabe könnte beispielsweise so aussehen: `users:(("python3",pid=1234,fd=3))`. Die Zahlen sind Beispiele. `fd` brauchst du heute nicht.

Der Befehl `ps` zeigt Prozessinformationen. Mit `-p` wählst du eine PID aus und mit `-f` erhältst du eine ausführlichere Darstellung. Beispiel: `ps -fp 1234`. Ersetze `1234` durch die PID, die du selbst gefunden hast.

Achte in der Ausgabe auf `CMD`: Dort steht der ausgeführte Befehl einschließlich des Dienstskripts. Ist der Dateiname im schmalen Terminal abgeschnitten, ergänze `-ww` für eine ungekürzte Darstellung, zum Beispiel `ps -ww -fp 1234` (mit deiner PID).

## Dein Auftrag

Ermittle PID und Skriptname für Port 4101. Führe die Prozessabfrage mit der echten PID aus. Notiere gedanklich die fünf folgenden Angaben: Dienstskript, Protokoll, lokale IPv4-Adresse, Port, PID.

<details>
<summary>Hinweis 1 – Konzept</summary>

Ordne den lauschenden Endpunkt genau dem Prozess zu, der ihn besitzt.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

`ss -ltnp` und `ps -fp` mit der tatsächlichen Prozessnummer.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Lies `pid=` in derselben Zeile wie Port `4101`. Untersuche diese Nummer mit `ps` und lies in `CMD` den Dateinamen des Dienstskripts ab.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ss -ltnp
```

Füge die gefundene Nummer hinter `ps -fp` ein und führe den Befehl aus. Erwartet:

```text
Dienst: archivdienst.py
Protokoll: tcp
Lokale IPv4-Adresse: 10.26.1.10
Port: 4101
PID: (deine ermittelte Nummer)
```

Die PID variiert zwischen Sitzungen. Falls die Prozessinformationen fehlen, stelle sicher, dass du als `telegrafist` im vorbereiteten Terminal arbeitest. Bei dauerhaft fehlenden Angaben melde dich bei der Kursleitung.
</details>

**Erkläre:** Warum könnte die Angabe `python3` allein zu ungenau sein?

<details>
<summary>Selbstkontrolle</summary>

Mehrere verschiedene Dienste können mit Python laufen. Erst die konkrete Prozessnummer und das ausgeführte Dienstskript erlauben hier eine eindeutige Zuordnung.
</details>
