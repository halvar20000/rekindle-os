#!/bin/bash
# Rekindle: Was steckt in cutefish-release, wer braucht es? -> release-13-2.txt (ohne sudo)
OUT=/mnt/server/Projects/os/testing/release-13-2.txt
{
  echo "== Inhalt"; dpkg -L cutefish-release
  echo "== Steuerdaten"; dpkg -s cutefish-release | grep -E "^(Version|Depends|Recommends|Provides|Conflicts|Replaces|Breaks)"
  echo "== Wer braucht es"; apt-cache rdepends --installed cutefish-release
  echo "== Skripte"; for s in preinst postinst prerm postrm; do f=/var/lib/dpkg/info/cutefish-release.$s; [ -f $f ] && { echo "-- $s"; cat $f; }; done
  echo "== lsb-release-Quelle"; ls -la /usr/bin/lsb_release; head -5 /usr/bin/lsb_release
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
