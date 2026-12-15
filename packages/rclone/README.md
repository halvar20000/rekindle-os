# rclone (Release-Paket von rclone.org)

Debian 13 liefert rclone 1.60. Das kann kein iCloud; das Backend `iclouddrive` gibt es erst seit 1.69, und
die Anmeldung mit iOS 26.4+ (Push-Code, Erweiterter Datenschutz) funktioniert erst mit den Versionen ab 2026.
`rekindle-icloud` hängt deshalb an `rclone (>= 1.76)`.

Wir bauen rclone nicht selbst, sondern nehmen das offizielle Release-`.deb` (MIT-Lizenz, statisch gebaut, keine
Abhängigkeiten) und legen es unverändert ins Rekindle-Archiv:

```
sh packages/rclone/fetch.sh            # lädt nach testing/pkg, prüft SHA-256
sh tools/apt-publish.sh                # nimmt es wie alle anderen Pakete mit
```

Weil die Version (z. B. `1.76.1`) höher ist als Debians `1.60.1+dfsg-…`, gewinnt sie ohne apt-Pin.

**Aktualisieren:** Das iCloud-Backend ist bei rclone „Tier 4“ (experimentell), und Apple ändert seine
Anmeldung immer wieder. Wenn die Anmeldung bricht, zuerst prüfen, ob eine neuere rclone-Version es repariert
(https://rclone.org/changelog/ und die Issues mit „iclouddrive“), dann `VER` und `SHA` in `fetch.sh` anpassen.
