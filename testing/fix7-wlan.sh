#!/bin/bash
# Kernel 7: IOMMU blockiert den WLAN-Chip (DMAR-Fehler bei 02:00.0) -> intel_iommu=off setzen.
set -e
F=/etc/default/grub
if grep -q 'intel_iommu=off' "$F"; then
  echo "intel_iommu=off ist schon gesetzt."
else
  sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 intel_iommu=off"/' "$F"
fi
grep '^GRUB_CMDLINE_LINUX_DEFAULT' "$F"
update-grub 2>&1 | tail -3
echo "Fertig. Jetzt neu starten: sudo reboot"
