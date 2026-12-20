# Kapitel 02 – Workshop 02.06: Der Name im Register

- **Paketversion:** v1.0-rc3
- **Laufzeitversion:** v1.0-rc2
- **Abnahme:** Praktische Killercoda-Abnahme und Teilnehmerpilot ausstehend; keine Produktionsfreigabe.

Acht Illustrationen sind integriert. Die [kapitelweite Versionsübersicht](../README.md#versionsübersicht-und-abnahmestatus)
trennt Paketstand, Laufzeitstand und Abnahme.

Szenarioordner: kapitel-02-netzwerke-und-dienste/06-der-name-im-register/.

Die HTTP-Anwendung aus 02.05 antwortet weiterhin auf 10.26.2.26:4282/status. Im selben Lab-Hafenrelais läuft ein ausschließlich lokaler DNS-Dienst unter 10.26.2.20:53. Zwei veraltete lokale Hosts-Zuordnungen übersteuern die richtigen DNS-Datensätze. Die Teilnehmer korrigieren beide und prüfen den Zugriff per curl.

RC2: didaktische Revision. Zuerst IP/Name und funktionierende lokale Auflösung, danach DNS, schließlich die gemeinsame Fehlersuche. Vertiefungen zu TTL, NXDOMAIN und Resolver-Konfiguration sind optional. Intro gemäß neuem gemeinsamen Standard. Netzwerkarchitektur, Dienste und CHECK-Kriterien unverändert; Runtime-Versionsmarker auf RC2 angepasst.

RC3: Acht freigegebene WEBP-Bilder (vier Story-Illustrationen, vier technische Schaubilder) in `assets/`, mit Alt-Text und relativen Markdown-Pfaden. Die Bilddateien sind unverändert übernommen (1672 × 941 px). Setup, Dienste, CHECK, index.json und Runtime-Versionsmarker bleiben bewusst auf dem technischen Stand von RC2.

## Verwendung

- Lokal `./validate-package.sh` (statisch und unprivilegierte Tests). Keine Netzwerk- oder Mount-Namespaces auf dem Arbeitsrechner erzeugen.
- Ausschließlich in einer frischen, wegwerfbaren Killercoda-Ubuntu-VM den Workshop praktisch testen. `setup.sh` läuft im Background, `foreground.sh` wartet begrenzt und öffnet die Teilnehmer-Shell.
- Bei einer frischen Sitzung werden Ubuntu-Werkzeuge nur bei Bedarf zeitlich begrenzt installiert. DNS selbst verwendet keinerlei externe Server. Installiert werden ggf. bind9-dnsutils und dnsmasq-base, nicht das dnsmasq-Systemdienstpaket.
- ip netns exec verwendet die Dateien aus /etc/netns/lf0206-nacht im privaten Mount-Namespace. Ein Start ohne nachgewiesene Datei- und Benutzerisolation wird abgebrochen. Die ursprüngliche Host-Konfiguration bleibt unangetastet.
- Die Teilnehmer bearbeiten nur den Inhalt der vorbereiteten Lab-Hosts-Datei ohne sudo. NSS-Konfiguration, Resolver, DNS-Konfiguration, Prüfprogramm und Anwendung bleiben root-eigen.
- Reconnect: Teilnehmerkontext prüfen; nach Verlassen der Teilnehmer-Shell oder bei Root-/Host-Prompt nicht weiterarbeiten, frische Sitzung starten. Das lokale Rollenmodell ist keine Sicherheitsgrenze gegenüber der übergeordneten Creator-VM.
- Erneutes Setup mit intakter Bereitschaft erhält die bearbeiteten Hosts-Einträge; Reset durch frische Sitzung.

Die vorliegenden Tests ersetzen keine praktische FREE-Abnahme.
Auf Benutzerauftrag als neues Szenario 02.06 in die Kapitelstruktur eingebunden.
Kapitel 01 und die Szenarien 02.01–02.05 bleiben unverändert.
Acht Illustrationen, keine Flaggen, keine Watcher.
