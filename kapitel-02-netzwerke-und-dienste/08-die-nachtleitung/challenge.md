# Die Nachtleitung

> **Fortschritt:** Abschnitt 4 von 4 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

Die Anzeige am Prüfdienst steht wieder auf bereit. Die Nachtzentrale empfängt weiterhin keine vollständige Nachricht.

Der Vorfallbericht liegt neben dem Empfangsgerät. Du schiebst ihn zur Seite.

## Dein letzter Auftrag

Ermittle die verbleibende Störung und stelle den vollständigen Nachrichtenbetrieb wieder her. Wähle die passenden bekannten Werkzeuge selbst.

| Komponente | Sollzustand |
|---|---|
| Netzwerk | Ziel `10.26.2.26` über `10.26.1.1`, erreichbar |
| Namensauflösung | Beide Namen führen auf `10.26.2.26` |
| Leitung Zwei | TCP-Listener `127.0.0.1:4272` |
| Prüfdienst | Aktiv, `127.0.0.1:4280` mit Ressource `/status` liefert HTTP 200 |
| Nachtzentrale | Aktiv, `127.0.0.1:4281` mit Ressource `/status` liefert HTTP 200 |
| Statusinhalt | `XEBICO // LEITUNG BEREIT` |
| Nachrichtenabruf | Nachtzentrale ruft die vollständige Nachricht über die richtige Gegenstelle ab |

Untersuche Dienststatus, Listener, Betriebsprotokoll und Konfiguration. Sichere die Konfigurationsdatei vor einer Änderung, korrigiere nur begründet fehlerhafte Einstellungen, validiere sie und wende sie an. Kontrolliere anschließend den tatsächlichen Anwendungszustand.

Die Wartungsanleitung nennt die vorgeschriebenen Endpunkte und Dateipfade. Keine Veränderungen an Leitung Zwei, DNS-Server, Routing, Interface-Konfiguration oder Programmen. Die Lab-Hosts-Datei sowie die vorgesehenen Dienstkonfigurationen sind die einzigen zu korrigierenden Einstellungen.

Die letzte Nachricht selbst rufst du erst im Abschluss ab. Der CHECK prüft sie bereits ohne Ausgabe ihres Inhalts.

<details>
<summary>Hinweis 1 – Denkansatz</summary>

Ein erreichbarer Server und ein laufender lokaler Dienst garantieren keine erfolgreiche Weiterleitung. Vergleiche den tatsächlichen Verbindungsversuch mit dem vorgesehenen Ziel.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

Untersuche `dienstctl NAME status`, `ss -ltnp`, `curl` und `tail -n 20`. Nutze `cat`, `cp` und `nano` für den sicheren Konfigurationszyklus.
</details>

<details>
<summary>Hinweis 3 – Relevante Stellen</summary>

Vergleiche `protokolle/nachtzentrale.log` und `dienste/nachtzentrale.conf` mit `wartungsanleitung.txt`. Prüfe die direkte Gegenstelle und den funktionierenden Prüfdienst als Gegenprobe.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

Voraussetzung: Die Namensauflösung und der Prüfdienst sind bereits wiederhergestellt. Falls nicht, siehe die Lösungen in den vorherigen Schritten.

```bash
dienstctl nachtzentrale status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4281/status
tail -n 20 protokolle/nachtzentrale.log
cat dienste/nachtzentrale.conf
cat wartungsanleitung.txt
curl -i --max-time 3 http://xebico.example:4282/status
curl -i --max-time 3 http://127.0.0.1:4280/status
```

Die Nachtzentrale läuft und liefert HTTP 502. Ihr Verbindungsversuch richtet sich an Port `4283`. Der richtige Port `4282` funktioniert.

```bash
cp dienste/nachtzentrale.conf dienste/nachtzentrale.conf.bak
nano dienste/nachtzentrale.conf
```

Sichere die ursprüngliche Datei nur einmal. Ändere ausschließlich `UPSTREAM_PORT=4283` zu `UPSTREAM_PORT=4282`. Speichere und kontrolliere:

```bash
cat dienste/nachtzentrale.conf
dienstctl nachtzentrale check-config
dienstctl nachtzentrale restart
dienstctl nachtzentrale status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4281/status
curl -i --max-time 3 http://127.0.0.1:4280/status
```

Beide lokalen Dienste müssen HTTP 200 mit `XEBICO // LEITUNG BEREIT` liefern. Lass sie laufen und starte den CHECK.
</details>

**Eine letzte Frage:** Welcher Befund hat deine Diagnose am stärksten gestützt? Warum hätte ein bloßer Neustart mit der ursprünglichen Datei nicht geholfen?

Starte den CHECK. Falls er nicht besteht, untersuche den genannten Teilzustand und prüfe erneut. Die Prüfung kontrolliert den tatsächlichen Gesamtzustand, nicht deinen Editor oder deine Befehlsreihenfolge.
