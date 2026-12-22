# rekindle-mac-t2

Einstellungen für Macs mit T2-Chip (MacBookPro15/16, MacBookAir8/9, Macmini8, iMac20, iMacPro1, MacPro7).
Wird von `rekindle-hwsetup` installiert; danach kommen `linux-t2`, `apple-t2-audio-config`,
`apple-firmware-script` und `tiny-dfr` aus den Quellen von [t2linux](https://wiki.t2linux.org).

| Datei | Zweck |
|---|---|
| `/etc/apt/sources.list.d/rekindle-t2linux.sources` | Paketquellen [t2-ubuntu-repo](https://github.com/AdityaGarg8/t2-ubuntu-repo) (gemeinsam + `trixie`) |
| `/usr/share/keyrings/rekindle-t2linux.gpg` | Schlüssel `9F98 73A5 66A7 3E27 CFF0 294F E2E4 9611 4ACD BFD4` (Aditya Garg) |
| `/etc/apt/preferences.d/rekindle-t2linux.pref` | `tiny-dfr` aus dem Rekindle-Archiv bevorzugen (Fn über keyd) |
| `/etc/default/grub.d/zz-rekindle-t2.cfg` | `intel_iommu=on iommu=pt pm_async=off`, GRUB-Menü sichtbar |
| `/etc/modules-load.d/rekindle-t2.conf` | `t2bce_vhci` beim Start laden |
| `/etc/tiny-dfr/config.toml` | Touch Bar wie am Mac: Medientasten als Standard, F1–F12 mit gedrückter fn-Taste |
| `rekindle-touchbar-retry.service` | startet die Touch-Bar-Anzeige nach, wenn `appletbdrm` beim Start mit `-110` abbricht (Treibersuche erneut, Modul neu laden, als letztes Mittel USB-Reset der Touch Bar), dann `tiny-dfr`; dazu `99-rekindle-t2-touchbar.rules` (tiny-dfr startet, sobald die Anzeige erscheint). Log: `journalctl -u rekindle-touchbar-retry` |
| `rekindle-kbd-illum.service` | Tastaturbeleuchtung heller/dunkler (Touch-Bar-Tasten `IllumUp`/`IllumDown`) in 16 Stufen; Cutefish kennt diese Tasten nicht (`/usr/lib/rekindle/kbd-illum`, Log: `journalctl -u rekindle-kbd-illum`) |
| `rekindle-t2-firmware.service` | holt unter dem T2-Kernel einmalig WLAN-/Bluetooth-Firmware aus macOS (`get-apple-firmware -i get_from_macos`), Log `/var/log/rekindle-t2-firmware.log` |
| `/usr/share/pam-configs/rekindle-touchid` | Touch ID für sudo, Sperrbildschirm, Admin-Dialoge (10 s, dann Passwort); Anmeldebildschirm nur Passwort (wie T1) |
| `kait2en-t2-touchid.service.d/50-rekindle.conf`, `/usr/lib/rekindle/t2-touchid-start` | t2-touchid ordnet die macOS-Finger dem ersten normalen Konto zu (außer in `/etc/kait2en/t2-touchid.conf` (muss es nicht geben) steht ein Benutzer) |
| `rekindle-touchid-hint.service` (`/usr/lib/rekindle/touchid-hint`) | Wartet t2-touchid auf einen Finger, legt es `/run/rekindle-touchbar/touchid` an; tiny-dfr (ab +rekindle4) zeigt dann „Mit Touch ID bestätigen“ und einen Pfeil zum Sensor |
| `50-rekindle-t2.preset` | t2-touchid-Dienst wird eingeschaltet |

Das ISO (`tools/build-iso.sh`, abschaltbar mit `T2=0`) bringt das Kernel-Image `linux-image-*-t2-trixie`,
`apple-t2-audio-config` und `apple-firmware-script` schon mit und hat den Boot-Eintrag „T2-Mac“. Auf anderen
Rechnern entfernt `rekindle-hwsetup` diesen Kernel nach der Installation wieder.

Optional für besseren Klang: `sudo apt install t2-dsp` (stellt auf PipeWire-Filter um, ungetestet mit Cutefish).

Touch ID: Finger in macOS anlernen; `rekindle-hwsetup` installiert dafür `t2-touchid` aus dem Archiv von t2linux. Selbst bauen (nur falls das Paket dort einmal fehlt): [`rekindle-t2-touchid`](../rekindle-t2-touchid/README.md).
