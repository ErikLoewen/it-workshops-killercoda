# Ist die Leitung wirklich unterbrochen?

> **Fortschritt:** Abschnitt 1 von 4 · `███░░░░░░░` · 25 %

Alle Unterlagen und die isolierte Umgebung sind vorbereitet; frühere
Sitzungen werden nicht benötigt. Beginne erst, wenn das Terminal
**Nachtstation bereit** meldet. Arbeite als `telegrafist` im vorgesehenen
Terminal. Verwende keine Administratorrechte oder externen Ziele und
öffne die Lab-Dienste nicht im Browser. Bei verlorenem Teilnehmerkontext
starte eine frische Sitzung. Bei Bedarf stehen dir gestaffelte Hilfen
zur Verfügung.

Lies die Schichtübergabe und die Wartungsanleitung. Die Unterlagen nennen den Sollzustand der Station.

![HTTP-Pfad von Nachtstation über Gateway zur Gegenstelle; DNS-Server separat.](./assets/0208-02-kommunikationskette.webp)

`cat uebergabe.txt`{{exec}}

## Dein Auftrag

Untersuche zunächst den Netzwerkweg. Prüfe:

- deine IPv4-Adresse und die gewählte Route zur HTTP-Gegenstelle im Hafenrelais;
- die tatsächliche Erreichbarkeit;
- die direkte HTTP-Antwort der Gegenstelle unter der bekannten IP-Adresse.

| Ziel | Soll |
|---|---|
| Nachtstation | `10.26.1.10/24` |
| Nächster Hop zum Hafen | `10.26.1.1` |
| HTTP-Gegenstelle | `10.26.2.26` |
| TCP-Port | `4282` |
| Ressource | `/status` |
| HTTP-Antwort | 200, `XEBICO // LEITUNG BEREIT` |

Führe deine Prüfungen im Terminal aus. Verändere keine Netzwerkeinstellungen.

**Vorhersage:** Wenn eine direkte HTTP-Anfrage per IP funktioniert, eine Anfrage über den Namen aber nicht, was würdest du als Nächstes vergleichen?

<details>
<summary>Hinweis 1 – Denkansatz</summary>

Unterscheide die gewählte Route, eine ICMP-Antwort und eine tatsächlich erfolgreiche Anwendungskommunikation.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`ip address`, `ip route get`, `ping` und `curl`. Lies die Wartungsanleitung mit `cat`.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Setze die Zieladresse im Routing- und Ping-Test ein. Für den HTTP-Test benötigst du Adresse, TCP-Port und Ressourcenpfad.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
whoami
pwd
cat wartungsanleitung.txt
ip address
ip route get 10.26.2.26
ping -n -c 3 -W 1 10.26.2.26
curl -i --max-time 3 http://10.26.2.26:4282/status
```

Die Route verwendet `dach0` über `10.26.1.1`, Quelladresse `10.26.1.10`. Ping liefert Echo-Antworten. HTTP 200 und der erwartete Body bestätigen die direkte Anwendungsfunktion.
</details>

Die Gegenstelle ist nicht einfach verschwunden. Du hast einen funktionierenden HTTP-Endpunkt gefunden. Untersuche nun, ob die Station tatsächlich diesen Endpunkt verwendet.
