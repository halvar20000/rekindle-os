# rekindle-release

Systemname „Rekindle OS“ in `/etc/os-release` (gelesen von systemd, `lsb_release`, GRUB, „Über diesen Computer“
und vielen Programmen). Cutefish ersetzt bereits `/usr/lib/os-release` per `dpkg-divert` (Paket
`cutefish-release`, von `cutefish-desktop` benötigt). Deshalb lässt dieses Paket `/usr/lib/os-release` in Ruhe und
legt nur den Symlink `/etc/os-release` (aus `base-files`) per `dpkg-divert` nach `/etc/os-release.vor-rekindle`.

`ID=rekindle`, `ID_LIKE="cutefish debian"`. Skripte, die streng `ID=debian` erwarten, erkennen das System über
`ID_LIKE` als Debian-artig.
