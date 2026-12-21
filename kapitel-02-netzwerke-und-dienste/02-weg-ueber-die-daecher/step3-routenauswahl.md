# Wohin geht die Nachricht?

> **Fortschritt:** Abschnitt 3 von 5 · `██████░░░░` · 60 %

Wir haben den Leitungsplan und die Routingtabelle gesehen. Was passiert, wenn wir eine Nachricht an das Hafenrelais senden wollen?

## Eine Route für ein bestimmtes Ziel finden

Mit `ip route get` fragst du Linux, welche Route es zu einer bestimmten IP-Adresse auswählt. Der Befehl schickt selbst noch keine Nachricht.

`ip route get 10.26.2.20`{{exec}}

Eine mögliche gekürzte Ausgabe:

```text
10.26.2.20 via 10.26.1.1 dev dach0 src 10.26.1.10
```

Lies sie wie eine Wegbeschreibung:

| Teil der Ausgabe | Was bedeutet das? |
|---|---|
| 10.26.2.20 | Ziel: Wohin soll das Paket? |
| via 10.26.1.1 | Gateway: An welchen Router wird es als Nächstes übergeben? |
| dev dach0 | Anschluss: Wo verlässt es die Nachtstation? |
| src 10.26.1.10 | Quelladresse: Von welcher IP-Adresse der Nachtstation wird es gesendet? |

Das Gateway ist hier der **nächste Hop** (die nächste Station, die das Paket weiterleitet). Es ist nicht das eigentliche Ziel. Das Dachrelais entscheidet selbst, wie es das Paket weiterleitet. Linux zeigt hier also nicht den vollständigen Weg über alle Stationen.

## Dein Auftrag

Überlege zuerst: Wenn wir direkt das Dachrelais unter `10.26.1.1` erreichen möchten, brauchen wir dann ebenfalls ein Gateway zur Weiterleitung?

Passe den Befehl aus dem Beispiel an. Vergleiche die Ausgabe für das Dachrelais mit der für das Hafenrelais. Siehst du den Unterschied bei `via`?

<details>
<summary>Hinweis 1 – Vorhersage</summary>

Liegt das Ziel im gleichen Subnetz wie deine Nachtstation?

</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende `ip route get` für die Zieladresse.

</details>

<details>
<summary>Hinweis 3 – Welche Stelle?</summary>

Ersetze nur die IP-Adresse im Beispiel und achte darauf, ob `via` vorhanden ist.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip route get 10.26.2.20
ip route get 10.26.1.1
```

Zum Hafenrelais wird das Paket über `via 10.26.1.1` weitergeleitet. Zum Dachrelais selbst gibt es kein `via`, da diese Adresse direkt im eigenen Netzwerk liegt. Beide Wege nutzen `dach0`.

</details>

![Vergleich: Das Dachrelais ist direkt erreichbar; zum Hafenrelais führt die Route über das Gateway 10.26.1.1.](./assets/0202-05-direkte-und-indirekte-route.webp)

## Kurz nachgedacht

Du kennst nun den vorgesehenen Weg zum Hafenrelais. Weißt du deshalb auch, ob es tatsächlich antwortet?

<details>
<summary>Selbstkontrolle</summary>

Nein. Eine Route ist eine Wegregel. Ob ein Paket ankommt und eine Antwort zurückkommt, müssen wir mit einem echten Netzwerktest prüfen.

</details>
