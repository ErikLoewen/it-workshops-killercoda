# Trainerleitfaden – 02.02

Stand: 16.12.2026 | Implementierungsentwurf v1.0-rc3 | Illustrationen integriert, FREE-Praxistest ausstehend.

## Anschluss und Zeit

Vorausgesetzt: Kapitel 01 (Terminal, Dateien, Texteditor, Rechte), 02.01 (hostname, ip address, IPv4, Loopback).
Nicht vorausgesetzt: Netzwerkkenntnisse über 02.01 hinaus (insbesondere Subnetz, Relais, Router, Gateway, Route, Hop und ICMP), sudo, ip netns, Router-Konfiguration, DNS, HTTP, Docker. Setup stellt die Netzwerktopologie bereit. Die Teilnehmer bleiben unprivilegiert. Der angezeigte Hostname der VM darf variieren; die Rolle Nachtstation bezeichnet hier den isolierten Netzwerkkontext.

| Phase | Min. | Lernhandlung |
|---|---:|---|
| Intro und Setup | 2 | Leitungsauftrag erfassen |
| 1 Subnetz | 5 | Vorwissen abrufen, Netzwerk und /24 verstehen, Vermutung |
| 2 Routing | 5 | Leitungsplan lesen, Router/Gateway unterscheiden, Routingtabelle lesen |
| 3 Routenauswahl | 4 | Vorhersage, konkretes Ziel vergleichen |
| 4 Ping | 5 | Echten ICMP-Test anwenden und interpretieren |
| 5 Challenge | 6 | Selbstständige Transferanwendung |
| CHECK und Finish | 3 | Dokumentation prüfen, Abruf und Reflexion |
| Pflichtpfad | 30 | Planungswert |
| Individuelle Reserve | 15 | Hinweise, Korrekturen |
| Technischer Puffer | 15 | Wartezeiten, Fragen |
| FREE-Grenze | 60 | Kein reguläres Bearbeitungsziel |

## Lernziele und Nachweise

| Beobachtbares Lernziel | Handlung | Nachweis |
|---|---|---|
| /24-Netze unterscheiden | Vergleichen der beiden Adressen in Schritt 1 | Selbst-Erklärung |
| Routingtabelle lesen | Direktes Netz, Standardroute, Gateway und Interface bestimmen | Schritt 2 |
| Routenauswahl interpretieren | Unterschied zwischen direkten und gerouteten Zielen erklären | Schritt 3; CHECK verifiziert dokumentierte Werte |
| ICMP-Erreichbarkeit differenziert bewerten | Selbst Ping durchführen; Echo-Antwort von Fehlermeldung unterscheiden | Schritt 4; CHECK verifiziert beide Befunde |
| Bekannte Diagnose auf neue Zieladresse übertragen | Werkzeugwahl und Verbindungsprotokoll ohne offene Lösung | Challenge, CHECK, Reflexion |

Der CHECK prüft den Dokumentinhalt und die aktuelle Referenzsituation im Lab. Er kann nicht erkennen, ob selbst getestet oder eine Lösung abgeschrieben wurde. Die Erklärung nach der Challenge ist qualitativ separat zu bewerten (0 falsch/fehlend, 1 richtige Beobachtung ohne Begründung, 2 korrekte Beobachtung plus kausale Erklärung).

## Technische Topologie

- Backend ubuntu, 24.04 laut Creator-Dokumentation.
- lf0202-nacht: dach0 10.26.1.10/24, default via 10.26.1.1; Loopback aktiv.
- lf0202-dach: nacht0 10.26.1.1/24 und hafen0 10.26.2.1/24; IPv4-Forwarding nur in diesem Namespace.
- lf0202-hafen: relais0 10.26.2.20/24 und 10.26.2.26/24, Rückroute zu 10.26.1.0/24 via 10.26.2.1.
- 10.26.2.99 unbelegt. Gateway besitzt keinen externen Anschluss und keine Default-Route. Es gibt keine Dienste oder Traffic-Links.
- Setup führt den Teilnehmer per ip netns exec und runuser in die Station. Nicht aus der Teilnehmer-Shell aussteigen; das kann zum Plattformshell-Kontext zurückführen.
- CHECK wechselt als root in den Stations-Namespace und liest als Teilnehmer. Ein nicht privilegierter Aufruf außerhalb des Namespace scheitert mit technischem Hinweis.
- Bei Setup-Problemen keine Host-Routen oder Firewall ändern. Frische Sitzung starten, Testplan ausführen.

