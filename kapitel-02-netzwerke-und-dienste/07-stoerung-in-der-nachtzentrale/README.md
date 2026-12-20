# Kapitel 02 – Workshop 02.07: Störung in der Nachtzentrale

- **Paketversion:** v1.0-rc3
- **Laufzeitversion:** v1.0-rc1
- **Abnahme:** Praktische Killercoda-Abnahme und Teilnehmerpilot ausstehend; keine Produktionsfreigabe.

Sieben Illustrationen sind integriert. Die [kapitelweite Versionsübersicht](../README.md#versionsübersicht-und-abnahmestatus)
trennt Paketstand, Laufzeitstand und Abnahme.

Szenarioordner: kapitel-02-netzwerke-und-dienste/07-stoerung-in-der-nachtzentrale/.

Der Workshop vertieft die Dienst- und Netzwerkdiagnose mit zwei getrennten Fällen: Ein Prüfdienst startet wegen eines ungültigen Ports nicht. Die Nachtzentrale läuft dagegen, leitet HTTP-Anfragen jedoch an einen falschen Zielport weiter. Der Teilnehmer repariert beide im vorgesehenen Terminal; CHECK prüft die eigenständige Challenge anhand des tatsächlichen Endzustands.

RC2 korrigiert automatisch verlinkte HTTP-Ziele in den Teilnehmertexten. RC3 ergänzt sieben WEBP-Illustrationen und Lehrgrafiken. Setup, CHECK und Runtime-Versionsmarker bleiben unverändert auf RC1.

## Architektur und Nutzung

- Ubuntu, drei Netzwerk-Namespaces analog 02.06. Nachtstation 10.26.1.10, Dachrelais 10.26.1.1/10.26.2.1, Hafenrelais 10.26.2.20/10.26.2.26.
- DNS 10.26.2.20:53, HTTP-Gegenstelle 10.26.2.26:4282, Leitung Zwei 127.0.0.1:4272.
- Beide Namen bereits korrekt aufgelöst; Lab-Hosts, NSS und Resolver sind geschützt.
- Prüfdienst 127.0.0.1:4280, Nachtzentrale 127.0.0.1:4281, Kontrollport der Gegenstelle 4283 unbelegt.
- dienstctl ist ein Lab-Werkzeug für echte Prozesse, kein systemd-Ersatz. Keine allgemeinen sudo-Rechte und keine Host-Dienständerungen.
- Setup ausschließlich in einer frischen Wegwerf-Killercoda-VM starten. Background bereitet Dienste und Fehlerzustände vor; Foreground öffnet genau die vorgesehene Teilnehmer-Shell. Bei technischem Setupfehler oder falschem Terminalkontext frische Sitzung starten.
- Sieben lokal eingebundene WEBP-Bilder (vier Story-Illustrationen, drei Lehrgrafiken). Keine Flaggen, Watcher oder externen Lernziele.

## Qualität und Integration

`./validate-package.sh` führt lokale statische und unprivilegierte Tests aus. Diese ändern den Host-Resolver nicht und starten keinen privilegierten Namespace. `tests/live-check.sh --fresh-disposable-vm` ist für eine separate, frische Test-VM bestimmt, nicht den Entwicklungsrechner. Der vollständige praktische Plattformtest bleibt offen.

Auf Benutzerauftrag als neues Szenario 02.07 in die Kapitelstruktur eingebunden.
Die vorhandenen Workshops und Kapitel 01 bleiben unverändert.
Die Einbindung ist keine praktische Produktionsfreigabe.

Referenz: Projektdateien 00–10 und Repository main (gelesener Baum ee1128340543c233c560cd7c213dbae855b458ba), besonders AGENTS.md, skills 01–03 und 01.07, 02.01–06.
