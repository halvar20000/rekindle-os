# rekindle-hwsetup

Läuft einmal nach der Installation (`rekindle-hwsetup.service`, nicht im Live-System, wiederholt sich alle 5 min bis Netz da ist) und richtet die Hardware-Unterstützung passend zum Modell ein.

| Modell (DMI `product_name`) | Pakete |
|---|---|
| MacBookPro13,1–3 / 14,1–3 (T1) | Kernel aus `trixie-backports`, `rekindle-mac-t1`, `rekindle-touchbar-t1`, `rekindle-sound-cs8409-dkms` |
| T2-Macs (MacBookPro15/16, MacBookAir8/9, Macmini8, iMac20, iMacPro1, MacPro7) | `rekindle-mac-t2` (t2linux-Quellen), dann `linux-t2`, `apple-t2-audio-config`, `apple-firmware-script`, `tiny-dfr`, für Touch ID `fprintd`, `libpam-fprintd`, `t2-touchid` |
| andere Intel-Macs | `rekindle-mac-legacy` |
| FaceTime HD (PCIe `14e4:1570`) | `rekindle-facetimehd-dkms`, `rekindle-facetimehd-firmware` |
| Apple Silicon M1/M2 (Gerätebaum `apple,j…`) | nur Mac-Tastatur; MacBook Pro 13" mit Touch Bar (`j293`, `j493`) zusätzlich `tiny-dfr`. Kernel, Grafik, Ton, Firmware: Debian Bananas |
| kein Apple-Gerät | `rekindle-keys pc` |

`sudo rekindle-hwsetup --plan` zeigt, was erkannt würde; `--force` führt es erneut aus. Log: `/var/log/rekindle-hwsetup.log`. Danach meldet eine Benachrichtigung, dass ein Neustart nötig ist.
