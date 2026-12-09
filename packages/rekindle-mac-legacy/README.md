# rekindle-mac-legacy

Anpassungen für Intel-Macs ohne T1/T2 (getestet: MacBookPro11,5, Mid 2015).

| Was | Datei | Grund |
|---|---|---|
| Bluetooth ohne USB-Energiesparen | `/usr/lib/modprobe.d/rekindle-btusb.conf` | BCM20702 (05ac:8290) hing beim Start: `hci0: command 0x0c03 tx timeout`, `BCM: Reset failed (-110)`. Nach einmaligem Ausschalten (Strom weg) und mit dieser Einstellung startet er zuverlässig, auch nach Neustart. |
| Bluetooth sauber abmelden | `rekindle-bt-shutdown.service`, `/usr/lib/rekindle/bt-off` (auch im Ruhezustand) | Der Chip hing trotz abgeschaltetem Energiesparen nach einem Neustart erneut; wird er vorher ausgeschaltet und btusb entladen, startet er sauber |
| GRUB-Menü sichtbar (5 s) | `/etc/default/grub.d/zz-rekindle-legacy.cfg` | Cutefish versteckt das Menü |
| `alsa-utils` | Abhängigkeit | Ton (CS4208) |
| Ruhezustand | `rekindle-mac-sleep.service` → `/usr/lib/rekindle/mac-sleep` | CIFS-Freigaben trennen (sonst „Freezing … failed“ bzw. Hänger), brcmfmac entladen/laden (BCM43602 kommt sonst nicht zurück) |
| Freigaben nach Start/Aufwachen | `rekindle-netmount.service` → `/usr/lib/rekindle/netmount` | bindet CIFS-Einträge aus fstab ein, wiederholt alle 10 s bis zu 10 min (Tailscale braucht nach dem Start einige Sekunden) |
| Tastaturlicht im Ruhezustand aus | `rekindle-kbd-sleep.service` | bleibt sonst im Ruhezustand an; Wert wird gemerkt und danach wiederhergestellt |
| Sperre beim Einschlafen | `rekindle-lock-on-sleep.service` | wie bei rekindle-mac-t1 |

Hängt Bluetooth trotzdem einmal: Mac ganz ausschalten (nicht Neustart), 10 s warten; notfalls SMC-Reset.
