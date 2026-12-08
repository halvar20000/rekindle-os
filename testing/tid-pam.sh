#!/bin/bash
# Rekindle Touch ID: PAM wie beim Mac
#  - Anmeldebildschirm (SDDM): nur Passwort (entsperrt auch den Schluesselbund)
#  - sudo, Sperrbildschirm, Admin-Dialoge: Finger, nach 10 s oder Fehlversuch Passwort
# Rueckgaengig: sudo /usr/sbin/pam-auth-update --disable rekindle-touchid
set -e
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }

cat > /usr/share/pam-configs/rekindle-touchid <<'EOF'
Name: Rekindle Touch ID (Fingerabdruck, Login-Bildschirm nur Passwort)
Default: no
Priority: 260
Auth-Type: Primary
Auth:
	[success=1 default=ignore]	pam_succeed_if.so quiet service in sddm:sddm-autologin:cutefish-dm
	[success=end default=ignore]	pam_fprintd.so max-tries=1 timeout=10
EOF

/usr/sbin/pam-auth-update --package --disable fprintd
/usr/sbin/pam-auth-update --package --enable rekindle-touchid

echo "--- /etc/pam.d/common-auth ---"
grep -v '^#' /etc/pam.d/common-auth | grep -v '^$'
echo "--- cutefish-dm nutzt: ---"
grep -n "include\|fprint" /etc/pam.d/cutefish-dm || true
echo "Fertig."
