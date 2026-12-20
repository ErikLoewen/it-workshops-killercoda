# Kapitel 02 – Workshop 02.08: Die Nachtleitung

- **Paketversion:** v1.0-rc2
- **Laufzeitversion:** v1.0-rc1
- **Abnahme:** Praktische Killercoda-Abnahme und Teilnehmerpilot ausstehend; keine Produktionsfreigabe.

Neun Illustrationen sind integriert. Die [kapitelweite Versionsübersicht](../README.md#versionsübersicht-und-abnahmestatus)
trennt Paketstand, Laufzeitstand und Abnahme.

Szenarioordner: kapitel-02-netzwerke-und-dienste/08-die-nachtleitung/.

Abschlussmission auf Basis von 02.06 RC3 und 02.07 RC3. Drei verknüpfte Fehler: veralteter Hosts-Override für xebico.example, kontrolliert gestoppter Prüfdienst mit gültiger Konfiguration, laufende Nachtzentrale mit falschem Upstream-Port. Nach der Wiederherstellung wird der letzte Datensatz von der tatsächlichen HTTP-Gegenstelle über die reparierte Nachtzentrale abgerufen. Keine Flag, keine neuen Pflichtwerkzeuge, keine Watcher.

RC2 ergänzt neun freigegebene WEBP-Illustrationen. Die technische Implementierung und Runtime-Versionsmarker bleiben unverändert auf RC1.

## Architektur

- Ubuntu, drei isolierte Namespaces (lf0208-nacht/dach/hafen), keine Verbindung zum Host-Netz.
- Nachtstation 10.26.1.10/24; Dachrelais 10.26.1.1 + 10.26.2.1; Hafenrelais 10.26.2.20 + 10.26.2.26.
- DNS 10.26.2.20:53; HTTP 10.26.2.26:4282; Kontrollport 4283 unbelegt.
- Leitung Zwei 127.0.0.1:4272; Prüfdienst 127.0.0.1:4280; Nachtzentrale 127.0.0.1:4281.
- Root-geschützte NSS-/Resolver-Dateien; ausschließlich vorbereitete Hosts-Datei wie in 02.06 beschreibbar. Keine sudo-Rechte und keine Änderungen globaler Resolver oder Dienste.
- dienstctl verwaltet die zwei tatsächlichen Teilnehmerprozesse. Keine systemd-Voraussetzung. Anfragen auf explizit erlaubte Lab-Peers begrenzt; der Rest des Lab-Netzes ist isoliert.
- Setup ausschließlich in frischer Wegwerf-Killercoda-VM starten. Paketvorbereitung wie in 02.07: vorhandene Tools bevorzugen; falls fehlend, begrenzte Ubuntu-Paketbereitstellung vor der Lernsession. Keine externen Systeme für Lernaufgaben.
- Foreground wartet begrenzt auf Setup und öffnet die Teilnehmer-Shell. Bei technischem Setupfehler frische Sitzung; keine Root-Shell als Ausweichweg.

## Qualität und Integration

./validate-package.sh führt lokale statische und unprivilegierte Tests aus. tests/live-check.sh --fresh-disposable-vm ist ausschließlich für eine separate, frische Wegwerf-VM. Siehe TEST-RESULTS.md und test-plan.md.

Auf Benutzerauftrag als neues Szenario 02.08 und Finale in die Kapitelstruktur
eingebunden. Kapitel 01 und die Szenarien 02.01–07 bleiben unverändert.
Die Einbindung ist keine praktische Produktionsfreigabe.

Grundlagen: Projektdateien 00–10 und Story Bible v1.1; Repo main, AGENTS.md, Skills 01–03, 02.01–07 und 01.08; ZIP 02.07 RC3; offizielle Killercoda-Beispiele verification, foreground-background-scripts, ubuntu-simple (GitHub killercoda/scenario-examples). Quellenstand 19.12.2026.
