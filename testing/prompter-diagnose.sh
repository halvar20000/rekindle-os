#!/bin/bash
# Rekindle: Warum erscheint das Passwortfenster des Schlüsselbunds (gcr-prompter) nicht?
#   bash testing/prompter-diagnose.sh            # alle drei Durchgänge
#   bash testing/prompter-diagnose.sh wayland    # nur einer: auto | wayland | x11
# Ohne sudo. Der login-Schlüsselbund bleibt unberührt: Jeder Durchgang lässt den Schlüsselbund-Dienst
# einen NEUEN Test-Schlüsselbund anlegen, das öffnet das Fenster „Neues Passwort wählen“.
# Ist es sichtbar: einfach „Abbrechen“ klicken. Nach 20 s bricht das Skript ohnehin selbst ab.
# Ergebnis landet zusätzlich in ~/prompter-diagnose.txt
MODES=${*:-auto wayland x11}
OUT=~/prompter-diagnose.txt
exec > >(tee "$OUT") 2>&1
WD=(org.cutefish.WindowDebug1 /org/cutefish/WindowDebug1 org.cutefish.WindowDebug1)

echo "== $(date '+%F %T')  $(cat /sys/class/dmi/id/product_name 2>/dev/null)  ($(. /etc/os-release; echo "$PRETTY_NAME"))"
printf '== Pakete: '; for p in gcr libgtk-3-0t64 gnome-keyring cutefish-compositor; do
  printf '%s=%s  ' "$p" "$(dpkg-query -W -f '${Version}' "$p" 2>/dev/null || echo FEHLT)"; done; echo
echo "== Aktivierungs-Umgebung (systemd --user):"
systemctl --user show-environment 2>/dev/null | grep -E '^(WAYLAND_DISPLAY|DISPLAY|XAUTHORITY|GDK_BACKEND|XDG_CURRENT_DESKTOP|XDG_SESSION_TYPE)=' | sed 's/^/   /'
echo "== D-Bus-Dienstdatei SystemPrompter:"
grep -Hs . /usr/share/dbus-1/services/org.gnome.keyring.SystemPrompter.service \
  ~/.local/share/dbus-1/services/org.gnome.keyring.SystemPrompter.service 2>/dev/null | sed 's/^/   /'

# Python: neuen Schlüsselbund anfordern -> Prompt; nach $1 s wieder verwerfen, dann aufräumen.
prompt_py() {
python3 - "$1" <<'PY'
import sys, gi
from gi.repository import Gio, GLib
wait = int(sys.argv[1])
bus = Gio.bus_get_sync(Gio.BusType.SESSION)
def call(path, iface, method, args, rtype=None):
    return bus.call_sync("org.freedesktop.secrets", path, iface, method, args,
                         GLib.VariantType(rtype) if rtype else None, 0, 10000, None)
props = {"org.freedesktop.Secret.Collection.Label": GLib.Variant("s", "Rekindle Prompt-Test")}
coll, prompt = call("/org/freedesktop/secrets", "org.freedesktop.Secret.Service", "CreateCollection",
                    GLib.Variant("(a{sv}s)", (props, "")), "(oo)").unpack()
if prompt == "/":
    print("   Kein Prompt nötig (Sammlung direkt angelegt):", coll)
else:
    loop = GLib.MainLoop(); result = {}
    def done(conn, sender, path, iface, sig, params):
        result["dismissed"], result["value"] = params.unpack(); loop.quit()
    bus.signal_subscribe("org.freedesktop.secrets", "org.freedesktop.Secret.Prompt", "Completed",
                         prompt, None, 0, done)
    call(prompt, "org.freedesktop.Secret.Prompt", "Prompt", GLib.Variant("(s)", ("",)))
    print("   Prompt gestartet:", prompt, "- warte bis", wait, "s auf Abbrechen/OK ...", flush=True)
    GLib.timeout_add_seconds(wait, loop.quit); loop.run()
    if result:
        print("   Prompt beendet, abgebrochen =", result["dismissed"])
        if not result["dismissed"]:
            coll = result["value"].unpack()
    else:
        print("   KEINE Antwort in", wait, "s -> Prompt wird verworfen")
        try: call(prompt, "org.freedesktop.Secret.Prompt", "Dismiss", None)
        except Exception as e: print("   Dismiss:", e)
if coll and coll != "/":
    try: call(coll, "org.freedesktop.Secret.Collection", "Delete", None); print("   Test-Schlüsselbund wieder gelöscht")
    except Exception as e: print("   Löschen:", e)
PY
}

for MODE in $MODES; do
  echo; echo "################ Durchgang: $MODE ################"
  pkill -f /usr/libexec/gcr-prompter; sleep 1
  LOG=/tmp/gcr-prompter-$MODE.log
  if [ "$MODE" != auto ]; then
    # Selbst gestartet statt per D-Bus; WAYLAND_DEBUG zeigt, was GTK dem Compositor schickt.
    env GCR_PERSIST=1 G_MESSAGES_DEBUG=all GDK_BACKEND=$MODE WAYLAND_DEBUG=$([ "$MODE" = wayland ] && echo 1) \
      /usr/libexec/gcr-prompter >"$LOG" 2>&1 &
    sleep 2
  fi
  prompt_py 20 &
  PY=$!
  sleep 6
  PID=$(pgrep -f /usr/libexec/gcr-prompter | head -1)
  echo "== gcr-prompter PID: ${PID:-läuft nicht}"
  if [ -n "$PID" ]; then
    tr '\0' '\n' < /proc/$PID/environ | grep -E '^(WAYLAND_DISPLAY|DISPLAY|GDK_BACKEND|XAUTHORITY)=' | sed 's/^/   /'
  fi
  echo "== Fenster laut Compositor (gcr/Access/Schlüssel):"
  busctl --user --json=short call "${WD[@]}" ListWindows 2>&1 | python3 -c '
import sys, json
raw = sys.stdin.read()
try: wins = json.loads(json.loads(raw)["data"][0])
except Exception: print("   (keine Auswertung möglich)", raw[:300]); sys.exit()
hit = [w for w in wins if any(k in (w.get("appId","")+w.get("title","")).lower() for k in ("gcr","prompt","access","zugriff","passw","schl","keyring"))]
for w in hit or wins[-4:]:
    print("  ", {k: w.get(k) for k in ("id","appId","title","visible","active","state","role","bounds","opacity","scale","popup")})
    for s in w.get("surfaces", [])[:3]: print("      surface", {k: s.get(k) for k in ("bounds","visible","bufferSize","alpha")})
if not hit: print("   -> KEIN Prompt-Fenster im Compositor (oben die letzten 4 Fenster)")'
  wait $PY
  if [ "$MODE" != auto ]; then
    pkill -f /usr/libexec/gcr-prompter
    echo "== Auszug $LOG:"; grep -E 'xdg_toplevel|xdg_surface|wl_surface@[0-9]+\.(attach|commit)|configure|Gcr|gcr|Gtk-|Gdk-|error|grab' "$LOG" | head -60 | sed 's/^/   /'
  fi
  printf '>> War das Passwortfenster bei „%s“ zu sehen? [j/n] ' "$MODE"; read -r A </dev/tty; echo "$A"
done
echo; echo "== Journal (gcr/keyring, letzte 5 Min.):"
journalctl --user --since -5min --no-pager 2>/dev/null | grep -iE 'gcr|keyring|prompt|cutefish-compositor' | tail -n 25
echo; echo "Fertig. Bitte den Inhalt von $OUT in den Chat kopieren (oder: cat $OUT)."
