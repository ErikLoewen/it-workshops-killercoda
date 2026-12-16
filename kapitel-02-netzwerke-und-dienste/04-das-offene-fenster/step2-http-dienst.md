# Ein Dienst für die Nachtstation

Der Empfänger von Leitung Zwei ist kein HTTP-Server. Er bleibt unverändert. Wir richten einen separaten Prüfdienst ein, den wir gefahrlos verändern können.

## Einen HTTP-Dienst starten

Wechsle ins Arbeitsverzeichnis und schau dir zunächst die vorbereitete Datei an:

`cd ~/nachtstation`{{exec}}

`cat pruefdienst/status.txt`{{exec}}

HTTP ist ein Protokoll, mit dem beispielsweise ein Client Dateien von einem Webserver abrufen kann. Python bringt einen kleinen HTTP-Server für Testzwecke bereits mit. Dieser Server ist nicht für den produktiven Einsatz gedacht.

`python3 -m http.server 4280 --bind 127.0.0.1 --directory pruefdienst &`{{exec}}

| Bestandteil | Bedeutung |
|---|---|
| python3 -m http.server | Startet das mitgelieferte HTTP-Server-Modul. |
| 4280 | Legt den TCP-Port fest. |
| --bind 127.0.0.1 | Bindet den Listener an die lokale Loopback-Adresse. |
| --directory pruefdienst | Legt das vorbereitete Verzeichnis für die Dateien des Prüfdienstes fest. |
| & | Startet den Prozess im Hintergrund, sodass dein Terminal weiter benutzbar bleibt. |

Die **Bind-Adresse** legt hier fest, für welche lokalen Zieladressen der TCP-Dienst Verbindungen annimmt. Sie ist keine Adresse eines bestimmten Clients.

Es erscheint eine Jobnummer in eckigen Klammern und eine Prozessnummer. Warte auf die Ausgabe `Serving HTTP on ... port 4280`. Der Server läuft jetzt weiter, auch wenn du wieder Befehle eingeben kannst. Bei einer Fehlermeldung wie Address already in use prüfe zuerst mit ss, ob ein alter Prüfdienst noch läuft.

Mit `jobs` kannst du deine Hintergrundjobs anzeigen. Um den geübten Prüfdienst später zu beenden, holst du ihn mit `fg` zurück in den Vordergrund. Warte, bis der Serverbefehl wieder angezeigt wird, und drücke dann Strg+C. Das ist hier eindeutig, weil du jeweils nur einen eigenen Serverjob laufen lässt. Bei mehreren Jobs nutze jobs und fg %NUMMER mit der passenden Jobnummer. Beende keine fremden oder vorbereiteten Prozesse.

## Den Listener prüfen

`ss -ltnp`{{exec}}

Finde den neuen Listener. Gekürzte erwartete Ausgabe:

```text
State     Local Address:Port
LISTEN    127.0.0.1:4280
```

Die Prozessinformation in derselben Zeile verknüpft den Listener mit dem laufenden Python-Prozess.

## Eine tatsächliche Anfrage senden

Mit **curl** kannst du eine HTTP-Anfrage im Terminal senden. Du bekommst hier den Inhalt der angeforderten Datei angezeigt.

`curl --max-time 3 http://127.0.0.1:4280/status.txt`{{exec}}

- http:// kennzeichnet das Protokoll.
- 127.0.0.1 ist die Zieladresse.
- 4280 ist der Zielport.
- /status.txt ist die angeforderte Ressource.
- --max-time 3 begrenzt die Wartezeit der Anfrage auf drei Sekunden.

Erwartete Antwort:

```text
NACHTSTATION // PRUEFDIENST BEREIT
```

Möglicherweise erscheint zusätzlich eine Protokollzeile des Hintergrundservers. Das ist normal. Der Prüfdienst soll vorerst weiterlaufen.

## Dein Auftrag

Finde selbst die tatsächliche PID des neuen Listeners. Sende die Anfrage anschließend erneut, diesmal indem du die URL selbst eingibst. Vergleiche die empfangene Meldung mit dem Inhalt der vorbereiteten Datei.

<details>
<summary>Hinweis 1 – Konzept</summary>

Du musst den wartenden Endpunkt von der tatsächlich empfangenen Anwendungsantwort unterscheiden.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

ss -ltnp zeigt die Listener und die Prozessinformation. curl fragt die Datei ab. cat liest die Datei direkt.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Lies pid= in der Zeile von Port 4280. Verwende bei curl die bekannte Loopback-Adresse, den Port 4280 und den Pfad /status.txt.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ss -ltnp
cat pruefdienst/status.txt
curl --max-time 3 http://127.0.0.1:4280/status.txt
```

Die PID ist der tatsächliche Wert hinter pid= in der Zeile von 127.0.0.1:4280. Die lokale Datei und die HTTP-Antwort sollten denselben Inhalt besitzen. Falls die Prozessinformation fehlt, kontrolliere, ob du als telegrafist im Teilnehmerterminal arbeitest.
</details>

**Erkläre:** Warum ist die HTTP-Anfrage ein zusätzlicher Nachweis, obwohl ss bereits LISTEN angezeigt hat?

<details>
<summary>Selbstkontrolle</summary>

LISTEN zeigt einen wartenden TCP-Endpunkt. Die empfangene HTTP-Antwort bestätigt zusätzlich, dass die Anwendung für diese Zieladresse antwortet und die erwartete Datei liefert.
</details>
