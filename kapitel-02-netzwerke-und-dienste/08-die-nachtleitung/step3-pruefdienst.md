# Die unabhängige Kontrolle

> **Fortschritt:** Abschnitt 3 von 4 · `████████░░` · 75 %

Die direkte Gegenstelle antwortet jetzt auch über beide Namen. Der lokale Prüfdienst liefert aber weiterhin keine Statusantwort.

Du brauchst eine belastbare Vergleichsmöglichkeit, bevor du die Nachtzentrale untersuchst.

![Drei unabhängige Prüfungen: Dienstzustand, Listener und erwartete HTTP-Antwort.](./assets/0208-04-dienstvergleich.webp)

## Dein Auftrag

Finde heraus, warum der Prüfdienst nicht antwortet. Untersuche seinen Dienstzustand, die gespeicherte Konfiguration und den Listener. Entscheide auf Grundlage deiner Befunde, ob du etwas korrigieren musst oder der Dienst lediglich gestartet werden muss.

| Sollzustand | Wert |
|---|---|
| Dienst | `pruefdienst` |
| Konfiguration | `dienste/pruefdienst.conf` |
| Betriebsprotokoll | `protokolle/pruefdienst.log` |
| Lokale Adresse | `127.0.0.1` |
| TCP-Port | `4280` |
| Ressource | `/status` |
| Ergebnis | HTTP 200, `XEBICO // LEITUNG BEREIT` |

Lass den Dienst anschließend laufen. Leitung Zwei bleibt unangetastet.

<details>
<summary>Hinweis 1 – Denkansatz</summary>

Ein Dienst kann gestoppt sein, obwohl seine Datei bereits korrekt ist. Prüfe den Istzustand, bevor du eine Einstellung änderst.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`dienstctl`, `ss -ltnp`, `cat`, `tail -n 20` und `curl`. Die Wartungsanleitung enthält die Sollwerte.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Untersuche Status und Konfiguration. Prüfe die Datei mit `check-config`, starte den Dienst bei gültiger Datei und kontrolliere danach Listener und fachliche Antwort.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dienstctl pruefdienst status
ss -ltnp
tail -n 20 protokolle/pruefdienst.log
cat dienste/pruefdienst.conf
cat wartungsanleitung.txt
dienstctl pruefdienst check-config
```

Der Dienst ist kontrolliert gestoppt. Frühere Logmeldungen zeigen möglicherweise eine vorherige Störung; sie sind kein Beweis für seinen aktuellen Zustand. Die gespeicherten Werte stimmen bereits.

```bash
dienstctl pruefdienst start
dienstctl pruefdienst status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4280/status
```

Erwartet: aktiver Prozess, Listener `127.0.0.1:4280` und HTTP 200 mit `XEBICO // LEITUNG BEREIT`. Falls der Status weiterhin 502 liefert, prüfe die Namensauflösung aus dem vorherigen Schritt. Keine unnötige Konfigurationsänderung.
</details>

Der Prüfdienst ist dein Vergleichspunkt. Die Strecke funktioniert. Trotzdem bleibt die eigentliche Übertragung unvollständig.
