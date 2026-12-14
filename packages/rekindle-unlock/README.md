# rekindle-unlock

Entsperrt den Sperrbildschirm mit dem gekoppelten Android-Handy (Rekindle-App) oder der Galaxy Watch.

- `rekindle-unlockd` (systemd-Benutzerdienst): TLS-Port 1765 mit dem KDE-Connect-Zertifikat des Macs. Die Rekindle-App
  verbindet sich, weist sich mit ihrem Kopplungsschlüssel aus (Unterschrift über eine Zufallszahl) und bekommt bei
  gesperrtem Bildschirm eine Anfrage. Sie antwortet automatisch, wenn die Uhr am Handgelenk entsperrt ist, sonst nach
  Fingerabdruck. Jede Freigabe ist unterschrieben: `rekindle-unlock-v1|<Mac-ID>|<Zufallszahl>|watch|phone`.
- `pam-helper` (pam_exec im Dienst `cutefish-auth-fingerprint`, nur Sperrbildschirm) fragt den Dienst über
  `$XDG_RUNTIME_DIR/rekindle-unlock.sock`.
- `~/.config/rekindle/unlock-nearby` existiert, solange mindestens ein Handy mit Rekindle-App bekannt ist. Nur dann
  zeigt der Sperrbildschirm „Handy, Uhr oder Passwort“ (Patch `rekindle-nearby-unlock` im Compositor).
- Ausschalten: in `~/.config/rekindle/unlock.json` `"enabled": false` setzen.

Anmeldung nach dem Neustart, sudo und Administrator-Dialoge bleiben beim Passwort.
