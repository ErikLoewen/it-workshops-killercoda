# Prüfbericht – v1.0-rc1

Datum: 16.12.2026.

## Durchgeführt im lokalen Arbeitsbereich

- index.json geöffnet und geprüft; fünf Schritte, ein CHECK im Challenge-Schritt, Ubuntu-Backend, alle Dateireferenzen vorhanden.
- Bash-Syntax einzeln für setup.sh, verify.sh und validate-package.sh geprüft; Ausführungsrechte geprüft.
- Markdown-Grundstruktur geprüft (Fence-Paare, details-Elemente); interne Dateien vorhanden.
- 25 Python-Unittests bestanden. Tests prüfen echten, aus verify.sh extrahierten Python-Programmcode: Feldvalidierung, Dateitypen, Positiv-/Negativfälle, wiederholte Prüfungen, simulierte Route-get- und Ping-Ausgaben, Fehler/Timeouts, dynamische Laufzeitwerte und technische Fehlerfälle.
- Zwei echte lokale Shell-Negativtests bestanden: Setup ohne root und CHECK ohne vorbereitetes Lab liefern Status 1 mit konkreter Fehlermeldung. Das Setup wurde dabei nicht als root ausgefuehrt.
- Die CLI- und Plattformreferenzen wurden anhand der Linux-Handbuchseiten und Killercoda Creator-Dokumentation gegengeprüft; veth-Syntax gemäß veth(4). Quellen im Trainerleitfaden.

## Nicht durchgeführt / offen

Der lokale Ausführungskontext erlaubt keine Netlink-Kommunikation: sowohl normale ip-Abfragen als auch der Versuch innerhalb eines neuen User-, Netzwerk- und Mount-Namespaces enden mit "Cannot open netlink socket: Operation not permitted". Außerdem ist ping lokal nicht installiert. Kein reales Setup als root auf einer Ubuntu-Wegwerf-VM, kein echter ICMP-Test und kein Killercoda-FREE-Test wurden durchgeführt. Fixtures sind keine Netzwerk- oder Plattformtests. Kein Teilnehmerpilot und keine Zeitmessung.

Vor Freigabe den vollständigen funktionalen Testplan in einer echten FREE-Sitzung ausführen. Insbesondere Namespace- und veth-Verfügbarkeit, Routing-JSON, ICMP-Befunde, Foreground-Shell, CHECK-Kontext, Reset, Reconnect und tatsächliche Bearbeitungsdauer prüfen.

Illustrationen sind bewusst ausstehend; keine Bildreferenzen eingebaut. Keine Repository-Dateien oder Kapitelstruktur geändert.
