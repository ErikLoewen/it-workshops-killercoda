# Eine Adresse, zwei Namen

> **Fortschritt:** Abschnitt 1 von 5 · `██░░░░░░░░` · 20 %

Arbeite nur im vorgesehenen Terminal der Nachtstation als `telegrafist`.
Die Hosts-Datei ist ausschließlich für dieses Lab eingebunden. Ändere
keine anderen System- oder Netzwerkeinstellungen. Wenn du den
Teilnehmerkontext verlierst, starte eine neue Sitzung. Melde dich bei
erneutem Fehler bei der Kursleitung.

Sobald im Terminal `Nachtstation bereit.` erscheint, kannst du beginnen.

Der Übertragungsvermerk enthält die Adresse der Gegenstelle. Schau nach:

`cat uebergabe.txt`{{exec}}

## Wozu brauchen wir Namen?

Eine IP-Adresse dient der Netzwerkkommunikation. Einen Namen können wir uns meist leichter merken als eine Reihe von Zahlen. Auch im Browser gibst du meistens einen Namen ein; für die Verbindung wird trotzdem eine IP-Adresse benötigt.

| Angabe | Beispiel |
|---|---|
| IP-Adresse | `10.26.2.26` |
| Name | `status.xebico.example` |

Damit eine Anwendung eine Verbindung zu einem benannten Ziel herstellen kann, muss sie die passende IP-Adresse ermitteln. Das nennen wir **Namensauflösung**.

```text
Name -> Namensauflösung -> IP-Adresse
```

![Namensauflösung: status.xebico.example wird der IP-Adresse 10.26.2.26 zugeordnet.](./assets/0206-02-name-und-ip.webp)

Ein Rechner kann einen eigenen Hostnamen haben, hier `nachtstation`. Ein Domainname ist ein hierarchisch aufgebauter Name. Er kann auch einen Dienst bezeichnen.

Beispiel: `status.xebico.example`. Von rechts nach links gelesen:

- `example`: oberster Namensbereich in unserer Übung;
- `xebico`: darunterliegender Namensbereich;
- `status`: Name innerhalb von `xebico.example`.

Mehrere Namen können auf dieselbe IP-Adresse zeigen.

## Dein Auftrag

Überprüfe zuerst die bekannte HTTP-Anwendung per IP. Du kennst `curl` und den Statuspfad aus dem vorherigen Workshop.

`curl -i --max-time 3 http://10.26.2.26:4282/status`{{exec}}

Erwartet: HTTP 200 OK und `XEBICO // LEITUNG BEREIT`.

Formuliere jetzt die URL für denselben Dienst mit seinem Namen anstelle der IP-Adresse. Lass Port und Pfad unverändert. Wir werden sie später testen.

<details>
<summary>Hinweis 1 – Konzept</summary>

Nur die Bezeichnung der Gegenstelle ändert sich.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Vergleiche die bekannte URL mit dem Statusnamen im Übergabevermerk.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

`http://NAME:4282/status`
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```text
http://status.xebico.example:4282/status
```

Port `4282` und Ressourcenpfad `/status` bleiben gleich. Die Anwendung muss zunächst ermitteln, welche IP-Adresse dem Namen zugeordnet ist.
</details>

**Überlege:** Was müsste stimmen, damit die Verbindung über den Namen zur gleichen Gegenstelle führt?
