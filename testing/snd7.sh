#!/bin/bash
# Tontreiber (davidjo/snd_hda_macbookpro, master = Kernel >= 6.17) für den laufenden Kernel bauen.
# Aufruf: sudo bash snd7.sh
LOG=/mnt/server/Projects/os/testing/snd7-13-2.txt
exec > >(tee "$LOG") 2>&1
set -x
uname -r
apt-get install -y git wget patch make gcc linux-headers-$(uname -r) >/dev/null
rm -rf /root/snd7 && git clone -q https://github.com/davidjo/snd_hda_macbookpro /root/snd7
cd /root/snd7 && git log -1 --format='%h %ci'
./install.cirrus.driver.sh
depmod -a
find /lib/modules/$(uname -r) -name 'snd-hda-codec-cs8409*'
echo "FERTIG - jetzt neu starten"
