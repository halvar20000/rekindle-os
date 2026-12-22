#!/bin/bash
# Rekindle: Installationsabbild für Apple Silicon (M1/M2) bauen – Stufe 2, noch ungetestet.
# Nimmt ein fertiges Debian-Bananas-Abbild (Asahi-Kernel, m1n1, U-Boot, Firmware-Einbindung, erster Start),
# installiert darin per chroot Cutefish und Rekindle (tools/asahi-setup.sh --image) und packt es neu, so dass es
# der Asahi-Installer aus macOS heraus neben macOS installieren kann (apple-silicon/install.sh).
#
#   sudo tools/build-asahi-image.sh [<bananas-installer_data.json (URL oder Datei)> <arbeitsordner> <ausgabeordner>]
#   ohne Angaben: Debian-Bananas-Daten aus dem Netz, Arbeitsordner /var/tmp/rekindle-image, Ausgabe ~/rekindle-abbild
#
# Läuft am schnellsten auf einem Mac, auf dem tools/asahi-setup.sh schon lief: die dort für Debian Testing gebauten
# Cutefish-Pakete (/var/lib/rekindle-asahi/cf-repo) kommen ins Abbild, statt sie noch einmal zu bauen.
# Im Abbild ist rekindle-firstboot aktiv: beim ersten Start Sprache, Tastatur, Zeitzone, WLAN und Konto.
#
#   AUSWAHL=…        Teil des Namens des Bananas-Abbilds (Standard: das erste mit "onsole"/"inimal"/"erver")
#   BANANAS_REPO=…   Basis-URL für relative Paketnamen in den Bananas-Daten (REPO_BASE aus deren install-Skript)
#   EXTRA=8G         zusätzlicher Platz im Abbild für Cutefish/Rekindle während des Baus
#   OPTS=…           Optionen für asahi-setup.sh (z. B. --ohne-patches, --airplay)
# Braucht: arm64-Linux (z. B. Rekindle/Debian auf dem Mac mini selbst) oder qemu-user-static mit binfmt,
#          curl, unzip, zip, e2fsprogs, python3, util-linux. Arbeitsordner mit ~25 GB frei.
# Ergebnis im Ausgabeordner: rekindle-os-<version>-apple-silicon.zip in Teilen < 2 GB (GitHub-Grenze),
# parts.txt (Teile + SHA-256), installer_data.json. Alles zusammen als Release-Assets hochladen.
set -euo pipefail
DATA=${1:-https://bananas-archive.debian.net/installer_data.json}
W=$(realpath -m "${2:-/var/tmp/rekindle-image}")
OUT=$(realpath -m "${3:-$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)/rekindle-abbild}")
BANANAS_REPO=${BANANAS_REPO:-https://bananas-archive.debian.net}
REPO=$(cd "$(dirname "$0")/.." && pwd)
VERSION=$(sed -n 's/^VERSION_ID="\(.*\)"/\1/p' "$REPO/packages/rekindle-release/os-release")
NAME="rekindle-os-$VERSION-apple-silicon"
EXTRA=${EXTRA:-8G}
log() { echo "== $*"; }
[ "$(id -u)" -eq 0 ] || { echo "Bitte mit sudo starten." >&2; exit 1; }
for t in curl unzip zip e2fsck resize2fs python3 losetup; do command -v $t >/dev/null || { echo "$t fehlt" >&2; exit 1; }; done
if [ "$(dpkg --print-architecture 2>/dev/null || uname -m)" != arm64 ] && [ "$(uname -m)" != aarch64 ]; then
    [ -e /proc/sys/fs/binfmt_misc/qemu-aarch64 ] || { echo "Kein arm64 und kein qemu-user-static (binfmt) – bitte 'sudo apt install qemu-user-static binfmt-support'." >&2; exit 1; }
    echo "Hinweis: Bau über qemu (langsam, mehrere Stunden). Auf dem Mac mini selbst geht es viel schneller."
fi
mkdir -p "$W" "$OUT"; cd "$W"
FREE=$(df -BG --output=avail "$W" | tail -1 | tr -dc 0-9)
[ "${FREE:-0}" -ge "${MIN_GB:-18}" ] || { echo "Zu wenig Platz in $W: ${FREE} GB frei, gebraucht ~18 GB (Arbeitsordner auf USB-Platte: 2. Argument; Prüfung ändern: MIN_GB=…)." >&2; exit 1; }

log "Bananas-Abbild auswählen"
case "$DATA" in http*) curl -fsSL "$DATA" -o bananas-data.json ;; *) cp "$DATA" bananas-data.json ;; esac
python3 - "${AUSWAHL:-}" <<'EOF' > entry.json
import json, re, sys
d = json.load(open("bananas-data.json"))
want = sys.argv[1]
osl = d["os_list"]
for o in osl:
    print("  angeboten:", o["name"], file=sys.stderr)
