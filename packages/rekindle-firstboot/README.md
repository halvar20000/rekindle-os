# rekindle-firstboot

Ersteinrichtung beim ersten Start eines vorinstallierten Rekindle-Abbilds (Apple Silicon, `tools/build-asahi-image.sh`),
wie der Einrichtungsassistent eines neuen Macs: Sprache, Tastatur, Zeitzone, WLAN, Benutzerkonto und Computername.

- `rekindle-firstboot.service` läuft nur, wenn `/var/lib/rekindle/firstboot-pending` existiert (legt
  `tools/asahi-setup.sh --image` an), vor dem Anmeldebildschirm, als root in `cage` auf tty1.
- Nach der Wahl der Tastatur startet `cage` neu (`files/run`, Rückgabewert 3), damit Passwörter mit der richtigen
  Belegung getippt werden. Die Belegung steht danach in `/etc/default/keyboard`, die der Cutefish-Compositor liest.
- Am Ende: Locale erzeugen, Zeitzone, Konto (Gruppe sudo usw.), Computername, root-Anmeldung sperren, Markierung
  löschen. Danach startet der Anmeldebildschirm.
- Auf großen Bildschirmen (ab 2400 Pixel Breite) stellt es per `wlr-randr` doppelte Größe ein.
- Ausprobieren ohne Änderungen am System: `REKINDLE_FIRSTBOOT_DEMO=1 /usr/lib/rekindle-firstboot/rekindle-firstboot`
