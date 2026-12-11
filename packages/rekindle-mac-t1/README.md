# rekindle-mac-t1

Systemeinstellungen für MacBook Pro mit T1-Chip und Touch Bar (2016/17, MacBookPro13,2 / 13,3 / 14,2 / 14,3).
Getestet auf MacBookPro13,2 mit Debian-Kernel 7.3.4 (trixie-backports) unter Cutefish.

| Bereich | Was das Paket einrichtet |
|---|---|
| Ruhezustand | `s2idle` statt `deep` (S3 hängt beim Aufwachen in der Mac-Firmware); Apple-NVMe ohne D3cold; T1/iBridge weckt nicht |
| Vor/nach dem Schlafen | `rekindle-mac-sleep.service`: CIFS-Freigaben aushängen (sonst scheitert das Einfrieren), WLAN-Treiber `brcmfmac` entladen/neu laden (BCM43602-Firmware überlebt das Aufwachen nicht immer) |
| WLAN | `/etc/modprobe.d/rekindle-brcmfmac.conf`: `roamoff=1` (Firmware wechselt nicht selbst zwischen Zugangspunkten, das macht wpa_supplicant) und `feature_disable=0x82000` (kein Schlüsselaustausch/SAE in der Firmware von 2015). Ohne beides im Mesh-Netz Assoc-Reject 16, Handshake-Timeout 15 und bis zu 30 s bis zur Verbindung; mit beidem im ersten Anlauf (13,2) |
| Tastaturlicht | `rekindle-kbd-sleep.service`: im Ruhezustand aus, danach wie vorher (eigener Dienst mit 5-s-Limit) |
| Sperre | `rekindle-lock-on-sleep.service`: Bildschirm vor dem Ruhezustand sperren |
| Touch ID | PAM-Profil `rekindle-touchid`: Finger für sudo, Sperrbildschirm, Admin-Dialoge (10 s, dann Passwort); Anmeldebildschirm (`cutefish-dm`, `sddm`) nur Passwort, damit der Schlüsselbund entsperrt wird |
| Touch-ID-Daten | `rekindle-t1-import.service`: importiert beim Start einmalig die Apple-Gerätedaten (FDRData aus der EFI-Partition) über `t1bridge-import.service`, solange `/var/lib/t1bridge/machine-data` leer ist; ohne sie bricht jedes Anlernen sofort ab |
| GRUB | Menü 5 s sichtbar (Cutefish versteckt es; Datei `zz-…`, damit sie nach `cutefish-installer.cfg` gelesen wird); `intel_iommu=off` (BCM43602 erzeugt sonst unter Kernel 7 DMAR-Fehler und Hänger) |
| Xorg | Touch Bar (`appletbdrm`) nicht als zusätzlichen Monitor aufnehmen |

Empfiehlt (und zieht damit standardmäßig mit): `rekindle-touchbar-t1` (Touch Bar als Display) und
`rekindle-sound-cs8409-dkms` (Ton unter Kernel 7.3). Touch ID selbst kommt aus `rekindle-t1-touchid`, `fprintd` und `libpam-fprintd`; Finger anlernen geht grafisch mit `rekindle-fingerprint` (Apps → Touch ID)
mit t1bridge-Patches.

Bekannt: Aufklappen allein weckt den Mac nicht (auch nicht mit EC als Weckquelle getestet); ein Tastendruck weckt ihn, das Aufwachen selbst dauert dann ~2 s.