pick = [o for o in osl if want and want.lower() in o["name"].lower()] or \
       [o for o in osl if re.search(r"onsole|inimal|erver", o["name"])] or osl
o = pick[0]
print("  gewählt:  ", o["name"], file=sys.stderr)
json.dump(o, sys.stdout)
EOF
PKG=$(python3 -c 'import json;print(json.load(open("entry.json"))["package"])')
case "$PKG" in http*) URL=$PKG ;; *) URL="${BANANAS_REPO:?BANANAS_REPO=… angeben (relativer Paketname $PKG)}/os/$PKG" ;; esac

log "Abbild laden: $URL"
curl -fL -C - --retry 5 -o bananas.zip "$URL"
rm -rf --one-file-system pkg; mkdir pkg; unzip -q bananas.zip -d pkg
ls -la pkg
ROOTIMG=$(python3 -c 'import json;print([p["image"] for p in json.load(open("entry.json"))["partitions"] if p.get("expand") and p.get("image")][0])')
BOOTIMG=$(python3 -c 'import json;print(" ".join(p["image"] for p in json.load(open("entry.json"))["partitions"] if p.get("image") and not p.get("expand")))')
echo "System: $ROOTIMG  weitere: ${BOOTIMG:-keine}  ESP: pkg/esp"

log "Platz schaffen (+$EXTRA) und einhängen"
truncate -s "+$EXTRA" "pkg/$ROOTIMG"; e2fsck -fy "pkg/$ROOTIMG" >/dev/null || true; resize2fs "pkg/$ROOTIMG" >/dev/null
R="$W/root"; mkdir -p "$R"
cleanup() {
    for m in dev/pts dev proc sys boot/efi boot; do mountpoint -q "$R/$m" && umount "$R/$m"; done
    mountpoint -q "$R" && umount "$R"; return 0
}
trap cleanup EXIT
mount -o loop "pkg/$ROOTIMG" "$R"
grep -vE '^\s*(#|$)' "$R/etc/fstab" | sed 's/^/  fstab: /' || true
for b in $BOOTIMG; do mount -o loop "pkg/$b" "$R/boot"; echo "  $b -> /boot"; done   # getrennte /boot-Partition
mkdir -p "$R/boot/efi"; mount --bind "$W/pkg/esp" "$R/boot/efi"                     # Kernel-Updates landen in der ESP
mount --bind /dev "$R/dev"; mount --bind /dev/pts "$R/dev/pts"; mount -t proc proc "$R/proc"; mount -t sysfs sys "$R/sys"

CFREPO=""
for d in /var/lib/rekindle-asahi/cf-repo /var/tmp/rekindle-asahi/cf-repo; do [ -d "$d" ] && { CFREPO=$d; break; }; done
if [ -n "$CFREPO" ] && [ "${NEU_BAUEN:-0}" != 1 ]; then
    log "Cutefish-Pakete dieses Macs übernehmen ($CFREPO, $(find "$CFREPO" -name '*.deb' | wc -l) Pakete)"
    mkdir -p "$R/var/lib/rekindle-asahi"; rm -rf "$R/var/lib/rekindle-asahi/cf-repo"
    cp -a "$CFREPO" "$R/var/lib/rekindle-asahi/cf-repo"
fi

