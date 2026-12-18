# Das Verzeichnis der Namen

DNS steht für Domain Name System. Es ist ein verteiltes, hierarchisch organisiertes System für Namensinformationen. Ein Client fragt einen DNS-Server nach einem Namen; je nach Aufbau beantwortet der Server die Frage aus eigenen Daten oder ermittelt sie über weitere Server. Ein A-Record ordnet einem Namen eine IPv4-Adresse zu.

In unserem abgeschlossenen Übungsnetz antwortet ein vorbereiteter lokaler DNS-Server auf 10.26.2.20:53. Er kennt die Lab-Namen und leitet keine Anfragen nach außen weiter.

## Eine DNS-Abfrage

Mit dig (Domain Information Groper) kannst du einen DNS-Server direkt befragen.

`dig @10.26.2.20 hafenrelais.example A`{{exec}}

| Bestandteil | Bedeutung |
|---|---|
| dig | DNS-Abfragewerkzeug |
| @10.26.2.20 | Zu befragender DNS-Server |
| hafenrelais.example | Gesuchter Name |
| A | IPv4-Adressdatensatz |

Suche in der Ausgabe nach ANSWER SECTION. Dort steht unter anderem:

```text
hafenrelais.example.  0  IN  A  10.26.2.20
```

Der Punkt am Ende kennzeichnet den vollständigen DNS-Namen; die Zahl ist die TTL, also die Gültigkeitsdauer für DNS-Caches in Sekunden. In diesem Lab ist sie 0. IN ist die DNS-Klasse Internet; A bezeichnet die IPv4-Adresse. Weitere Zeilen können abweichen.

Falls keine Antwort erscheint, prüfe Name und Serveradresse. NXDOMAIN bedeutet, dass der befragte DNS-Server den Namen als nicht vorhanden meldet. Ein Timeout bedeutet dagegen, dass keine rechtzeitige DNS-Antwort empfangen wurde.

Optional, wenn du den Unterschied zu einem unbekannten Namen sehen möchtest: Frage denselben lokalen DNS-Server nach unbekannt.example. Hier erwartest du NXDOMAIN, nicht einen HTTP-Verbindungsfehler.

## Dein Auftrag

Frage jetzt selbst den DNS-Server nach dem A-Record von status.xebico.example. Vergleiche die Antwort mit der Zieladresse aus dem Übergabeauftrag.

Mit +short kannst du die Ausgabe auf die Antwortdaten verkürzen. Verwende zunächst die ausführliche Abfrage; bei einer leeren Kurzantwort hilft die ausführliche Diagnose.

<details>
<summary>Hinweis 1 – Konzept</summary>

Du suchst die IPv4-Adresse, die der DNS-Server ausdrücklich für den Statusnamen gespeichert hat.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende dig mit der Serveradresse, dem Namen und A.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Ändere gegenüber dem ersten Beispiel ausschließlich den gesuchten Namen; optional ergänzt du +short.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dig @10.26.2.20 status.xebico.example A
dig @10.26.2.20 status.xebico.example A +short
```

Erwartet: 10.26.2.26. Der DNS-Server liefert die korrekte Adresse.
</details>

**Erkläre:** Warum beweist die DNS-Antwort noch nicht, dass die HTTP-Anwendung auf Port 4282 erreichbar ist?

<details>
<summary>Selbstkontrolle</summary>

DNS liefert hier eine Namenszuordnung. Ob unter der Adresse und dem Port tatsächlich die erwartete Anwendung antwortet, prüfst du mit einer passenden HTTP-Anfrage.
</details>
