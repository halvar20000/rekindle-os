#!/bin/bash
# Rekindle: Schlüsselbund (Secret Service) prüfen – ohne sudo, ändert nichts.
#   bash testing/keyring-diagnose.sh
echo "== Rechner:   $(cat /sys/class/dmi/id/product_name 2>/dev/null)  ($(. /etc/os-release; echo "$PRETTY_NAME"))"
echo "== Sitzung:   $XDG_SESSION_TYPE / $XDG_CURRENT_DESKTOP   WAYLAND_DISPLAY=$WAYLAND_DISPLAY"
echo "== Live-System: $(grep -qw boot=live /proc/cmdline && echo ja || echo nein)"
echo "== Automatisch anmelden (cutefish-dm/sddm):"
grep -rhs -A3 '^\[Autologin\]' /etc/cutefish-dm.conf /etc/cutefish-dm.conf.d/ /etc/sddm.conf /etc/sddm.conf.d/ 2>/dev/null | grep -i user || echo "   aus"
echo "== Pakete:"
for p in gnome-keyring libpam-gnome-keyring gcr libsecret-tools rekindle-connect; do
  printf '   %-22s %s\n' "$p" "$(dpkg-query -W -f '${Version}' "$p" 2>/dev/null || echo FEHLT)"
done
echo "== PAM-Modul:  $(ls /usr/lib/*/security/pam_gnome_keyring.so 2>/dev/null || echo FEHLT)"
echo "== PAM cutefish-dm:"; grep -n gnome_keyring /etc/pam.d/cutefish-dm 2>/dev/null || echo "   (keine Zeile)"
echo "== Dienst org.freedesktop.secrets:"
busctl --user status org.freedesktop.secrets 2>/dev/null | grep -E '^(PID|Comm|CommandLine)=' || echo "   läuft nicht"
pgrep -a gnome-keyring || echo "   kein gnome-keyring-daemon"
echo "== Schlüsselbunde (~/.local/share/keyrings):"; ls -la ~/.local/share/keyrings 2>/dev/null || echo "   keiner"
echo "== Standard-Schlüsselbund und Zustand:"
DEF=$(busctl --user call org.freedesktop.secrets /org/freedesktop/secrets org.freedesktop.Secret.Service ReadAlias s default 2>&1)
echo "   default -> $DEF"
for c in $(busctl --user tree org.freedesktop.secrets 2>/dev/null | grep -o '/org/freedesktop/secrets/collection/[a-z0-9_]*$' | sort -u); do
  echo "   $c  gesperrt: $(busctl --user get-property org.freedesktop.secrets "$c" org.freedesktop.Secret.Collection Locked 2>&1)"
done
echo "== Test speichern (ein Fenster kann nach einem Passwort fragen):"
if echo -n test | timeout 90 secret-tool store --label "Rekindle Test" service rekindle-test account test 2>/tmp/kr-err; then
  echo "   speichern ok, lesen: $(secret-tool lookup service rekindle-test account test)"
  secret-tool clear service rekindle-test account test
else
  echo "   FEHLER ($?): $(cat /tmp/kr-err)"
fi
echo "== Journal (Schlüsselbund, diese Anmeldung):"
journalctl --user -b --no-pager 2>/dev/null | grep -iE 'keyring|gcr|secret|rekindle-connect' | tail -n 15
