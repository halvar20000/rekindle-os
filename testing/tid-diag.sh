#!/bin/bash
# Touch-ID-Diagnose -> Server (privat, nicht ins Repo)
OUT=/mnt/server/Projects/os/testing/tid-diag-13-2.txt
{
t1bridge status
echo; ls -l /run/t1bridge/ /var/lib/t1bridge/touch-id/
echo; systemctl status t1-touchid-auth.service t1bridge-keybag.service 't1-xart-storage@*' --no-pager 2>&1 | grep -v "^ *$" | head -40
echo; journalctl -b -u t1-touchid-auth -u fprintd -u t1bridge-keybag -u 't1-xart-storage@*' -u 't1-ncm-ready@*' --no-pager | tail -120
echo; journalctl -b -k --no-pager | grep -i -E "1-3|ncm|8600" | tail -20
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
