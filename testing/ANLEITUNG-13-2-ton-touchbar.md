# MacBookPro13,2 unter Cutefish: Ton, Touch Bar, Kamera

Stand 2026-12-08, Kernel Debian 13 `6.12.x+deb13-amd64`. Alle Befehle im Terminal unter Cutefish.
Freigabe vorher einbinden:

```bash
sudo mount -t cifs //DEIN-SERVER/FREIGABE /mnt/server -o username=DEIN-NAME,vers=3.1.1,sec=ntlmssp,uid=$(id -u),gid=$(id -g)
```

## 0. System aktualisieren (Kernel und Quellpaket müssen dieselbe Version haben)

```bash
sudo apt update && sudo apt full-upgrade -y
sudo reboot
```

## 1. Ton (CS8409) – davidjo-Treiber mit Debian-Korrektur

✅ 2026-12-08 auf 13,2 erfolgreich (Kernel 6.12.121-1, PR #194 + snd-jacktbl-6.12.121.patch).

Hintergrund: Das Installationsskript baut unter Debian gegen den Kernel-Quellcode 6.12.0 statt gegen
den laufenden 6.12.x. Dadurch stürzt der Treiber beim Booten ab („NX-protected page“, wireplumber).
Upstream: Issue davidjo/snd_hda_macbookpro#193, Korrektur PR #194.

```bash
sudo apt install -y build-essential dkms git wget patch alsa-utils linux-headers-$(uname -r) linux-source-6.12
uname -v                              # Version merken, z. B. 6.12.118-1
dpkg -l linux-source-6.12 | tail -1   # muss dieselbe Version zeigen

cd ~/snd_hda_macbookpro 2>/dev/null || { git clone https://github.com/davidjo/snd_hda_macbookpro.git ~/snd_hda_macbookpro && cd ~/snd_hda_macbookpro; }
sudo ./install.cirrus.driver.sh -r    # alten, fehlerhaften Build entfernen
sudo chown -R $USER: ~/snd_hda_macbookpro && git checkout -- .
git fetch origin pull/194/head:fix194 && git checkout fix194
# Debian-Kernel >= 6.12.121: jacktbl ist eine verkettete Liste -> Rekindle-Patch einspielen
git apply /mnt/server/Projects/os/testing/snd-jacktbl-6.12.121.patch && echo "Patch OK"
sudo rm -rf build
sudo ./install.cirrus.driver.sh -i    # im Protokoll muss stehen: Using /usr/src/linux-source-6.12.tar.xz
sudo reboot
```

Nach dem Neustart, **Lautstärke zuerst niedrig**:

```bash
aplay -l
speaker-test -c2 -t wav -l1
sudo dmesg | grep -i -E "Oops|BUG:|NX-protected" || echo "kein Absturz"
```

## 2. Touch Bar + Kamera + Umgebungslicht (T1/iBridge)

Treiber: F13-Kr1pt0n/macbook-pro-touchbar-driver (GPL-2.0), Module `apple-ibridge`, `apple-ib-tb`,
`apple-ib-als`. Unterstützt Kernel < 6.15 mit der alten Logik, also auch Debian 6.12.
Bei 2016er-Modellen hängt die Kamera am T1 und erscheint erst mit `apple-ibridge`.

```bash
sudo apt install -y dkms build-essential linux-headers-$(uname -r) git
git clone https://github.com/F13-Kr1pt0n/macbook-pro-touchbar-driver.git ~/touchbar-driver
sudo mkdir -p /usr/src/appleibridge-0.1
sudo cp -r ~/touchbar-driver/. /usr/src/appleibridge-0.1
sudo dkms add -m appleibridge -v 0.1
sudo dkms build -m appleibridge -v 0.1
sudo dkms install -m appleibridge -v 0.1

sudo modprobe apple-ibridge && sudo modprobe apple-ib-tb && sudo modprobe apple-ib-als
```

Prüfen:

```bash
lsmod | grep -E "apple_ib"
sudo dmesg | grep -i -E "ibridge|apple-ib|appletb" | tail -20
ls /dev/video*                 # Kamera
lsusb | grep -i apple
```

Erwartung: Touch Bar zeigt Esc + F-Tasten (bzw. Medientasten, mit fn umschaltbar), `/dev/video0` existiert.

Wenn es funktioniert, beim Start automatisch laden:

```bash
printf 'apple-ibridge\napple-ib-tb\napple-ib-als\n' | sudo tee /etc/modules-load.d/apple-touchbar.conf
sudo update-initramfs -u
```

**Wichtig (Debian 13):** Die usbmuxd-Regel schaltet den T1 nach ~8 s in Konfiguration 3 (Recovery) →
Touch Bar aus, keine Kamera. Eigene Regel ohne iBridge anlegen (✅ 2026-12-08 auf 13,2 bestätigt):

```bash
printf 'apple-ibridge\napple-ib-tb\napple-ib-als\n' | sudo tee -a /etc/initramfs-tools/modules
sudo update-initramfs -u
sed 's#|5ac/8600/\*##g' /lib/udev/rules.d/39-usbmuxd.rules | sudo tee /etc/udev/rules.d/39-usbmuxd.rules > /dev/null
grep -c 8600 /etc/udev/rules.d/39-usbmuxd.rules   # muss 0 sein
sudo reboot
cat /sys/bus/usb/devices/1-3/bConfigurationValue    # muss 1 sein
```

Optionen (falls nötig): `apple-ib-tb` hat `fnmode`, `idle_timeout`, `dim_timeout`, `tb_mode`.
Anzeigen mit `modinfo apple-ib-tb | grep parm`.

## 3. Ruhezustand

Deckel zu, 1 Minute warten, Deckel auf. Danach prüfen: Bild, WLAN, Trackpad, Touch Bar, Ton.
Bei Problemen: `journalctl -b -k | tail -80` auf die Freigabe kopieren.

## Ergebnisse zurück auf den Server

```bash
sudo dmesg > /mnt/server/Projects/os/testing/dmesg-13-2-$(date +%Y%m%d-%H%M).txt
bash ~/mac-hw-check.sh && cp ~/mac-hw-check-*.md /mnt/server/Projects/os/testing/
```
