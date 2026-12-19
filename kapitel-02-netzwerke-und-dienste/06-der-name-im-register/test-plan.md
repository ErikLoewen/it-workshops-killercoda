# Testplan – 02.06 v1.0-rc3

## Lokal, unprivilegiert

`./validate-package.sh` prüft JSON, referenzierte Dateien, ausführbare Rechte, Bash-Syntax, eingebettete Python-Programme, Markdown-Hilfeleitern und alle acht WEBP-Bildreferenzen (Alt-Text, relative Pfade, Dateiformat und vollständige Zuordnung). unittest lädt die tatsächlichen Runtime-Heredocs aus setup.sh. HTTP-Tests verwenden echte curl-Anfragen an einen temporären Loopback-Port mit --resolve ausschließlich als Test-Fixture. Die CHECK-Logik wird mit kontrollierten DNS-, NSS- und HTTP-Rückgaben getestet; dadurch ist keine Live-NSS-Änderung nötig. Die Foreground-Tests verwenden temporäre Statusdateien und einen ip-Stubbefehl. Inode-Tests verwenden lokale temporäre Dateien.

Optional prüft ein Test den dnsmasq-Konfigurationsparser, falls dnsmasq installiert ist. Keine echte Namespace- oder DNS-Server-Bereitschaft aus einem Fixture ableiten.

## Reale FREE-Sitzung – obligatorisch vor Freigabe

In frischer wegwerfbarer Ubuntu-VM. `tests/live-check.sh --fresh-disposable-vm` ist ein zusätzlicher Integrationstest mit explizitem Root-Opt-in für eine **separate** frische VM. Er verändert die Lab-Hosts-Datei nach erfolgreichem Kontext-Guard und hinterlässt sie im gelösten Fallback-Zustand. Niemals auf einem privaten Rechner ausführen. Für den eigentlichen Teilnehmerpfad anschließend eine frische Sitzung öffnen.

| Fall | Soll |
|---|---|
| Start | Background bereit, Foreground wartet begrenzt, telegrafist im Stations-Namespace |
| Host-Konfiguration | /etc/hosts, /etc/resolv.conf und /etc/nsswitch.conf: Zielpfad, Hash, Inodes/Modi unverändert vor/nach Setup, Lösung und CHECK |
| Mount-Guard | Inode der drei sichtbaren Dateien = vorbereitete Quelle, nicht Host-Original |
| Fehlendes Mount-Ziel oder aktiver nscd | Fehlerstatus, kein Teilnehmer-Ready, keine globale Reparatur |
| Rechte | Keine sudo-Rechte; hosts gruppenschreibbar; Resolver/NSS/Programme und Backing-Verzeichnis nicht schreibbar |
| Dienste | TCP-Leitung Zwei 127.0.0.1:4272; DNS UDP/TCP .20:53; HTTP ausschließlich .26:4282; DNS/HTTP Dienstkonto prüfen |
| Netzwerk | Alle drei Namespaces, definierte Interfaces/Routen, keine Host-veth bzw. externe Route im Gateway |
| Baseline | GET /status per IP 200, beide Namen anfangs über NSS .20 und über DNS .26 |
| DNS-only | hafenrelais.example per dig und getent .20, unbekannt.example NXDOMAIN, TCP-DNS funktioniert |
| Geführte Grundlagen | Schritt 1 IP-Zugriff und URL übertragen; Schritt 2 getent hosts nachtstation/localhost; Schritt 3 dig status und DNS-only-Name; keine Pflichtvertiefung zu TTL, NXDOMAIN, resolv.conf |
| Namensfehler | curl via falschem Status-/Challengenamen Fehler 7 ohne HTTP-Antwort; unbekannt.example ggf. curl 6; keine externen Anfragen |
| Geführte Korrektur | nano /etc/hosts speichern, getent und curl erfolgreich; Challenge weiterhin negativ |
| Fallback-Editor | Kopie im Home bearbeiten, Inhalt kontrollieren, In-place-Schreiben; Host-Hash unverändert |
| Challenge | Beide Namen effektiv .26, /register liefert 200 + exakte Referenzen; CHECK besteht |
| Gültige Alternativen | zwei Zeilen, Aliase, Kommentare, Entfernen der Overrides |
| Fehler | falsche/doppelt widersprüchliche Einträge, unrichtige Zieladresse, DNS nicht erreichbar, falsche HTTP-Antwort: CHECK negativ mit Hinweis |
| Kontext | CHECK sowohl als Host-root mit Wechsel als auch im Teilnehmer-Namespace, falscher Kontext schlägt fehl |
| Idempotenz | CHECK wiederholt ohne Änderung; erneutes Setup erhält Lösung |
| Reset | Neue Sitzung zeigt beide falschen Einträge erneut |
| Setup-Failure | Wegwerf-VM: kontrollierte fehlende Fähigkeit, Status error statt Root-Erfolg |
| Darstellung | Alle acht WEBP-Bilder (einschließlich Abschlussszenen), Markdown, Details, exec-Aktionen, CHECK und Finish in tatsächlicher Killercoda-Oberfläche |
| Story | Registerreferenzen stimmen, Tod erst am Abschluss offengelegt, keine Identitätsbehauptung aus DNS |

## Pilot

Sitzungsbeginn als Zeitnull erfassen. Regulär ca. 30 min (2/4/4/5/7/6/2), 15 min individuelle Reserve, 15 min Puffer. Messwerte und Beobachtungen erst nach praktischer Durchführung dokumentieren.

| Kürzel | Setup Min. | Pflichtbearbeitung Min. | Gesamt Min. | Hilfestufe | Fehlversuche | Selbst-Erklärung 0–2 | Abbruch |
|---|---|---|---|---|---|---|---|
| P01 | | | | | | | |

Abnahme: vor Veröffentlichung alle Blocker ausräumen, FREE-Oberfläche praktisch prüfen, Zeit bestätigen. Keine Folgeworkshops beginnen.
