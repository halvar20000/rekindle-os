# rekindle-touchbar-t1

Touch Bar als echtes Display auf MacBook Pro mit T1-Chip (2016/17, iBridge `05ac:8600`), wie unter macOS:
Medientasten als Standard, F1–F12 mit gedrückter fn-Taste, Escape links. Getestet auf MacBookPro13,2,
Debian-Kernel 7.3.4 (trixie-backports).

| Paket | Inhalt |
|---|---|
| `rekindle-touchbar-t1-dkms` | `appletbdrm` (Display, an die DRM-API von Kernel 7.3 angepasst) und `hid-appletb-bl` (Helligkeit), jeweils mit 05ac:8600; baut nur für Kernel ≥ 7.3 |
| `rekindle-touchbar-t1` | `touchbar-t1.service`: USB-Konfiguration 2, Digitizer an `hid-multitouch` (`MT_CLS_APPLE_TOUCHBAR`), macOS-Aktivierungssequenz; Sitz-Regeln (Touch Bar ist kein Monitor), dpkg-Trigger nach systemd-Updates; Konfiguration `MediaLayerDefault = true`; Sperre der `apple_ib*`-Module (Tastaturmodus von Kernel 6.12) |
| `tiny-dfr` `0.3.5-2+rekindle1` | Debians tiny-dfr mit Patch: erkennt den T1-Digitizer „Apple Inc. iBridge Touchpad“ (Quelle: `packages/tiny-dfr/`) |

Herkunft: [Seborider/mbp-t1-touchbar](https://github.com/Seborider/mbp-t1-touchbar) (Commit 3a00d8d).
Kernelquellen GPL-2.0 (Urheber siehe SPDX-Köpfe der Dateien), Skripte MIT.
Hinweis: Die `.vor-rekindle`-Dateien in `/etc/tiny-dfr/` sind die Konfiguration einer vorherigen Handinstallation.
