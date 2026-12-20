# Kapitel 02 – Workshop 02.05: Meldung an Xebico

- **Paketversion:** v1.0-rc2
- **Laufzeitversion:** v1.0-rc2
- **Abnahme:** Praktische Killercoda-Abnahme und Teilnehmerpilot ausstehend; keine Produktionsfreigabe.

Acht Illustrationen sind integriert. Die [kapitelweite Versionsübersicht](../README.md#versionsübersicht-und-abnahmestatus)
trennt Paketstand, Laufzeitstand und Abnahme.

Szenarioordner: kapitel-02-netzwerke-und-dienste/05-meldung-an-xebico/.

Die Nachtstation ruft eine vorbereitete HTTP-Anwendung unter 10.26.2.26:4282 im Hafenrelais-Namespace auf. Die vier Endpunkte /status, /probe, /auftrag und /meldung vermitteln Request/Response, Methoden, Header, Body und Statuscodes. Die Anwendung protokolliert die fachlich erfolgreichen Challenge-Anfragen serverseitig unter einer anderen unprivilegierten UID; CHECK prüft den Nachweis, ohne selbst Anfragen zu senden.

## Verwendung

- Lokal ./validate-package.sh ausführen. Die Tests verwenden kontrollierte Fixtures und echte HTTP-Anfragen per curl an flüchtige Loopback-Ports. Vollständiges Namespace-Setup nur in einer frischen wegwerfbaren Killercoda-Ubuntu-VM ausführen, niemals auf einem privaten oder produktiven Rechner.
- setup.sh ist das Background-Skript, foreground.sh wartet auf den versionierten Bereitschaftsstatus und startet die Shell des Kontos telegrafist im Stations-Namespace.
- Kein allgemeiner sudo-Zugriff, kein privilegierter Teilnehmer-Helper, keine externen Übungsziele. Python-Standardbibliothek und curl; fehlende Systemwerkzeuge ggf. zeitlich begrenzt außerhalb des Lab-Netzes installieren.
- Frische Sitzung ist der Reset. Ein erneut gestartetes Setup mit gültiger Bereitschaft erhält den vorhandenen Nachweis; bei beschädigtem Lab frische Sitzung starten.

Der TCP-Empfänger Leitung Zwei bleibt unverändert erhalten. Der vorherige Freigabedienst auf 4281 ist nicht Bestandteil der neuen Aufgabe; sein Befund steht im Übergabeauftrag. Keine echte DNS-Konfiguration, keine Docker-Aufgabe.

Auf Benutzerauftrag als neues, fünftes Szenario in Kapitel 02 eingebunden.
Die vorhandenen Szenarien bleiben unverändert. Acht Illustrationen sind
eingebunden. Siehe TEST-RESULTS.md und test-plan.md;
praktische FREE-Abnahme offen.
