# rekindle-fingerprint

App **Touch ID** (Apps → Touch ID): Fingerabdrücke grafisch anlernen, testen und einzeln entfernen.
Spricht direkt mit `fprintd` über D-Bus (`net.reactivated.Fprint`), funktioniert also mit Touch ID am T1-Mac
(`rekindle-t1-touchid`) und mit jedem anderen von libfprint unterstützten Sensor.

- Anlernen: Finger wählen, mehrmals auflegen; Fortschrittsbalken nach `num-enroll-stages`.
- Polkit fragt beim Anlernen/Löschen einmal nach dem eigenen Passwort (`net.reactivated.fprint.device.enroll`, `auth_self_keep`).
- Das Gerät wird nur während eines Vorgangs belegt, damit Sperrbildschirm und sudo es sonst nutzen können.
- T1: Das allererste Anlernen scheitert oft sofort mit „prepare device keybag failed“ (der Chip legt seinen Schlüsselbund an); die App wiederholt dann einmal still.
- T2-Macs (`t2-touchid`): Knopf „Hinzufügen“ ausgeblendet, Finger werden in macOS angelegt.
- Kein Sensor: Hinweis auf `sudo rekindle-hwsetup --force`.

Wird von `rekindle-mac-t1` empfohlen und kommt damit auf T1-Macs automatisch mit.
