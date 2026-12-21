# Die Freigabe

> **Fortschritt:** Abschnitt 5 von 5 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

Morgan wartet auf einen funktionierenden Prüfdienst, bevor die Nachtstation eine Meldung an Xebico sendet.

## Dein Auftrag

Richte selbstständig einen neuen HTTP-Dienst ein. Die Freigabe soll über die Netzwerkschnittstelle `dach0` möglich sein, nicht über die Loopback-Adresse oder eine Wildcard-Bindung.

| Anforderung | Vorgabe |
|---|---|
| TCP-Port | `4281` |
| Bereitgestelltes Verzeichnis | `~/nachtstation/freigabedienst` |
| Ressource | `status.txt` |
| IPv4-Bindung | ausschließlich die konkrete IPv4-Adresse von `dach0` |
| Anfragen an diese IPv4-Adresse | aus Nachtstation und Hafenrelais erfolgreich |
| Anfragen an `127.0.0.1` | keine TCP-Verbindung zum Freigabedienst |

Die Datei ist vorbereitet. Die erwartete Antwort lautet:

```text
NACHTSTATION // FREIGABE BEREIT
```

Lies zunächst die Datei. Wähle die Bind-Adresse selbst. Starte den Dienst mit dem neuen Port und dem vorgesehenen Verzeichnis als Hintergrundjob. Leite seine Ausgaben wie zuvor in eine separate Logdatei außerhalb des bereitgestellten Verzeichnisses um (`freigabedienst.log`). Prüfe den tatsächlichen Listener und sende die drei Anfragen aus den vorherigen Schritten mit den neuen Parametern. Die angeforderte Ressource muss die erwartete Meldung liefern.

Lass den Freigabedienst auf Port 4281 laufen und klicke auf **CHECK**. Die Prüfung kontrolliert die Socket-Bindung und echte Anfragen aus beiden Netzwerkbereichen. Ein fehlgeschlagener CHECK verändert deinen Dienst nicht; korrigiere den Befund und prüfe erneut.

Leitung Zwei, das Übungsnetz und andere Prozesse bleiben unverändert. Ändere die vorbereiteten Dateien nicht. Du kannst jeden fachlich passenden Lösungsweg innerhalb dieser Randbedingungen wählen.

<details>
<summary>Hinweis 1 – Konzept</summary>

Wähle die lokale Zieladresse so, dass die Anfrage an der Netzwerkadresse angenommen wird, nicht an Loopback. Du brauchst dazu keine Wildcard.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`ip address`, `cat`, `python3 -u -m http.server`, `ss -ltnp`, `curl` und `hafen-curl` helfen dir bei der Aufgabe.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Verwende das bekannte HTTP-Server-Modul mit Port `4281`, dem Verzeichnis `freigabedienst` und der konkreten IPv4-Adresse hinter `--bind`. Starte ihn wie zuvor mit Ausgabeumleitung in `freigabedienst.log` und `&` als Hintergrundjob.
</details>

<details>
<summary>Hinweis 4 – Kontrolle</summary>

Der Listener muss auf der IPv4-Adresse von `dach0` und Port `4281` stehen. Teste die URL mit dem neuen Port lokal und vom Hafenrelais und prüfe zusätzlich die Loopback-Adresse.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
cd ~/nachtstation
cat freigabedienst/status.txt
ip address
python3 -u -m http.server 4281 --bind 10.26.1.10 --directory freigabedienst > freigabedienst.log 2>&1 &
```

Kontrolliere die Startmeldung mit `cat freigabedienst.log`. Dann:

```bash
ss -ltnp
curl --max-time 3 http://10.26.1.10:4281/status.txt
hafen-curl http://10.26.1.10:4281/status.txt
curl --max-time 3 http://127.0.0.1:4281/status.txt
```

Der Listener steht auf `10.26.1.10:4281`, die ersten beiden Anfragen liefern `NACHTSTATION // FREIGABE BEREIT`. Die dritte Anfrage scheitert an der Loopback-Adresse. Lass den Dienst laufen und starte den CHECK. Der Prozess und die Datei allein wären noch kein Nachweis der korrekten Bindung.
</details>

**Eine letzte Frage:** Zwei andere Client-Programme könnten dieselbe Netzwerkadresse anfragen. Bedeutet die Bindung an `10.26.1.10`, dass nur das Hafenrelais Zugriff haben darf? Begründe deine Antwort.
