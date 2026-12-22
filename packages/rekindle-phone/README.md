# rekindle-phone

App **Handy** / **Phone** (Apps → Handy): verbindet Android-Handys mit dem Mac. Technik: der KDE-Connect-Dienst
`kdeconnectd` (Debian-Paket `kdeconnect`), den die App über D-Bus steuert (`org.kde.kdeconnect`,
`/modules/kdeconnect`). Die eigenen Fenster von KDE Connect sieht der Nutzer nicht. Konzept: Handy-Integration
(Android-App, Galaxy Watch, Entsperren) siehe Thread „Android-Handy nahtlos mit Rekindle verbinden“.

- **Koppeln:** QR-Code führt zur App auf dem Handy (bis die Rekindle-App für Android fertig ist: „KDE Connect“ aus
  dem Play Store, Adresse änderbar mit `REKINDLE_PHONE_APP_URL`). Handys im selben WLAN erscheinen unter „Handys in
  der Nähe“ → **Verbinden**, auf beiden Seiten steht derselbe Code. Fragt das Handy an, erscheint oben eine Karte
  mit **Verbinden/Ablehnen**; `rekindle-phone --watch` (Autostart) öffnet die App dafür von selbst.
- **Pro Handy:** Verbunden/Nicht in der Nähe, Akku, **Dateien senden …**, Dateien auf die Karte **ziehen**,
  **Zwischenablage senden**, **Klingeln lassen**, **Dateien auf dem Handy** (SFTP über `sshfs`, öffnet im
  Dateimanager), **Trennen**.
- **Vom Handy:** Dateien und Fotos (Teilen → KDE Connect) landen in `~/Downloads`. Mitteilungen des Handys zeigt
  `kdeconnectd` als normale Mitteilungen (org.freedesktop.Notifications) an. Zwischenablage vom Mac zum Handy geht
  automatisch; vom Handy zum Mac über die Kachel bzw. „Zwischenablage senden“ in der App, weil Android 10+ das
  Lesen im Hintergrund verbietet.
- **Dateimanager:** Eintrag „An Handy senden“ (`rekindle-phone-send.desktop`, NoDisplay) für „Öffnen mit“,
  ruft `rekindle-phone --send DATEI…` auf (schickt ans erste verbundene Handy, sonst Mitteilung + App).
- **Ausgeblendet:** postinst lenkt die Menüeinträge `org.kde.kdeconnect.app`, `-settings`, `.sms` und `.nonplasma`
  per `dpkg-divert` nach `/usr/share/rekindle/phone/hidden/` um (postrm stellt sie wieder her). Der Dienst selbst
  startet über seinen eigenen Autostart-Eintrag bzw. D-Bus-Aktivierung.

Kommandozeile: `rekindle-phone --list` (Geräte als JSON), `--send DATEI…`, `--watch`. Oberfläche ohne Handy
testen: `REKINDLE_PHONE_DEMO=zustand.json rekindle-phone` (Aufbau wie `--list`).

Noch offen: eigene Rekindle-App für Android (Fork von KDE Connect Android, Play Store), Entsperren mit Handy
(Fingerabdruck) und Galaxy Watch (automatisch am Handgelenk) per PAM-Modul, „An Handy senden“ direkt im
Teilen-Menü von Files.
