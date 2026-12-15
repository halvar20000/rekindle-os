#!/bin/bash
# Rekindle: Unsichtbares Schlüsselbund-Passwortfenster suchen und nach vorn holen.
#   bash testing/prompter-finden.sh      (während das Fenster eigentlich offen sein müsste)
# Ändert nichts außer der Fensterposition. Ausgabe auch in ~/prompter-finden.txt
exec > >(tee ~/prompter-finden.txt) 2>&1
WD=(org.cutefish.WindowDebug1 /org/cutefish/WindowDebug1 org.cutefish.WindowDebug1)
echo "== $(date '+%F %T')"
echo "== gcr-prompter: $(pgrep -af /usr/libexec/gcr-prompter || echo 'läuft NICHT')"
echo "== Letzte Prompter-Meldungen (zeigt, ob überhaupt ein Fenster angefordert wurde):"
journalctl --user --since -10min --no-pager 2>/dev/null | grep -E 'gcr-prompter|gnome-keyring' \
  | grep -E 'creating new|starting password|completed|stopping|PerformPrompt|BeginPrompting|CRITICAL|WARNING|couldn' | tail -n 12 | cut -c1-160
echo "== Bildschirme / Fenster laut Compositor:"
busctl --user --json=short call "${WD[@]}" ListWindows | python3 -c '
import sys, json, subprocess
wins = json.loads(json.loads(sys.stdin.read())["data"][0])
for w in wins:
    print("  ", w.get("id"), repr(w.get("appId")), repr(w.get("title")), "sichtbar" if w.get("visible") else "VERSTECKT",
          "aktiv" if w.get("active") else "", w.get("state"), w.get("role"), w.get("bounds"), "opacity", w.get("opacity"))
hits = [w for w in wins if w.get("appId") == "gcr-prompter"]
if not hits:
    print("-> Kein Passwortfenster im Compositor. gcr-prompter hat (noch) keins geöffnet.")
panel = next((w for w in wins if w.get("role") == "panel"), None)
x0, y0, pw, ph = panel["bounds"] if panel else (0, 0, 1600, 32)
for w in hits:
    x, y, bw, bh = w["bounds"]
    nx, ny = x0 + max(0, (pw - bw) // 2), y0 + 200
    print("-> Passwortfenster", w["id"], "lag bei", (x, y), "- hole es nach", (nx, ny), "und aktiviere es")
    for args in (["MoveWindow", "tii", str(w["id"]), str(nx), str(ny)], ["ActivateWindow", "t", str(w["id"])]):
        subprocess.run(["busctl", "--user", "call", "org.cutefish.WindowDebug1", "/org/cutefish/WindowDebug1",
                        "org.cutefish.WindowDebug1", *args])
'
