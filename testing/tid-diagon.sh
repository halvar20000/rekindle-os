#!/bin/bash
# Diagnose-Protokollierung von t1bridge einschalten (keine Geheimdaten, redigiert)
install -d -m755 /etc/t1bridge
echo 'T1BRIDGE_DIAGNOSTICS=1' > /etc/t1bridge/diagnostics.conf; chmod 644 /etc/t1bridge/diagnostics.conf
systemctl stop t1-touchid-auth.service 2>/dev/null
date --iso-8601=seconds > /root/tid-diag-start
echo "Diagnose an. Jetzt EINMAL im Desktop-Terminal: fprintd-enroll -f right-index-finger"
