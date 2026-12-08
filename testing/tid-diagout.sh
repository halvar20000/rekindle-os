#!/bin/bash
OUT=/mnt/server/Projects/os/testing/tid-diag2-13-2.txt
S=$(cat /root/tid-diag-start)
{ journalctl -b --since "$S" --no-pager -o cat --grep '^t1bridge-diagnostic '
  echo; journalctl -b --since "$S" --no-pager -u t1-touchid-auth -u fprintd -o short-precise | tail -30; } > "$OUT" 2>&1
echo "Gespeichert: $OUT"
