# Den Eintrag berichtigen

> **Fortschritt:** Abschnitt 4 von 5 · `████████░░` · 80 %

Jetzt prüfen wir den Statusnamen aus dem Übertragungsvermerk. Der DNS-Server kennt ihn bereits.

## Zwei verschiedene Antworten

`dig @10.26.2.20 status.xebico.example A +short`{{exec}}

`getent hosts status.xebico.example`{{exec}}

Erwarteter Ausgangszustand:

| Abfrage | Ermittelte IP-Adresse |
|---|---|
| `dig` | `10.26.2.26` |
| `getent hosts` | `10.26.2.20` |

Warum?

`cat /etc/hosts`{{exec}}

In der Datei steht ein veralteter Eintrag für `status.xebico.example`. Linux verwendet in unserer Nachtstation zuerst die lokale Zuordnung. Erst wenn dort kein passender Treffer vorhanden ist, verwendet es DNS.

Die Reihenfolge der Namensquellen ist in `/etc/nsswitch.conf` hinterlegt. Der Name Service Switch (NSS) legt hier fest, welche Quelle Linux zuerst nutzt.

`grep '^hosts:' /etc/nsswitch.conf`{{exec}}

```text
hosts: files dns
```

`files` bedeutet lokale Dateien, `dns` bedeutet DNS. Andere Linux-Systeme können anders konfiguriert sein.

![Im Lab liefert dig den korrekten DNS-Eintrag 10.26.2.26, während getent hosts zuerst die lokale Zuordnung 10.26.2.20 findet.](./assets/0206-05-fehlerhafte-namensaufloesung.webp)

**Vorhersage:** Wird die HTTP-Anfrage unter dem Statusnamen jetzt funktionieren?

`curl -i --max-time 3 http://status.xebico.example:4282/status`{{exec}}

Die Verbindung schlägt fehl. Der Name wurde aufgelöst, aber auf die falsche IP-Adresse. Auf `10.26.2.20:4282` lauscht kein HTTP-Dienst. Du bekommst deshalb keine HTTP-Statuszeile. Der Dienst selbst funktionierte in Schritt 1.

## Dein Auftrag

Berichtige ausschließlich die lokale Zeile für `status.xebico.example`. Verwende die bereits per DNS ermittelte richtige Adresse. Lass alle anderen Einträge unverändert.

Bearbeite die Datei nur im vorbereiteten Terminal als `telegrafist`. Prüfe bei Unsicherheit mit `whoami`, ob du im Teilnehmerkonto bist. Arbeite nicht als `root`. Die Hosts-Datei in diesem Lab ist eine isolierte, vorbereitete Kopie; du brauchst kein `sudo`.

`nano /etc/hosts`{{exec}}

Speichere mit Strg+O, bestätige mit Enter und beende Nano mit Strg+X.

<details>
<summary>Hinweis 1 – Konzept</summary>

Die lokale Zuordnung muss mit dem richtigen DNS-Eintrag übereinstimmen.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende `nano` zur Korrektur. Prüfe mit `getent hosts`, danach mit `curl`.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Ändere die IP-Adresse vor `status.xebico.example` von `10.26.2.20` auf die per DNS ermittelte Adresse. Verwende anschließend die URL aus Schritt 1.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

Die korrigierte Zeile lautet:

```text
10.26.2.26 status.xebico.example
```

Prüfe:

```bash
getent hosts status.xebico.example
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Erwartet: `10.26.2.26` sowie HTTP 200 und `XEBICO // LEITUNG BEREIT`.

Auch das Entfernen ausschließlich der veralteten Zeile wäre möglich, weil der richtige DNS-Eintrag vorhanden ist.
</details>

<details>
<summary>Falls Nano die Datei nicht speichern kann</summary>

Bearbeite eine Kopie im Home-Verzeichnis und schreibe sie in die bereits eingebundene Lab-Datei zurück:

```bash
cp /etc/hosts ~/hosts-entwurf.txt
nano ~/hosts-entwurf.txt
cat ~/hosts-entwurf.txt
```

Kontrolliere die Kopie sorgfältig und übertrage sie mit:

```bash
cat ~/hosts-entwurf.txt > /etc/hosts
```

Das Zeichen `>` ersetzt hier den Inhalt der vorbereiteten Lab-Datei. Nutze dies nur im bestätigten Teilnehmerkontext. Bei wiederholten Fehlern melde dich bei der Kursleitung.
</details>

**Kontrolliere:** Liefert `dig` nach deiner Änderung immer noch dieselbe IP-Adresse? Warum?

<details>
<summary>Selbstkontrolle</summary>

Ja. Du hast nur die lokale Datei geändert. Die DNS-Daten sind unverändert.
</details>

<details>
<summary>Freiwillig: Welchen DNS-Server benutzt Linux?</summary>

`cat /etc/resolv.conf`{{exec}}

Der Eintrag `nameserver 10.26.2.20` bezeichnet den voreingestellten DNS-Server des Labs. Bei `dig` mit `@` hast du den Server ausdrücklich selbst angegeben. Ändere diese Datei nicht.
</details>
