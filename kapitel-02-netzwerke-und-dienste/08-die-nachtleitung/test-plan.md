# Testplan – 02.08 v1.0-rc2

## Lokal ausführbar (unprivilegiert)

./validate-package.sh – JSON, relative Referenzen, Bash-Syntax, Rechte, eingebettete Python-Quellen, Hint-Stufen, Spoiler, keine nackten HTTP-Links, Basisschutz; Parserfälle, echte lokale HTTP-/Lifecycle-Tests mit explizitem Loopback-Testseam, beobachtete TCP-Peer-Variation, gesicherte PID-Verwaltung, positive und negative CHECK-Logik. Keine Änderung an Host-Resolver, keine Netzwerkschnittstellen oder privilegierte Installation.

## Separater privilegierter Live-Test (nicht auf Arbeitsrechner)

Nur in einer frischen Wegwerf-Ubuntu-VM bzw. einer separaten Testumgebung:

```bash
./tests/live-check.sh --fresh-disposable-vm
```

Der Test prüft echten Namespace- und Mount-Kontext, Hosts-Bearbeitbarkeit und Schutz der übrigen Resolver-Dateien, DNS UDP/TCP, ICMP, echte geroutete HTTP-Verbindung, alle drei geplanten Startfehler, positive und negative Checks, alternative Reihenfolge, Korrektur ohne Restart, Stop/start-Alternative, DNS-Fallback durch Entfernen des Overrides, wiederholten CHECK, erneutes Setup ohne Reset des Fortschritts und unveränderte Host-Resolver/Host-Routen. Die Wegwerf-VM danach verwerfen.

| Testfall | Erwartung |
|---|---|
| Frischer Start | Drei Fehler deterministisch vorhanden; direkte IP und Statusname funktionieren |
| Früher CHECK | Fehlerhafte Namenszuordnung konkret genannt |
| Nur Probe gestartet | Prozess aktiv, 502 solange falscher Name |
| Hosts korrigiert | Beide Namen und Probe funktionieren; Nachtzentrale weiterhin 502 |
| Nur Hauptkonfig gespeichert | check-config erfolgreich; alte Konfiguration bleibt aktiv, CHECK scheitert |
| Neustart | Beide Dienste korrekt; vollständige Nachricht aus echter Gegenstelle |
| Prüfdienst danach stoppen | CHECK scheitert trotz funktionierender Nachtzentrale |
| Falsche gespeicherte Konfiguration | CHECK scheitert; ungültiger Restart lässt laufenden Prozess bestehen |
| DNS-Fallback | Entfernen nur des fehlerhaften Overrides erlaubt; CHECK besteht |
| Wiederholter CHECK | Keine Lösung hergestellt, keine Narrative ausgegeben |
| Zweites Setup | Bewahrt Endzustand, keine zweite Ressourceninstanz |
| Frische neue Sitzung | Wieder initiale Fehler, keine Altzustände |

## Killercoda-Plattformprüfung nach Integration

- FREE-Sitzung, frischer Start, Backend-Verfügbarkeit; vollständige Setup-Zeit messen.
- Foreground-Bereitschaft, Shell-Kontext, keine falschen Host-Terminals, Reconnect-Verhalten.
- Dropdowns, kopierbare Befehle und keine unerwünschten HTTP-Browser-Links.
- Jeden Teilnehmerpfad ohne Musterlösung und mit gestaffelten Hilfen testen; CHECK bewusst fehlschlagen lassen.
- Finale Nachricht ausschließlich durch echten Abruf beobachten; Check-Ausgabe enthält keine Spoiler.
- Neue Sitzung startet unabhängig; kein Projektbericht wird übertragen.
- Zeit inklusive Lesen und Fehlerkorrektur erfassen. Bei langsameren Teilnehmern Hilfen nutzen; Ziel 30 min plus Reserve.
- Neun integrierte Illustrationen: relative WEBP-Referenzen und reale Darstellung in Killercoda prüfen, insbesondere die fünf Bilder im Finale-Dropdown.

Die statischen und lokalen Tests ersetzen den Plattformlauf nicht.
