# Ein Dienst für die Nachtstation

Der Empfänger von Leitung Zwei ist kein HTTP-Server. Er bleibt unverändert. Wir richten einen separaten Prüfdienst ein, den wir gefahrlos verändern können.

## Einen HTTP-Dienst starten

Bleibe im vorbereiteten Teilnehmerterminal (Tab 1, Prompt telegrafist). Öffne keinen weiteren Tab: Er startet möglicherweise in der Root-Umgebung außerhalb des Übungsnetzes. Server, ss und curl nutzen dasselbe Terminal. Mit hafen-curl kannst du später aus dem anderen Netzwerkkontext testen.

Wechsle ins Arbeitsverzeichnis und schau dir zunächst die vorbereitete Datei an:

`cd ~/nachtstation`{{exec}}

`cat pruefdienst/status.txt`{{exec}}

HTTP ist ein Protokoll, mit dem beispielsweise ein Client Dateien von einem Webserver abrufen kann. Python bringt einen kleinen HTTP-Server für Testzwecke bereits mit. Dieser Server ist nicht für den produktiven Einsatz gedacht.

`python3 -u -m http.server 4280 --bind 127.0.0.1 --directory pruefdienst > pruefdienst.log 2>&1 &`{{exec}}

| Bestandteil | Bedeutung |
|---|---|
| python3 -u -m http.server | Startet das mitgelieferte HTTP-Server-Modul. -u schreibt Ausgaben sofort ins Log. |
| 4280 | Legt den TCP-Port fest. |
| --bind 127.0.0.1 | Bindet den Listener an die lokale Loopback-Adresse. |
| --directory pruefdienst | Legt das vorbereitete Verzeichnis für die Dateien des Prüfdienstes fest. |
| > pruefdienst.log 2>&1 | Leitet normale Ausgaben und Fehlermeldungen in die Logdatei außerhalb des bereitgestellten Verzeichnisses um. |
| & | Startet den Prozess im Hintergrund, sodass dein Terminal weiter benutzbar bleibt. |

Die **Bind-Adresse** legt hier fest, für welche lokalen Zieladressen der TCP-Dienst Verbindungen annimmt. Sie ist keine Adresse eines bestimmten Clients.

Es erscheint eine Jobnummer in eckigen Klammern und eine Prozessnummer. Der Prompt bleibt frei. Die Startmeldung und weitere Serverausgaben stehen nun in der Logdatei.

`cat pruefdienst.log`{{exec}}

Erwartet: Serving HTTP on 127.0.0.1 port 4280. Ist die Logdatei noch leer, warte kurz und lies sie erneut. Bei Address already in use prüfe mit ss, ob ein alter Prüfdienst noch läuft.

Mit `jobs` kannst du deine Hintergrundjobs anzeigen. Der laufende eigene HTTP-Server wird mit seiner Jobnummer als Running angezeigt. Das Pluszeichen kennzeichnet den aktuellen Job.

Wenn du den Prüfdienst später beenden sollst, prüfe zuerst mit jobs, ob genau dein HTTP-Server mit Port 4280 der einzige laufende Job ist. Beende ihn dann mit `kill %+`. Das beendet den aktuellen Hintergrundjob. Falls mehrere Jobs vorhanden sind, verwende stattdessen kill %NUMMER mit der tatsächlich angezeigten Jobnummer des eigenen Servers. Schicke keine Signale an Leitung Zwei oder andere Prozesse.

Kontrolliere nach dem Beenden mit ss, dass der Port frei ist. Wiederhole die Anzeige kurz darauf, falls der Prozess gerade herunterfährt.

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

Die Anfrage erscheint im Serverlog. Mit cat pruefdienst.log kannst du sie bei Bedarf ansehen. Der Prüfdienst soll vorerst weiterlaufen; das Terminal bleibt für deine Eingaben frei.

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
