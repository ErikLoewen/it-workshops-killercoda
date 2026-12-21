# Das offene Fenster

> **Fortschritt:** Abschnitt 4 von 5 · `████████░░` · 80 %

Die Ursache ist gefunden. Jetzt vergleichst du zwei weitere Möglichkeiten, einen Dienst bereitzustellen. Verändere jeweils nur die Bind-Adresse, nicht den Port, die Dateien oder das Netz.

## Alle lokalen IPv4-Adressen

Bei einer Bindung an **0.0.0.0** lauscht der IPv4-Dienst an allen lokalen IPv4-Adressen seiner Netzwerkumgebung, also auch an Loopback und an `10.26.1.10`.

`0.0.0.0` ist in dieser Verwendung eine Wildcard-Bind-Adresse. Anfragen sendest du weiterhin an eine konkrete Zieladresse, nicht an `0.0.0.0`.

Beende zuerst deinen bisherigen Prüfdienst: Prüfe mit `jobs`, ob dein einzelner HTTP-Server auf Port `4280` der aktuelle Job ist. Führe dann `kill %+` aus. Kontrolliere mit `ss`, ob Port `4280` nicht mehr in der Liste der Listener auftaucht. Leitung Zwei auf Port `4272` bleibt erhalten.

Starte dann den Prüfdienst neu:

`python3 -u -m http.server 4280 --bind 0.0.0.0 --directory pruefdienst > pruefdienst.log 2>&1 &`{{exec}}

Lies mit `cat pruefdienst.log` die Startmeldung. Falls sie noch nicht da ist, warte kurz.

**Vorhersage:** Welche der drei Anfragen aus Schritt 3 werden jetzt antworten?

Überprüfe deine Vermutung mit `ss`, `curl` und `hafen-curl`. Verwende genau dieselben drei Client-Anfragen aus dem vorherigen Schritt.

<details>
<summary>Selbstkontrolle und Lösungsweg</summary>

```bash
ss -ltnp
curl --max-time 3 http://127.0.0.1:4280/status.txt
curl --max-time 3 http://10.26.1.10:4280/status.txt
hafen-curl http://10.26.1.10:4280/status.txt
```

Der Listener lautet `0.0.0.0:4280`. Im vorbereiteten Lab sollten jetzt alle drei Anfragen die Datei liefern. Außerhalb dieses Labs können Routing, Firewall oder andere Schutzmaßnahmen den Zugriff trotzdem verhindern.
</details>

## Nur die Adresse des Netzwerkanschlusses

Für die Freigabe soll der Dienst nicht an sämtlichen IPv4-Adressen lauschen, sondern gezielt an der Adresse der Netzwerkschnittstelle `dach0`.

Beende den bisherigen Server wieder wie zuvor mit `jobs` und `kill %+` (nur beim eigenen aktuellen Serverjob). Kontrolliere mit `ss`, dass Port `4280` frei ist. Starte anschließend einen neuen Server mit demselben Port und demselben Verzeichnis, aber mit einer Bindung nur an die IPv4-Adresse von `dach0`.

Ermittle die Adresse selbst, ergänze den fehlenden Parameter und führe den Befehl aus:

```bash
python3 -u -m http.server 4280 --bind ADRESSE --directory pruefdienst > pruefdienst.log 2>&1 &
```

Prüfe mit `cat pruefdienst.log`, ob der Dienst bereit ist. Prüfe den Listener und führe die drei Anfragen noch einmal aus.

<details>
<summary>Hinweis 1 – Konzept</summary>

Die Adresse des Servers, an die sich ein entfernter Client wendet, muss von der Bindung abgedeckt sein.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

Ermittle die eigene Adresse mit `ip address`, verwende sie hinter `--bind` und kontrolliere mit `ss` und den bekannten Anfragen.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Die passende Adresse steht hinter `inet` bei `dach0`. Verwende sie ohne `/24`. Der Port bleibt `4280`.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

Nachdem der vorige Server beendet ist:

```bash
ip address
python3 -u -m http.server 4280 --bind 10.26.1.10 --directory pruefdienst > pruefdienst.log 2>&1 &
```

Kontrolliere die Startmeldung in `pruefdienst.log`, dann:

```bash
ss -ltnp
curl --max-time 3 http://127.0.0.1:4280/status.txt
curl --max-time 3 http://10.26.1.10:4280/status.txt
hafen-curl http://10.26.1.10:4280/status.txt
```

Der Listener lautet `10.26.1.10:4280`. Loopback liefert keine Antwort des Dienstes, die beiden Anfragen an `10.26.1.10` dagegen schon.
</details>

## Vergleiche die Ergebnisse

<details>
<summary>Erwartete Beobachtungen zur Selbstkontrolle</summary>

| IPv4-Bind-Adresse | Lokaler Zugriff auf 127.0.0.1 | Lokaler Zugriff auf 10.26.1.10 | Hafenrelais an 10.26.1.10 |
|---|---|---|---|
| `127.0.0.1` | ja | nein | nein |
| `0.0.0.0` | ja | ja | ja |
| `10.26.1.10` | nein | ja | ja |

Die Tabelle gilt für den vorbereiteten IPv4-Netzweg und die verwendeten Ports. Eine Bindung an `10.26.1.10` erlaubt auch einem lokalen Client den Zugriff an genau diese Adresse. Eine konkrete Bind-Adresse ist keine Liste zugelassener Clients und ersetzt keine Firewall.

![Vergleich der drei IPv4-Bind-Adressen: Loopback nur lokal, konkrete Netzwerkadresse lokal und vom Hafenrelais, Wildcard über alle drei Prüfwege erreichbar.](./assets/0204-05-bind-adressen.webp)

</details>

**Erkläre:** Warum wäre `0.0.0.0` für den gezielt an `dach0` gebundenen Dienst eine unnötig breite Wahl?

![Vier Aspekte der Dienstprüfung: laufender Prozess, TCP-Listener, Bind-Adresse und tatsächliche HTTP-Antwort.](./assets/0204-06-prozess-und-erreichbarkeit.webp)

Beende zum Schluss den Übungsdienst auf Port `4280` wie zuvor mit `jobs` und `kill %+` (nur beim eigenen aktuellen Serverjob). Kontrolliere, dass dieser Listener verschwunden ist. Nun bist du bereit für die Abschlussaufgabe.
