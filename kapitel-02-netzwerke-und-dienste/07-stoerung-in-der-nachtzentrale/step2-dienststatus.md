# Was meldet der Prüfdienst?

> **Fortschritt:** Abschnitt 2 von 5 · `████░░░░░░` · 40 %

Neben dem Hauptgerät steht ein kleiner Prüfdienst. Auch er reagiert nicht. An ihm kannst du den Wartungsablauf nachvollziehen, bevor du an der Nachtzentrale arbeitest.

![Historisches Prüfgerät mit Wartungsunterlagen neben der Telegraphenausrüstung.](./assets/0207-03-pruefdienst.webp)

## Dienststatus untersuchen

Die Nachtstation besitzt ein kleines Lab-Werkzeug namens **dienstctl**. Es verwaltet die beiden lokalen Übungsdienste. Es ist keine echte systemd-Verwaltung und kann keine Host-Dienste steuern.

`dienstctl pruefdienst status`{{exec}}

- **Prozess:** Ist der zugehörige Prozess wirklich aktiv?
- **Letzter Startversuch:** War er erfolgreich oder ist der Prozess mit einem Fehler ausgestiegen?
- Eine PID ist die tatsächliche Prozessnummer, nicht der Name des Dienstes.

Der Prüfdienst wird hier als nicht aktiv angezeigt. Der vorherige Start ist fehlgeschlagen.

![Beispiele: Ein gestoppter Dienst hat weder aktiven Prozess noch Listener oder Antwort. Ein laufender, gestörter Dienst liefert eine HTTP-Fehlerantwort. Ein funktionierender Dienst liefert die erwartete Antwort.](./assets/0207-04-dienstdiagnose.webp)

*Die Grafik zeigt Beispiele, keine vollständige Einteilung aller Störungen. Auch ein fehlgeschlagener Start wie beim Prüfdienst führt zu fehlendem Prozess und Listener. Das Betriebsprotokoll hilft, ihn von einem bewusst gestoppten Dienst zu unterscheiden.*

Überprüfe nun selbst mit `ss`, ob ein TCP-Listener auf `127.0.0.1:4280` vorhanden ist. Port `4272` gehört weiterhin zu Leitung Zwei und bleibt unangetastet.

## Das Betriebsprotokoll lesen

Ein Betriebsprotokoll, auch Log genannt, enthält aufgezeichnete Ereignisse eines Programms. Neu ist der Befehl `tail`:

`tail -n 20 protokolle/pruefdienst.log`{{exec}}

`tail` zeigt das Ende einer Datei; mit `-n 20` begrenzt du die Ausgabe auf die letzten 20 Zeilen. Du siehst damit die tatsächliche Fehlermeldung des früheren Startversuchs. Wenn die Datei nicht gefunden wird, prüfe zuerst deinen Pfad.

## Dein Auftrag

Finde den Konfigurationsschlüssel, der den Start verhindert. Lies die Wartungsanleitung, um herauszufinden, welcher Wert vorgesehen ist.

<details>
<summary>Hinweis 1 – Wo liegt der Fehler?</summary>

Es gibt keinen Listener für den Prüfdienst. Suche nach einer Fehlermeldung zum Start, nicht nach einem HTTP-Statuscode.

</details>
<details>
<summary>Hinweis 2 – Welche Befehle helfen?</summary>

`ss -ltnp` zeigt die Listener. `cat` liest die Wartungsanleitung oder eine Konfigurationsdatei.

</details>
<details>
<summary>Hinweis 3 – Welche Dateien?</summary>

Lies `wartungsanleitung.txt` und `dienste/pruefdienst.conf`. Vergleiche die Einstellung `UPSTREAM_PORT` mit dem Protokoll.

</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dienstctl pruefdienst status
ss -ltnp
tail -n 20 protokolle/pruefdienst.log
cat wartungsanleitung.txt
cat dienste/pruefdienst.conf
```

Es gibt keinen Listener auf `4280`. Der Eintrag `UPSTREAM_PORT=abc` verhindert den Start, denn der Zielport muss eine Zahl sein. Die Wartungsanleitung nennt den vorgesehenen Port `4282`.

Ein bewusst gestoppter Dienst hat ebenfalls keinen laufenden Prozess. Hier zeigt das tatsächliche Protokoll jedoch, dass der Start fehlgeschlagen ist.

</details>
