# Eine Adresse, zwei Namen

Die Gegenstelle ist in der Übergabe vermerkt.

`cat uebergabe.txt`{{exec}}

Du kennst die Adresse bereits. Prüfe wie im letzten Workshop, ob die HTTP-Anwendung unter ihrer IP-Adresse auf die Statusanfrage antwortet. Verwende curl mit Statuszeile und begrenzter Wartezeit.

<details>
<summary>Hinweis 1 – Konzept</summary>

Die Anwendung wird mit einer GET-Anfrage an die bekannte Ressource geprüft.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

curl mit -i und --max-time 3.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Bilde die URL aus http://, Zieladresse, Port und /status.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
curl -i --max-time 3 http://10.26.2.26:4282/status
```

Erwartet: HTTP 200 OK und XEBICO // LEITUNG BEREIT.
</details>

## Dieselbe Anwendung, anderer Zugriff

Was erwartest du, wenn du die IP-Adresse durch den Namen aus dem Übertragungsvermerk ersetzt? Prüfe deine Vermutung:

`curl -i --max-time 3 http://status.xebico.example:4282/status`{{exec}}

Die Verbindung schlägt im vorbereiteten Lab fehl (typischerweise curl: (7), Failed to connect / Connection refused). Du erhältst keine HTTP-Statuszeile. Wir müssen herausfinden, wohin der Name führt.

| Begriff | Beispiel | Bedeutung |
|---|---|---|
| Hostname | nachtstation | Name eines Systems, z. B. ein Rechnername |
| Domain | xebico.example | Hierarchischer Namensbereich |
| Vollständiger DNS-Name | status.xebico.example | Name innerhalb dieses Bereichs; hier ein Dienstname |
| IPv4-Adresse | 10.26.2.26 | Netzwerkadresse |
| TCP-Port | 4282 | Port der HTTP-Anwendung |

Ein DNS-Name ist nicht selbst die Netzwerkadresse. Mehrere Namen können derselben IP-Adresse zugeordnet sein. Ein Name muss auch nicht dem lokalen Rechnernamen entsprechen.

**Erkläre:** Warum ist es sinnvoll, bei diesem Fehler zuerst die Namensauflösung zu untersuchen, statt den HTTP-Dienst neu zu starten?

<details>
<summary>Selbstkontrolle</summary>

Der HTTP-Dienst antwortet über die bekannte IP mit dem erwarteten Inhalt. Der Zugriff per Name ist die veränderte Bedingung; die Namensauflösung ist deshalb eine naheliegende Hypothese, aber noch kein bewiesener Fehlergrund.
</details>
