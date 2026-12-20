# Kapitel 02 – Workshop 02.03: Wer lauscht auf Leitung Zwei?

- **Paketversion:** v1.0-rc3
- **Laufzeitversion:** v1.0-rc1
- **Abnahme:** Praktische Killercoda-Abnahme und Teilnehmerpilot ausstehend; keine Produktionsfreigabe.

Sieben Illustrationen sind integriert. Die Bildrevisionen haben den technischen
Stand nicht verändert. Die [kapitelweite Versionsübersicht](../README.md#versionsübersicht-und-abnahmestatus)
trennt Paketstand, Laufzeitstand und Abnahme.

Szenarioordner: kapitel-02-netzwerke-und-dienste/03-wer-lauscht-auf-leitung-zwei/.

Das Paket enthält den eigenständigen Teilnehmerpfad, reale TCP-/UDP-Dienstprogramme (in setup.sh eingebettet), isoliertes Netz, CHECK, Musterlösung, Trainerleitfaden, Testplan und lokale Prüfroutine. Der Text ist ohne Bilder vollständig. illustrations.md dokumentiert die Bildintegration.

Vor dem echten Test ./validate-package.sh ausführen. Setup ausschließlich in einer wegwerfbaren Killercoda-Ubuntu-VM ausführen, nie auf einem persönlichen oder produktiven Rechner. Nicht als Skript in einer vorhandenen Sitzung anderer Workshops starten.

Auf Benutzerauftrag als drittes Szenario in die Kapitelstruktur eingebunden.
Bei dieser Integration blieben Kapitel 01 und 02.01/02.02 unverändert.
Die reale FREE-Abnahme nach Testplan steht aus. Die Einbindung ist keine
praktische Produktionsfreigabe.

Projektdateien 00–10 und README wurden vor Implementierung gelesen; Story Bible v1.1 erlaubt den lokalen Listenerbefund. Die Wiederaufnahme von 127.0.0.1 ist der ausgearbeitete v0.2-Entwurf, kein Nachweis zur Herkunft Morgans. Das Dienstregister und alle Telegraphenmeldungen sind fiktionale Arbeitsanlässe; die Socket- und Prozessbefunde sind real.

Siehe TEST-RESULTS.md für tatsächliche Tests und Einschränkungen.
