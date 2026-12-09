# rekindle-facetimehd

FaceTime-HD-Kamera der Macs 2013–2015 (PCIe-Gerät 14e4:1570).

- `rekindle-facetimehd-dkms`: Treiber [patjak/facetimehd](https://github.com/patjak/facetimehd) (GPL-2.0, Stand 4159eef) als DKMS,
  `bdc_pci` wird gesperrt. Kompiliert gegen Debian 6.12.121 und 7.3.4.
- `rekindle-facetimehd-firmware`: Die Firmware gehört Apple und liegt deshalb **nicht** im Paket. Der Installer
  ([patjak/facetimehd-firmware](https://github.com/patjak/facetimehd-firmware), GPL-2.0, Stand 961774d) lädt bei der Installation
  nur die nötigen ~18 MB aus Apples macOS-10.12.6-Update (HTTP-Range-Anfragen an updates.cdn-apple.com), prüft alles per SHA-256
  und legt Firmware 5.60.0 plus Sensor-Kalibrierdateien nach `/usr/lib/firmware/facetimehd`.
  Ohne Internet: später `sudo dpkg-reconfigure rekindle-facetimehd-firmware`.

Neue Quellen: `src/` aus patjak/facetimehd (`*.c *.h Makefile LICENSE`) ersetzen, Version erhöhen.
