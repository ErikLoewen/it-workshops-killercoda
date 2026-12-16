# Kapitel 02 – Workshop 02.04: Das offene Fenster

Version v1.0-rc2, Implementierungsentwurf ohne Illustrationen. Keine praktische Produktionsfreigabe.

Szenarioordner: kapitel-02-netzwerke-und-dienste/04-das-offene-fenster/.

Der Teilnehmer stellt einen echten Python-HTTP-Prüfdienst bereit, vergleicht drei IPv4-Bind-Adressen und prüft tatsächliche HTTP-Antworten aus Nachtstation und Hafenrelais. Die Challenge verlangt eine konkrete Bindung auf Port 4281. Das Lab verwendet dieselbe isolierte IPv4-Topologie wie 02.02 und 02.03. Der Empfänger leitung-zwei.py bleibt auf 127.0.0.1:4272 erhalten; die für 02.03 benötigten Archiv-/Stationsdienste werden hier nicht gestartet.

## Verwendung

- Lokal ./validate-package.sh ausführen. Die Unit-Tests enthalten kontrollierte CHECK-Fixtures, Eingabe- und Sicherheitsgrenztests sowie echte HTTP-Loopback-Anfragen. Sie setzen keine Root-Rechte oder Namespace-Erstellung voraus; keine echte geroutete Verbindung wird behauptet.
- Setup ausschließlich in einer **frischen, wegwerfbaren Killercoda-Ubuntu-VM** verwenden, nie auf einem persönlichen oder produktiven Rechner. Der Hintergrund-Setup erzeugt die Ressourcen und meldet seinen Status; ein separater kurzer Vordergrund-Launcher wartet darauf und wechselt erst danach in die Teilnehmer-Shell. Setup erfordert Root, erzeugt Lab-Namespaces, ein unprivilegiertes Konto und eine eng begrenzte sudo-Regel. Vorhandene fremde Ressourcen werden nicht überschrieben; bei Konflikten abbrechen.
- In einer realen FREE-Sitzung den vollständigen Testplan ausführen. Ein erneuter Setup-Aufruf mit gültiger Bereitschaft lässt bestehende Dienste erhalten. Bei einer beschädigten oder zu einem anderen Lab gehörenden Umgebung eine neue Sitzung starten. Eine neue Sitzung ist der vollständige Reset.
- Auf Benutzerauftrag als viertes Szenario in Kapitel 02 eingebunden. Die vorhandenen Workshops bleiben unverändert. Die praktische FREE-Abnahme steht aus; die Einbindung ist keine Produktionsfreigabe.

Die Bilder sind für RC2 lediglich in illustrations.md geplant. Der Teilnehmerpfad ist ohne sie vollständig. Der Paketvalidator erkennt sowohl den bildlosen RC2-Modus als auch die später vollständige Bildintegration (./assets/..., WebP, exakte 7 Bildreferenzen). Kein Platzhalterbild und keine nicht vorhandene Referenz.

`assets/.gitkeep` erhält das noch leere Bildverzeichnis bei Git-Checkouts.
Der Validator ignoriert ausschließlich diese Verwaltungsdatei bei der Bildprüfung.

Siehe TEST-RESULTS.md für tatsächliche Tests und Einschränkungen.
