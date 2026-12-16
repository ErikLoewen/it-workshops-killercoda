# Musterlösung – 02.04

Interne Trainerreferenz; nicht in index.json verlinkt.

Voraussetzung: Nachtstation bereit, Teilnehmerkonto telegrafist, Arbeitsverzeichnis ~/nachtstation. Die HTTP-Prüfdienste sind zunächst nicht gestartet.

## 1. Vorwissen

```bash
ip address
ip route get 10.26.2.20
ping -n -c 3 -W 1 10.26.2.20
ss -ltnp
```

dach0 10.26.1.10/24; via 10.26.1.1; ICMP-Antworten. Leitung Zwei lauscht auf 127.0.0.1:4272; PID dynamisch. Ping belegt nicht den Erfolg einer bestimmten HTTP-Anwendung.

## 2–3. Loopback-Bindung und Perspektivwechsel

```bash
cd ~/nachtstation
cat pruefdienst/status.txt
python3 -u -m http.server 4280 --bind 127.0.0.1 --directory pruefdienst > pruefdienst.log 2>&1 &
```

Lies die Startmeldung mit cat pruefdienst.log. Dann:

```bash
ss -ltnp
curl --max-time 3 http://127.0.0.1:4280/status.txt
curl --max-time 3 http://10.26.1.10:4280/status.txt
hafen-curl http://10.26.1.10:4280/status.txt
```

Erste Anfrage: NACHTSTATION // PRUEFDIENST BEREIT. Zweite und dritte: Verbindungsfehler (im vorgesehenen Lab curl 7). Listener 127.0.0.1:4280. PID dynamisch. Kein Schluss auf fehlendes Routing allein aus curl; der Kontrast und die Bindung stützen die Diagnose.

## 4. Bind-Adresse ändern

Mit jobs sicherstellen, dass der eigene Server der einzige laufende Job ist, dann kill %+ ausführen. Mit ss kontrollieren, dass der eigene Listener 4280 verschwunden ist.

```bash
python3 -u -m http.server 4280 --bind 0.0.0.0 --directory pruefdienst > pruefdienst.log 2>&1 &
```

Startmeldung mit cat pruefdienst.log prüfen; ss -ltnp und dieselben drei curl-Tests wiederholen. Alle drei liefern die erwartete Datei. Listener 0.0.0.0:4280.

jobs und kill %+ beim eigenen Serverjob; freien Port mit ss prüfen, danach erneut starten:

```bash
python3 -u -m http.server 4280 --bind 10.26.1.10 --directory pruefdienst > pruefdienst.log 2>&1 &
```

Startmeldung mit cat pruefdienst.log prüfen; ss -ltnp und dieselben drei curl-Tests wiederholen. Loopback scheitert, beide Anfragen an 10.26.1.10 antworten. Listener 10.26.1.10:4280. Bindung an eine konkrete lokale Adresse ist keine Beschränkung auf einen bestimmten Client.

Vor Challenge: jobs / kill %+ beim eigenen Serverjob und ss zur Kontrolle des entfernten Übungslisteners 4280.

## 5. Freigabedienst

```bash
cd ~/nachtstation
cat freigabedienst/status.txt
ip address
python3 -u -m http.server 4281 --bind 10.26.1.10 --directory freigabedienst > freigabedienst.log 2>&1 &
```

Startmeldung mit cat freigabedienst.log prüfen.

```bash
ss -ltnp
curl --max-time 3 http://10.26.1.10:4281/status.txt
hafen-curl http://10.26.1.10:4281/status.txt
curl --max-time 3 http://127.0.0.1:4281/status.txt
```

Nur der Loopback-Test scheitert. Erwartet: NACHTSTATION // FREIGABE BEREIT. Der neue Listener ist ausschließlich 10.26.1.10:4281. Lass den Dienst für CHECK laufen.

**CHECK:** Prüft ausschließlich Challenge-Port und Zielzustand; keine vorgeschriebene PID, kein vorgeschriebener Arbeitsweg, keine Flag. Prüft echte HTTP-200-Antworten mit exaktem vorbereiteten Dateiinhalt und eindeutigen TCP-Verbindungsfehler (curl 7, HTTP 000) an der Loopback-Zieladresse. Keine Änderung des Lab-Zustands durch die Prüfung. Das Prüfen einer Antwort erzeugt normale Anfrageprotokolle des Servers.

Selbst-Erklärung: Die konkrete Adresse ist eine lokale Zieladresse und keine Client-ACL; andere Clients mit funktionierendem Netzwerkweg können sie ebenfalls anfragen. Die Bewältigung des CHECK allein belegt nicht selbstständige Arbeit oder Verständnis.

## Wiederherstellung

Wenn der Serverstart scheitert, mit jobs und ss den eigenen Prozess auf 4280 bzw. 4281 feststellen. Nur den selbst gestarteten Server mit kill %+ (aktueller eigener Job) oder kill %NUMMER (konkrete eigene Jobnummer) beenden; niemals Port 4272. Wenn durch Reconnect ein eigener Server ohne zugehörigen Job zurückgeblieben ist, kann der Trainer die tatsächliche, aktuell geprüfte PID des eigenen Python-HTTP-Servers gezielt mit kill PID beenden. Im Zweifel frische Sitzung; alle Unterlagen werden dann neu eingerichtet.
