# Den Dienst wieder in Betrieb nehmen

> **Fortschritt:** Abschnitt 3 von 5 · `██████░░░░` · 60 %

Das kennst du noch vom Leuchtfeuer: sichern, gezielt korrigieren, prüfen und anwenden.

## Dein Auftrag

Repariere ausschließlich den fehlerhaften Wert des Prüfdienstes.

Erstelle zuerst eine Sicherung. Führe diesen Befehl für den ursprünglichen Zustand nur einmal aus:

`cp dienste/pruefdienst.conf dienste/pruefdienst.conf.bak`{{exec}}

Öffne anschließend die Konfiguration, ändere nur den ermittelten Wert von `UPSTREAM_PORT` und speichere. In Nano: Strg+O, Enter, Strg+X.

Lies die gespeicherte Datei erneut.

## Validieren und starten

`dienstctl pruefdienst check-config`{{exec}}

Das Lab-Werkzeug prüft die gespeicherte Datei. Es verändert die Konfiguration nicht und startet keinen Dienst. Bei einer Fehlermeldung korrigierst du zuerst die Datei.

Was erwartest du nach dieser erfolgreichen Prüfung: Lauscht der Dienst bereits?

`dienstctl pruefdienst start`{{exec}}

Dieser Befehl startet den tatsächlichen Prozess im Hintergrund. Du kannst im selben Terminal weiterarbeiten.

Überprüfe anschließend selbst den Status, den Listener und die HTTP-Antwort des Prüfdienstes. Nutze für die HTTP-Anfrage den bekannten Befehl `curl` im Terminal der Nachtstation:

- Adresse: `127.0.0.1`
- Port: `4280`
- Ressource: `/status`

Die Adresse ist nur innerhalb der Lernumgebung erreichbar. Öffne sie deshalb nicht im Browser.

<details>
<summary>Hinweis 1 – Sicherer Ablauf</summary>

Prüfe zuerst die Datei. Starte erst nach erfolgreicher Validierung und kontrolliere anschließend, ob der Dienst tatsächlich antwortet.

</details>
<details>
<summary>Hinweis 2 – Die bekannte Korrektur</summary>

Verwende `nano` und `cat` für die Datei. Der vorgesehene `UPSTREAM_PORT` steht in der Wartungsanleitung. Verwende `dienstctl` für Validierung, Start und Status.

</details>
<details>
<summary>Hinweis 3 – Laufzeitprüfung</summary>

Mit `ss -ltnp` kannst du PID und Listener sehen. Mit `curl -i --max-time 3` prüfst du die tatsächliche HTTP-Antwort.

</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
cp dienste/pruefdienst.conf dienste/pruefdienst.conf.bak
nano dienste/pruefdienst.conf
```

In Nano nur `UPSTREAM_PORT=abc` durch `UPSTREAM_PORT=4282` ersetzen. Mit Strg+O speichern, Enter bestätigen und mit Strg+X beenden. Wenn bereits eine Sicherung des ursprünglichen Zustands existiert, überschreibe sie nicht.

```bash
cat dienste/pruefdienst.conf
dienstctl pruefdienst check-config
dienstctl pruefdienst start
dienstctl pruefdienst status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4280/status
```

Der Prozess läuft, `127.0.0.1:4280` lauscht und die Statusantwort lautet HTTP 200 mit `XEBICO // LEITUNG BEREIT`.

</details>

Falls du dich beim Bearbeiten vertan hast, kannst du die zuvor gesicherte Datei mit `cp` zurückkopieren. Die Sicherung enthält den ursprünglichen Fehler; korrigiere ihn danach erneut.

## Erkenntnis

Eine gültige Datei startet keinen Dienst. Erst `start` verwendet ihre Einstellungen.

Muss eine laufende Anwendung eine neue Konfiguration übernehmen, kannst du sie mit `dienstctl NAME restart` kontrolliert neu starten. Das Werkzeug prüft die Datei zuerst; bei ungültiger Konfiguration lässt es einen noch laufenden Dienst unangetastet.

Optional: Mit `dienstctl pruefdienst stop` beendest du nur den Prüfdienst. Untersuche den Status und starte ihn danach wieder. Dies ist ein bewusst gestoppter Dienst, kein fehlgeschlagener Start.
