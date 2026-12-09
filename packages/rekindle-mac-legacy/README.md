# rekindle-mac-legacy

Anpassungen für Intel-Macs ohne T1/T2 (getestet: MacBookPro11,5, Mid 2015).

| Was | Datei | Grund |
|---|---|---|
| Bluetooth ohne USB-Energiesparen | `/usr/lib/modprobe.d/rekindle-btusb.conf` | BCM20702 (05ac:8290) hing beim Start: `hci0: command 0x0c03 tx timeout`, `BCM: Reset failed (-110)`. Nach einmaligem Ausschalten (Strom weg) und mit dieser Einstellung startet er zuverlässig, auch nach Neustart. |
| GRUB-Menü sichtbar (5 s) | `/etc/default/grub.d/zz-rekindle-legacy.cfg` | Cutefish versteckt das Menü |
| `alsa-utils` | Abhängigkeit | Ton (CS4208) |

Hängt Bluetooth trotzdem einmal: Mac ganz ausschalten (nicht Neustart), 10 s warten; notfalls SMC-Reset.
