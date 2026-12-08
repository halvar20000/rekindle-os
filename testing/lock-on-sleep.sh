#!/bin/bash
# Rekindle: Bildschirm vor dem Ruhezustand sperren (Deckel zu = gesperrt)
# Rueckgaengig: sudo systemctl disable --now rekindle-lock-on-sleep.service
set -e
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }

cat > /etc/systemd/system/rekindle-lock-on-sleep.service <<'EOF'
[Unit]
Description=Rekindle: Bildschirm vor dem Ruhezustand sperren
Before=sleep.target

[Service]
Type=oneshot
ExecStart=/usr/bin/loginctl lock-sessions
# dem Sperrbildschirm Zeit zum Zeichnen geben, damit nach dem Aufklappen nichts aufblitzt
ExecStart=/usr/bin/sleep 1

[Install]
WantedBy=sleep.target
EOF

systemctl daemon-reload
systemctl enable rekindle-lock-on-sleep.service
echo "Eingerichtet."

# Info fuer die Paketierung (Anmeldebildschirm cutefish-dm und PAM)
OUT=/mnt/server/Projects/os/testing/pam-13-2.txt
{
  echo "== /etc/pam.d =="; ls /etc/pam.d
  for f in /etc/pam.d/cutefish* /etc/pam.d/sddm*; do
    [ -f "$f" ] && { echo "== $f =="; grep -v '^#' "$f" | grep -v '^$'; }
  done
  echo "== common-auth =="; grep -v '^#' /etc/pam.d/common-auth | grep -v '^$'
} > "$OUT" 2>&1 && echo "PAM-Info gespeichert: $OUT"
