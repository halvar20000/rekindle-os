# rekindle-sound-cs8409

Ton (Lautsprecher, Kopfhörer, Mikrofon) für MacBook Pro 2016/17 mit Cirrus CS8409 unter Kernel 7.3,
als DKMS-Paket. Die Quellen in `src/` sind `sound/hda` aus Linux 7.3.4 mit den Apple-Anpassungen von
[davidjo/snd_hda_macbookpro](https://github.com/davidjo/snd_hda_macbookpro) (Commit 1931615), so vorbereitet,
wie es dessen `install.cirrus.driver.sh` tut, aber ohne Download beim Installieren. Lizenz: GPL-2.0.

Das Modul baut nur für Kernel 7.3.x. Für eine neue Kernelreihe `bash prepare-source.sh <version>` ausführen,
`BUILD_EXCLUSIVE_KERNEL` und Version anpassen, neu bauen. Für Kernel 6.12 gibt es weiter das ältere
DKMS-Paket von davidjo (Zweig vor 6.17).
