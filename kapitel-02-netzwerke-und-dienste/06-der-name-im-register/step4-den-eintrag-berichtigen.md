# Den Eintrag berichtigen

Der Fehler ist eingegrenzt. Ändere jetzt nur die fehlerhafte lokale Zuordnung für status.xebico.example. Die zweite Zuordnung benötigst du anschließend für die Challenge.

Verwende die Adresse, die du selbst per DNS ermittelt hast.

## Die lokale Datei korrigieren

`nano /etc/hosts`{{exec}}

In diesem Lab ist nur die eingebundene Hosts-Datei für dich schreibbar. Auf einem üblichen Linux-System ist sie normalerweise administrativ geschützt. Verwende hier kein sudo.

Ändere die Adresse in der einen Zeile. Speichere mit Strg+O, bestätige mit Enter und beende Nano mit Strg+X.

<details>
<summary>Falls der Editor die eingebundene Datei nicht speichern kann</summary>

Manche Editoren versuchen, die Datei vollständig zu ersetzen. Bei einer einzeln eingebundenen Datei funktioniert das nicht. Bearbeite in diesem Fall eine Kopie und schreibe sie anschließend in die vorhandene Datei zurück:

```bash
cp /etc/hosts ~/hosts-entwurf.txt
nano ~/hosts-entwurf.txt
cat ~/hosts-entwurf.txt
```

Kontrolliere die Kopie sorgfältig und übertrage sie mit:

```bash
cat ~/hosts-entwurf.txt > /etc/hosts
```

Das Zeichen > ersetzt hier den Inhalt der vorbereiteten Lab-Datei. Nutze diesen Weg ausschließlich in der bestätigten Teilnehmer-Shell. Bei erneutem Fehler wende dich an die Kursleitung.
</details>

## Kontrolliere deine Änderung

Prüfe zunächst die lokale Namensauflösung und anschließend die HTTP-Anwendung unter demselben Namen. Frage zum Vergleich den DNS-Server nochmals ab.

<details>
<summary>Hinweis 1 – Konzept</summary>

Der Systemresolver soll die Adresse der richtigen Anwendung liefern. Danach prüfst du die tatsächliche HTTP-Antwort.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Nutze getent hosts, curl und dig.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Behalte Port 4282 und die Ressource /status bei. Verwende den Statusnamen anstelle der IP-Adresse.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

Die korrigierte Zeile lautet:

```text
10.26.2.26 status.xebico.example
```

```bash
getent hosts status.xebico.example
curl -i --max-time 3 http://status.xebico.example:4282/status
dig @10.26.2.20 status.xebico.example A +short
```

Getent und dig liefern die richtige Adresse. Curl zeigt HTTP 200 und XEBICO // LEITUNG BEREIT.

Auch das Entfernen der falschen lokalen Zeile ist eine gültige Alternative: Ohne lokalen Treffer greift die konfigurierte DNS-Auflösung. Die übrigen Einträge bleiben erhalten.
</details>

**Erkläre:** Warum hat die Korrektur getent verändert, nicht aber die DNS-Antwort?

<details>
<summary>Selbstkontrolle</summary>

Getent verwendet die lokale Datei als eine Quelle der Systemauflösung. Dig befragt dagegen den DNS-Server. Dessen Eintrag wurde nicht geändert.
</details>
