# Testplan – 02.03 v1.0-rc3

## Lokal

./validate-package.sh: JSON, Bash-Syntax, Rechte, Referenzen, Markdown, integrierter Python-Verifier mit kontrollierten Fixtures und echte TCP-/UDP-Loopback-Tests auf flüchtigen Ports. Fixture-Tests sind keine realen Netzwerkzustände. Die Loopback-Tests stellen nicht die gesamte Topologie her.

Die Prozessregressionstests starten einen eigenen Python-Listener unter der lokalen Testidentität. Sie prüfen echte `ps`-/`ss`-Ausgaben, dieselbe PID, vollständige Skriptnamen bei 60, 80 und 120 Spalten sowie die gefilterte Suche und die optionale Detailabfrage. Das ersetzt keine Prüfung unter `telegrafist` im Stations-Namespace.

## Isolierter lokaler Ubuntu-Test

Das vollständige Setup darf zusätzlich in einem wegwerfbaren Ubuntu-24.04-Container mit eigenem PID-, Mount- und Netzwerk-Namespace getestet werden. Kein Host-Netz, keine Host-PIDs und keine beschreibbaren Host-Systemverzeichnisse einbinden. Für die verschachtelten Netz-Namespaces sind administrative Containerrechte nötig. Das ist kein Killercoda-Test.

Als `telegrafist` im Stations-Namespace prüfen: Register lesen, mit `ps aux` und `grep` den Python-Prozess finden, PID in `ss -ltnp` abgleichen, Adresse und Port ablesen, `ss -tan` auswerten, Protokoll speichern und erneut lesen. CHECK mit leerem, falschem und richtigem Protokoll sowie zweimal unverändert ausführen. Zusätzlich mit einer tatsächlich aufgebauten Zielverbindung `ja` prüfen. Teilnehmerbefehle benötigen weder Benutzerwechsel noch zusätzliche Rechte; nur der Testaufbau übernimmt den administrativen Wechsel.

## Reale FREE-Sitzung

Nur in wegwerfbarer VM, nie auf produktivem Rechner. Vor/nach Setup Plattforminterfaces, Routen, Firewall und Forwarding vergleichen. Nur Lab-Namespaces dürfen verändert werden. Kein externer Zugriff.

| Fall | Soll |
|---|---|
| Frischer Start | Drei Namespaces isoliert, Konto telegrafist, Bereit-Meldung, leerer Dokumentvordruck |
| ip address / ip route get | Topologie wie 02.02 |
| ss -ltn | Drei TCP Listener |
| ps aux | Alle drei Python-Dienstskripte unter telegrafist mit vollständig lesbarem Skriptnamen sichtbar |
| ps aux mit grep auf Skriptname | Python-Prozess identifizierbar; grep-Treffer und mögliche runuser-Treffer nicht als Dienst verwenden |
| ps und ss -ltnp | PID jedes Python-Dienstes stimmt mit pid= seines Listeners überein; keine zusätzlichen Teilnehmerrechte |
| Schmale Ansicht (60/80 Spalten) | Skriptnamen vollständig, auch bei Weiterleitung an grep; Umbruch statt Abschneiden |
| Optionale Detailabfrage | ps -fp 1234 mit tatsächlicher PID zeigt den Skriptnamen in CMD |
| ss -tan | genau eine ESTAB-Zeile am Archiv, Peer 10.26.2.20 |
| ss -lun | UDP 10.26.1.10:4101 UNCONN |
| Blanko-CHECK | gezielte Meldung, nicht erfolgreich |
| Falsches Feld / fehlendes Feld / Duplikat | Check verweigert, lesende Diagnose |
| Falsche Dateiart / Encoding | kein Blockieren, gezielte Meldung |
| Richtige Lösung | CHECK erfolgreich |
| Alternative Feldreihenfolge / anderer Editor | CHECK erfolgreich |
| Wiederholter CHECK | unverändert, Dokument bytegleich |
| Gestoppter Zielprozess (nur Trainer, separate Testsitzung) | technischer Fehler bei vollständigem Dokument |
| Falscher Namespace (nicht privilegierter Aufruf) | technischer Fehler |
| Wiederholtes Setup | bestehendes Protokoll bleibt erhalten |
| Neue Sitzung | frische Vorlage und reale neue PID |
| Paket fehlt / Namespace nicht erlaubt | begrenzter Installationsversuch oder verständlicher Abbruch |
| Terminal-Neuöffnung/Reconnect | Teilnehmerkontext bleibt erhalten oder klare Wiederherstellung vor Freigabe |
| Darstellungsprüfung | Markdown, Details, CHECK, Finish, schmale Ansicht |
| Vollständiger Lösungsweg | Alle Befehle einschließlich Nano-Speichern, cat und CHECK ohne Zusatzhilfe ausführbar |

Kein HTTP-/Proxy-Test erforderlich, da keine Traffic-Links Bestandteil des Szenarios sind. Prüfe, dass ss -p im echten unprivilegierten Teilnehmerkontext sichtbar ist. Bei Abweichung keine Plattformrechte öffnen, sondern Ursache klären.

Bei Prozessproblemen die tatsächliche Python-UID, die Lesbarkeit von `/proc/PID/cmdline` und die PID-/Netzwerk-Namespace-Zuordnung von Shell und Diensten vergleichen. Ein anderer Netzwerk-Namespace allein verhindert keine `ps`-Abfrage; ein anderer PID-Namespace oder eingeschränktes `/proc` kann die Sichtbarkeit begrenzen. `ps -fp 1234` immer mit einer lebenden tatsächlichen PID testen. Abschneiden langer Befehlszeilen von fehlenden Prozessen unterscheiden.

## Zeit und Pilot

| Kürzel | Setup min | Pflichtbearbeitung min | Gesamt min | Höchste Hilfestufe | CHECK Fehlversuche | Transfer 0–2 | Abbruchgrund |
|---|---|---|---|---|---|---|---|
| P01 | | | | | | | |
| P02 | | | | | | | |

30 Minuten Planungsziel, 15 Minuten individuelle Reserve, 15 Minuten technischer Puffer. Tatsächlicher FREE-Test, Anfängerpilot und Kontrolle der Bilddarstellung vor finalem RC/Veröffentlichung. Keine Änderungen an anderen Workshops.