## Didaktische Begründung

Retrieval Practice: ip address und vertraute Linux-Befehle zunächst ohne offene Befehlsfolge. Worked Examples: ip route, ip route get und ping mit kurzer Syntax und relevanten Ausgabestellen modellieren. Scaffolding/Fading: von direkter Demonstration zur selbstständigen Zielvariation. ICAP und Self-Explanation: Vorhersagen und kausale Erklärungen statt reinen Klickens. Formative Assessment: klare, erneute Prüfung mit feldspezifischem Feedback. Das Kontrastpaar 10.26.2.26 und 10.26.2.99 trennt Routenauswahl von beobachteter ICMP-Antwort. Die didaktische Wirkung ist noch nicht empirisch gemessen.

Fachbegriffe werden vor der Verwendung in Aufgaben eingeführt und an den drei Stationen verankert. Textgrafik vor ip route, Kontrast von direkter Verbindung und Weiterleitung, Ausgabeanalyse zunächst nur via/dev; src folgt im Beispiel zu ip route get. Die Optionen von ping werden einmal erklärt und dann wiederverwendet. Begriffe wie Broadcast, Metrik, dynamische Routingprotokolle und ICMP-Paketaufbau bleiben ausgeklammert.

Keine binären Subnetzberechnungen, ARP-Details, Traceroute, IPv6-Vertiefung oder Routing-Konfiguration als Pflichtstoff.

## Typische Missverständnisse

| Beobachtung | Intervention |
|---|---|
| /24 als Anzahl der Hosts verstanden | Veranschauliche 24 führende Bits; bei /24 drei Oktette Netzwerkanteil. |
| Ziel und Gateway verwechselt | Wohin soll das Paket letztlich, an wen wird es zuerst übergeben? |
| default als stets verwendete Route interpretiert | Direkte Route zum Dachrelais vergleichen. |
| ip route get als Netzwerkverkehr verstanden | Befehl entscheidet nur über die Route; ping testet danach. |
| Keine Antwort = ausgeschaltet | Mehrere mögliche Ursachen nennen und Kontrolladresse vergleichen. |
| Ping erfolgreich = Anwendung funktioniert | ICMP, Dienst und menschliche Identität unterscheiden. |
| Erwartete Adresse aus Musterlösung abgeschrieben | Reale Ausgabestelle als Beleg suchen lassen. |

## Story-Kontinuität

Anschluss an Xebico-Meldung von 02.01; Morgan wird ohne ungewöhnliche persönliche Details eingeführt. Meldungen sind fiktionale Arbeitsanlässe, keine echte Chat-/Telegraphenverbindung. IP-Adressen bezeichnen Übungsrelais, nicht Xebico oder Morgans Identität. Keine Flag, kein Watcher. Keine neue Handlungsentwicklung außerhalb der vorgeschlagenen Nachrichten. Vier narrative Illustrationen und vier fachliche Schaubilder sind eingebunden. Das Subnetz-Schaubild visualisiert nur die Adresszugehörigkeit; das Gateway-Schaubild erklärt die tatsächliche Topologie. Die Kontrastgrafik zur Route folgt der Vorhersageaufgabe.

## Quellen

Projektwissen 01–09, Story Bible v1.1, AGENTS.md und Repository-Konventionen von 02.01. Technische Referenzen: https://killercoda.com/creators ; https://github.com/killercoda/scenario-examples ; https://man7.org/linux/man-pages/man8/ip-route.8.html ; https://man7.org/linux/man-pages/man8/ip-netns.8.html ; https://man7.org/linux/man-pages/man4/veth.4.html ; https://man7.org/linux/man-pages/man8/ping.8.html .