log "Rekindle im Abbild einrichten (asahi-setup.sh --image)"
if [ -e "$R/etc/resolv.conf" ] || [ -L "$R/etc/resolv.conf" ]; then mv "$R/etc/resolv.conf" "$R/etc/resolv.conf.orig"; fi
cp -L /etc/resolv.conf "$R/etc/resolv.conf"
printf '#!/bin/sh\nexit 101\n' > "$R/usr/sbin/policy-rc.d"; chmod 755 "$R/usr/sbin/policy-rc.d"
rm -rf "$R/var/tmp/rekindle-os"; mkdir -p "$R/var/tmp/rekindle-os"
git -C "$REPO" archive HEAD | tar -x -C "$R/var/tmp/rekindle-os" 2>/dev/null || cp -a "$REPO/." "$R/var/tmp/rekindle-os/"
# shellcheck disable=SC2086
chroot "$R" /var/tmp/rekindle-os/tools/asahi-setup.sh --image ${OPTS:-}

log "Aufräumen"
chroot "$R" apt-get clean
rm -rf "$R/var/tmp/rekindle-os" "$R/var/tmp/rekindle-asahi" "$R/usr/sbin/policy-rc.d"
rm -f "$R/etc/resolv.conf"
if [ -e "$R/etc/resolv.conf.orig" ] || [ -L "$R/etc/resolv.conf.orig" ]; then mv "$R/etc/resolv.conf.orig" "$R/etc/resolv.conf"; fi
rm -f "$R"/var/lib/apt/lists/*_dists_* 2>/dev/null || true
# Rechner-Kennung neu beim ersten Start (wie im Bananas-Abbild)
: > "$R/etc/machine-id"; rm -f "$R/var/lib/dbus/machine-id"
du -sh "$R" 2>/dev/null | sed 's/^/  belegt: /'
cleanup; trap - EXIT

log "Abbild verkleinern"
e2fsck -fy "pkg/$ROOTIMG" >/dev/null || true
resize2fs -M "pkg/$ROOTIMG" >/dev/null
BS=$(dumpe2fs -h "pkg/$ROOTIMG" 2>/dev/null | awk -F: '/^Block size/{gsub(/ /,"",$2);print $2}')
BC=$(dumpe2fs -h "pkg/$ROOTIMG" 2>/dev/null | awk -F: '/^Block count/{gsub(/ /,"",$2);print $2}')
# 1 GB Luft für den ersten Start (bis das System die Partition selbst vergrößert)
NEWBC=$(( BC + 1073741824 / BS )); truncate -s $(( NEWBC * BS )) "pkg/$ROOTIMG"; resize2fs "pkg/$ROOTIMG" >/dev/null
SIZE=$(stat -c %s "pkg/$ROOTIMG"); echo "  $ROOTIMG: $(( SIZE / 1048576 )) MB"
[ $(( SIZE % 4096 )) -eq 0 ] || { echo "Größe kein Vielfaches von 4 KiB" >&2; exit 1; }

log "Paket packen"
rm -f "$OUT/$NAME".zip*
(cd pkg && zip -r -q -6 "$OUT/$NAME.zip" .)
python3 - "$NAME" "$VERSION" "$SIZE" "$ROOTIMG" <<'EOF' > "$OUT/installer_data.json"
import json, random, sys
name, version, size, rootimg = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
o = json.load(open("entry.json"))
o["name"] = f"Rekindle OS {version} (Beta) for Apple M1/M2"
o["default_os_name"] = "Rekindle OS"
o["package"] = f"{name}.zip"
o.pop("extras", None)
for p in o["partitions"]:
    if p.get("image") == rootimg:
        p["size"] = f"{size}B"
    if p.get("source") == "esp" and "volume_id" in p:
        p["volume_id"] = "0x%08x" % random.getrandbits(32)
json.dump({"os_list": [o]}, sys.stdout, indent=1)
EOF
cd "$OUT"
sha256sum "$NAME.zip" | awk '{print $1}' > "$NAME.zip.sha256"
split -b 1900m -d -a 2 "$NAME.zip" "$NAME.zip.part"
{ echo "# Datei SHA-256 (zusammengesetzt: $NAME.zip $(cat "$NAME.zip.sha256"))"; for f in "$NAME".zip.part*; do echo "$f $(sha256sum "$f" | awk '{print $1}')"; done; } > parts.txt
rm -f "$NAME.zip"
ls -la "$OUT"
echo "Fertig. Hochladen: alles in $OUT als Assets des GitHub-Releases mit dem Tag apple-silicon-beta"
echo "(apple-silicon/install.sh lädt von dort; Anleitung: docs/apple-silicon.md, Abschnitt Weg B)."
