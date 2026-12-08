# MacBookPro13,2: Touch Bar als Display (T1, Konfiguration 2)

Grundlage: github.com/Seborider/mbp-t1-touchbar (GPL-2.0/MIT), übertragen auf Debian 13 + Cutefish.
Voraussetzung: Kernel ≥ 6.15 → Debian trixie-backports.

## Schritt 1: Backports-Kernel (6.12 bleibt als Rückfall im Bootmenü)

```bash
# Bootmenü sichtbar machen (5 s), damit man 6.12 wählen kann
sudo sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=5/' /etc/default/grub
grep -q '^GRUB_TIMEOUT_STYLE' /etc/default/grub && sudo sed -i 's/^GRUB_TIMEOUT_STYLE=.*/GRUB_TIMEOUT_STYLE=menu/' /etc/default/grub || echo 'GRUB_TIMEOUT_STYLE=menu' | sudo tee -a /etc/default/grub
sudo update-grub

# trixie-backports einschalten
sudo tee /etc/apt/sources.list.d/backports.sources > /dev/null <<'SRC'
Types: deb
URIs: http://deb.debian.org/debian
Suites: trixie-backports
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
SRC
sudo apt update
apt list -a linux-image-amd64 2>/dev/null | head

# neuen Kernel + Header installieren (DKMS baut Ton- und Touch-Bar-Treiber automatisch mit)
sudo apt install -y -t trixie-backports linux-image-amd64 linux-headers-amd64 2>&1 | tee ~/kernel-install.log
```

Fehler von DKMS beim Ton- oder Touch-Bar-Treiber sind in diesem Schritt erwartbar und nicht schlimm –
das Protokoll liegt in ~/kernel-install.log.

Neustart → im Bootmenü den neuen Kernel (Standard) starten. Danach:

```bash
uname -r
{ uname -a; echo; dkms status; echo; grep -i -E "dkms|error|fail" ~/kernel-install.log | tail -40; echo;
  aplay -l; ls /dev/video*; ip -br link; cat /sys/bus/usb/devices/1-3/bConfigurationValue; } \
  > /mnt/server/Projects/os/testing/kernel7-13-2.txt 2>&1
```

Rückfall: im Bootmenü „Advanced options for Debian“ → Kernel 6.12.121 wählen.
