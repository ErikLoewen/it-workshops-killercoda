# Kapitel 02 – Workshop 02.02: Der Weg über die Dächer

- **Paketversion:** v1.0-rc3
- **Laufzeitversion:** v1.0-rc3
- **Abnahme:** Praktische Killercoda-Abnahme und Teilnehmerpilot ausstehend; keine Produktionsfreigabe.

Die [kapitelweite Versionsübersicht](../README.md#versionsübersicht-und-abnahmestatus)
trennt Paketstand, Laufzeitstand und Abnahme.

Szenarioordner: kapitel-02-netzwerke-und-dienste/02-weg-ueber-die-daecher.

Dieses Paket enthält Teilnehmertexte, Setup, CHECK, Musterlösung, Trainerleitfaden, Testplan und lokale Prüfroutine. Das neue Lab besitzt eine eigene isolierte IPv4-Topologie und benötigt keine vorangegangene Sitzung. Ein textlicher Leitungsplan erklärt die Topologie bereits ohne Bilder. Acht WebP-Illustrationen sind lokal unter assets/ integriert; alle fachlichen Informationen bleiben auch im Text erhalten.

## Verwendung

Zuerst lokal ./validate-package.sh ausführen. Für einen realen Test den Szenarioordner in einer ausdrücklich temporären Testumgebung bereitstellen und der Creator-Dokumentation folgen. Das Setup ausschließlich in einer wegwerfbaren Killercoda-Ubuntu-VM ausführen, nicht auf einem persönlichen oder produktiven Rechner. Die notwendige Fähigkeit zur Erstellung von Netzwerk-Namespaces und veth-Schnittstellen muss in der tatsächlichen Killercoda-VM geprüft werden.

Der Workshop ist einschließlich acht Illustrationen in die Kapitelstruktur
eingebunden. Diese Einbindung ist keine praktische Produktionsfreigabe.

## Historischer Übergabehinweis

Die ursprüngliche Paketdokumentation sah die OpenCode-Integration und den
Eintrag in die Kapitelstruktur erst nach einer gesonderten Freigabe vor.
Die Integration ist inzwischen erfolgt; dieser frühere Ablauf ist keine
noch offene Arbeitsanweisung.

Siehe trainer-guide.md und test-plan.md.
