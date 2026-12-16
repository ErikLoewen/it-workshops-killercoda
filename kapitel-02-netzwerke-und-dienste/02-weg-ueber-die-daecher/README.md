# Kapitel 02 – Workshop 02.02: Der Weg über die Dächer

Version v1.0-rc3 – didaktisch überarbeiteter Implementierungsentwurf, nicht freigegeben.

Szenarioordner: kapitel-02-netzwerke-und-dienste/02-weg-ueber-die-daecher.

Dieses Paket enthält Teilnehmertexte, Setup, CHECK, Musterlösung, Trainerleitfaden, Testplan und lokale Prüfroutine. Das neue Lab besitzt eine eigene isolierte IPv4-Topologie und benötigt keine vorangegangene Sitzung. Ein textlicher Leitungsplan erklärt die Topologie bereits ohne Bilder. Acht WebP-Illustrationen sind lokal unter assets/ integriert; alle fachlichen Informationen bleiben auch im Text erhalten.

## Verwendung

Zuerst lokal ./validate-package.sh ausführen. Für einen realen Test den Szenarioordner in einer ausdrücklich temporären Testumgebung bereitstellen und der Creator-Dokumentation folgen. Das Setup ausschließlich in einer wegwerfbaren Killercoda-Ubuntu-VM ausführen, nicht auf einem persönlichen oder produktiven Rechner. Die notwendige Fähigkeit zur Erstellung von Netzwerk-Namespaces und veth-Schnittstellen muss in der tatsächlichen Killercoda-VM geprüft werden.

Keine automatische Änderung des bestehenden Repositories und keine Veröffentlichung. Nach Test und Freigabe erfolgt die OpenCode-Integration im vorgesehenen Szenariopfad; erst dann den fertigen Eintrag in die Kapitel-structure.json übernehmen.

Siehe trainer-guide.md und test-plan.md.
