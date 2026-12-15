# rekindle-icloud (Beta)

App **iCloud-Zugang** / **iCloud Access**: Anmeldung mit der Apple-ID, iCloud Drive als Ordner in Files und
Kopieren von iCloud Drive und iCloud Fotos auf den Mac mit einem Klick. Gedacht vor allem als **Umzugshilfe**:
Wer von macOS zu Rekindle wechselt, holt seine Dateien und Fotos einmal herüber und kann danach zu Nextcloud
(Rekindle Connect) oder einem anderen Dienst wechseln.

Technik: das iCloud-Backend `iclouddrive` von rclone (inoffiziell, nutzt dieselbe Schnittstelle wie icloud.com).
Debian 13 hat nur rclone 1.60 ohne iCloud, deshalb kommt ein aktuelles rclone ins Rekindle-Archiv
(`packages/rclone/fetch.sh`).

- **Anmelden:** Apple Account und Passwort, dann der Bestätigungscode, den Apple an iPhone/iPad/Mac schickt.
  „Code per SMS senden“ geht auch (bei mehreren Nummern wählt man eine). Die App fährt dafür den Zustandsautomaten
  von `rclone config update icloud … --non-interactive` und `--continue --state … --result …` Schritt für Schritt.
  Das Passwort landet nur verschleiert (`rclone obscure`) in `~/.config/rekindle/icloud-rclone.conf` (0600), nie
  im Klartext und nie auf der Kommandozeile.
- **Erweiterter Datenschutz (ADP):** geht, wenn am iPhone „Auf iCloud-Daten im Web zugreifen“ an ist. Nach dem
  Code prüft die App die Verbindung (`rclone lsf`); dabei fragt das iPhone evtl., ob dieser Mac zugreifen darf.
- **In Files:** systemd-Benutzerdienst `rekindle-icloud-mount.service` → `rekindle-icloud --mount` →
  `rclone mount icloud: ~/iCloud\ Drive --vfs-cache-mode full --vfs-cache-max-size 5G`. iCloud liefert für Ordner kein Änderungsdatum; `--default-time 1970-01-01T00:00:00Z` sorgt dafür, dass Files die Datumsspalte bei Ordnern leer lässt (statt 01/01/2000). Beim Kopieren bekommen Ordner deshalb das Kopierdatum (`--no-update-dir-modtime`). Die App trägt den Ordner
  als Favorit „iCloud Drive“ in die Files-Seitenleiste ein (`~/.config/cutefish/filemanager.conf`,
  `[Sidebar] favorites`; ohne eigene Liste werden die Standard-Favoriten übernommen). Files muss dafür einmal neu
  geöffnet werden. Schalter aus: aushängen, Favorit weg. Ohne Netz versucht der Dienst es alle 2 Minuten erneut.
- **Auf diesen Mac übernehmen:** „Kopieren“ startet `rekindle-icloud --copy-run drive|photos ZIEL` als eigenen
  Prozess (läuft weiter, wenn die App zu ist). Zuerst `rclone size` und eine Platzprüfung, dann `rclone copy` mit
  JSON-Statistik für den Fortschrittsbalken. Nur Fehlendes wird übertragen, „Anhalten“ und erneut „Kopieren“
  setzt fort. Ziele (änderbar): `~/iCloud Drive (Kopie)` und `~/Bilder/iCloud-Fotos`. Fotos kommen aus dem Album
  „All Photos“ der eigenen Mediathek (`PrimarySync`), samt Live-Photo-Videos; iCloud selbst bleibt unverändert.
  Jeder Kopierlauf nutzt eine eigene Kopie der rclone-Konfiguration, damit er der Sitzung des Einhängens nicht
  in die Quere kommt.
- **30 Tage:** Apples Vertrauens-Token gilt 30 Tage. `rekindle-icloud-check.timer` erinnert 3 Tage vorher einmal
  am Tag. Meldet rclone vorher schon, dass Apple neu anmelden will („trust token expired“, PCS, Bedingungen),
  merkt sich die App das, hängt nicht mehr ein (keine Anmeldeversuche im Minutentakt) und zeigt „Neu anmelden“.
- **Abmelden:** Dienst aus, Favorit weg, Konfiguration, Passwort und rclone-Zwischenspeicher gelöscht. Kopien
  bleiben.

Dateien: `~/.config/rekindle/icloud.json` (Apple-ID, Anmeldedatum, Ziele), `~/.config/rekindle/icloud-rclone.conf`,
`~/.local/state/rekindle/icloud-state.json`, `icloud-copy-drive.json`, `icloud-copy-photos.json` und das
Protokoll `icloud.log`.

Kommandozeile: `rekindle-icloud --status`, `--copy drive|photos [ZIEL]`, `--sign-out`, `--mount`, `--check`.
Seite zum Testen: `REKINDLE_ICLOUD_PAGE=login|code|status`. Zum Testen ohne Apple: `REKINDLE_ICLOUD_RCLONE`
(anderes rclone), in `icloud-rclone.conf` `[icloud]`/`[icloud-photos]` als `type = alias` auf lokale Ordner.

Grenzen (Stand Dezember 2026): rclone stuft das Backend als experimentell ein; Apple hat 2026 die Anmeldung
mehrmals geändert (z. B. Push-Code seit iOS 26.4). Konten nur mit Passkey/Sicherheitsschlüssel gehen nicht,
App-spezifische Passwörter auch nicht. Bricht etwas, zuerst ein neueres rclone versuchen (siehe
`packages/rclone/README.md`). Noch nicht im ISO (`tools/build-iso.sh`), bis es auf echter Hardware getestet ist.
