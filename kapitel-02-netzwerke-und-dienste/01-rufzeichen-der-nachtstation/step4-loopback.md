# Eine Nachricht an sich selbst

> **Fortschritt:** Abschnitt 4 von 5 · `████████░░` · 80 %

Da war noch eine Sache.

Im Übergabeprotokoll steht die Adresse einer Gegenstation: `127.0.0.1`. Die hast du gerade schon einmal gesehen.

Irgendetwas stimmt da nicht.

## Loopback – der Weg zurück

Linux besitzt eine besondere Netzwerkschnittstelle: **Loopback**. Sie ermöglicht Netzwerkkommunikation innerhalb derselben lokalen Netzwerkumgebung, ohne dafür Daten über eine physische Netzwerkkarte an einen anderen Rechner zu schicken.

Die bekannteste IPv4-Loopback-Adresse ist `127.0.0.1`. Wenn ein Programm diese Adresse als Ziel verwendet, spricht es seine eigene Netzwerkumgebung an. Für eine erfolgreiche Verbindung muss dort natürlich auch ein passender Empfänger vorhanden sein.

In der Ausgabe erkennst du die Schnittstelle am Abschnitt mit der Kennzeichnung `LOOPBACK`. IPv4-Adressen, die mit `127.` beginnen, gehören zum Loopback-Bereich. Heute verwenden wir davon die Adresse `127.0.0.1`.

Ein anderer Rechner kann ebenfalls `127.0.0.1` verwenden. Beide sprechen jeweils ihre eigene Umgebung an.

![Zwei getrennte Stationen mit jeweils eigenem Loopback-Kreislauf und derselben Adresse 127.0.0.1.](./assets/0201-loopback.webp)

## Dein Auftrag

Ermittle mit dem bekannten Netzwerkbefehl, welcher Schnittstelle deiner Station `127.0.0.1` zugeordnet ist.

Überprüfe die Angabe `Adresse der Gegenstation` im Übergabeprotokoll. Kann die Adresse eine direkte Verbindung zu einer fremden Station bezeichnen?

Korrigiere den zweiten Eintrag so, dass dort `Lokale Loopback-Adresse: 127.0.0.1` steht. Der bereits korrigierte Rechnername bleibt erhalten. Lies danach die Datei zur Kontrolle.

<details>
<summary>Hinweis 1 – Welche Adresse?</summary>

Die Adresse verweist auf die eigene Umgebung. Die bisherige Bezeichnung als Gegenstation ist der Fehler, nicht die Zahl selbst.

</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Nutze `ip address` und suche die `inet`-Zeile mit `127.0.0.1`. Lies im selben Abschnitt den Namen der Schnittstelle.

</details>

<details>
<summary>Hinweis 3 – Korrektur</summary>

Bearbeite mit dem bekannten Editor nur die Bezeichnung vor dem Doppelpunkt. Kontrolliere den gespeicherten Text mit `cat`.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip address
nano uebergabeprotokoll.txt
```

Die Schnittstelle mit der Adresse `127.0.0.1` heißt üblicherweise `lo`. Ändere `Adresse der Gegenstation: 127.0.0.1` in `Lokale Loopback-Adresse: 127.0.0.1`. Speichere mit Strg+O, bestätige mit Enter und verlasse Nano mit Strg+X.

```bash
cat uebergabeprotokoll.txt
```

Der Rechnername muss weiterhin stimmen, und die Adresse muss als lokal bezeichnet sein.

</details>

## Kurz nachgedacht

Warum wäre es falsch, `127.0.0.1` als direkte Netzwerkadresse einer entfernten Nachrichtenstation zu dokumentieren?

<details>
<summary>Erklärung zur Selbstkontrolle</summary>

Weil `127.0.0.1` auf die eigene lokale Netzwerkumgebung verweist. Die Adresse identifiziert keine entfernte Station und belegt auch nicht die Herkunft einer Nachricht.

</details>

Seltsam. Vielleicht war der Kollege einfach müde.

Bevor du die Schicht endgültig übernimmst, überprüfst du noch das offizielle Stationsregister.
