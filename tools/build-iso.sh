#!/bin/bash
# Rekindle: Installations-ISO aus dem Cutefish-Live-ISO bauen (Remaster).
#   tools/build-iso.sh <cutefish.iso> <arbeitsordner> <ausgabe.iso>
# Voraussetzungen: xorriso, squashfs-tools, Netz (Pakete aus Debian/Cutefish),
# fertiges Rekindle-Archiv (tools/apt-publish.sh) unter ../rekindle-apt.
set -euo pipefail
SRC=$(realpath "$1"); W=$(realpath -m "$2"); OUT=$(realpath -m "$3")
REPO=$(cd "$(dirname "$0")/.." && pwd)
ARCHIVE=${ARCHIVE:-$(dirname "$REPO")/rekindle-apt}
VERSION=$(sed -n 's/^VERSION_ID="\(.*\)"/\1/p' "$REPO/packages/rekindle-release/os-release")
[ -n "$VERSION" ] || { echo "VERSION_ID fehlt in packages/rekindle-release/os-release" >&2; exit 1; }
STAMP=$(date +%Y%m%d)
PKGS="rekindle-archive-keyring rekindle-release rekindle-branding rekindle-desktop rekindle-mac-keys
      rekindle-hwsetup cutefish-settings cutefish-terminal cutefish-installer open-quickshare ulauncher plocate libnotify-bin artcraft-launcher rekindle-welcome rekindle-backup rekindle-install-guide rekindle-connect rekindle-airplay"
log() { echo "== $*"; }

mkdir -p "$W"; cd "$W"
# /tmp ist unter Debian 13 ein tmpfs mit nodev: Gerätedateien des Live-Systems gehen dort nicht, deshalb
# wird unten /dev des Bau-Rechners eingehängt. Ein Ordner im Home ist trotzdem die bessere Wahl (Platz).
if findmnt -no OPTIONS --target "$W" | tr ',' '\n' | grep -qx nodev; then
    echo "Hinweis: $W liegt auf einem Dateisystem mit nodev (z. B. /tmp); besser ~/rekindle-iso nehmen." >&2
fi
if [ ! -d tree ]; then
    log "ISO auspacken"
    mkdir tree; xorriso -osirrox on -indev "$SRC" -extract / tree >/dev/null 2>&1; chmod -R u+w tree
fi
umount_chroot() { for m in dev/pts dev proc; do umount "$W/root/$m" 2>/dev/null || true; done; }
umount_chroot   # Reste eines abgebrochenen Laufs, sonst löscht rm -rf das /dev des Bau-Rechners
rm -rf --one-file-system root
log "Live-Dateisystem auspacken"
unsquashfs -q -no-progress -d root tree/live/filesystem.squashfs
# /dev und /proc des Bau-Rechners einhängen (für apt-Hooks, Kernel-Postinst, update-initramfs)
trap umount_chroot EXIT
mount --bind /dev root/dev; mount --bind /dev/pts root/dev/pts; mount -t proc proc root/proc

log "Rekindle-Archiv einbetten (/var/lib/rekindle-apt)"
rm -rf root/var/lib/rekindle-apt; cp -a "$ARCHIVE" root/var/lib/rekindle-apt
cp "$(ls "$ARCHIVE"/pool/main/r/rekindle-archive-keyring/*.deb | tail -1)" root/tmp/keyring.deb
chroot root dpkg -i /tmp/keyring.deb >/dev/null; rm -f root/tmp/keyring.deb
cat > root/etc/apt/sources.list.d/rekindle.sources <<EOT
# Rekindle OS Paketarchiv (im System eingebettet; mit rekindle-apt-source änderbar)
Types: deb
URIs: file:/var/lib/rekindle-apt
Suites: trixie
Components: main
Signed-By: /usr/share/keyrings/rekindle-archive-keyring.gpg
EOT

log "Pakete im Live-System installieren"
cp /etc/resolv.conf root/etc/resolv.conf.rekindle
mv root/etc/resolv.conf root/etc/resolv.conf.orig 2>/dev/null || true
cp /etc/resolv.conf root/etc/resolv.conf
printf '#!/bin/sh\nexit 101\n' > root/usr/sbin/policy-rc.d; chmod 755 root/usr/sbin/policy-rc.d
chroot root /bin/sh -c "echo 'rekindle-mac-keys rekindle-mac-keys/mode select mac' | debconf-set-selections"
chroot root /bin/sh -c "export DEBIAN_FRONTEND=noninteractive; apt-get update -q && apt-get install -y -q $(echo $PKGS)" \
    > "$W/chroot-apt.log" 2>&1 || { tail -30 "$W/chroot-apt.log"; exit 1; }
grep -E "^(Setting up|E:|W:)" "$W/chroot-apt.log" | grep -E "rekindle|ulauncher|quickshare|E:" || true
if [ "${T2:-1}" = 1 ]; then
    log "T2-Kernel (t2linux) für Macs mit T2-Chip einbauen (T2=0 überspringt das)"
    # Nur das Kernel-Image (ohne Header) und zwei kleine Pakete; die Paketquellen selbst trägt
    # später rekindle-mac-t2 nur auf T2-Macs ein. Auf anderen Rechnern entfernt rekindle-hwsetup den Kernel.
    cp "$REPO/packages/rekindle-mac-t2/files/keyrings/rekindle-t2linux.gpg" root/usr/share/keyrings/
    cp "$REPO/packages/rekindle-mac-t2/files/apt/rekindle-t2linux.sources" root/etc/apt/sources.list.d/rekindle-t2-build.sources
    sed -i 's/^Signed-By: .*/Signed-By: \/usr\/share\/keyrings\/rekindle-t2linux.gpg/' root/etc/apt/sources.list.d/rekindle-t2-build.sources
    chroot root /bin/sh -c 'export DEBIAN_FRONTEND=noninteractive; apt-get update -q &&
        IMG=$(apt-cache depends linux-t2 | sed -n "s/.*Depends: \(linux-image-.*-t2-trixie\)$/\1/p" | head -1) &&
        echo "T2-Kernel: $IMG" && apt-get install -y -q "$IMG" apple-t2-audio-config apple-firmware-script' \
        >> "$W/chroot-apt.log" 2>&1 || { tail -30 "$W/chroot-apt.log"; exit 1; }
    grep "T2-Kernel:" "$W/chroot-apt.log" | tail -1
    rm -f root/etc/apt/sources.list.d/rekindle-t2-build.sources root/usr/share/keyrings/rekindle-t2linux.gpg
    rm -f root/var/lib/apt/lists/*t2-ubuntu-repo*
    # Bis rekindle-hwsetup läuft: T2-Brücke laden (rekindle-hwsetup löscht die Datei wieder)
    echo t2bce_vhci > root/etc/modules-load.d/rekindle-t2-live.conf
fi

log "Cutefish auf den eingefrorenen Stand bringen (nur Cutefish-Pakete, Kernel bleibt)"
CF=$(chroot root dpkg-query -W -f '${Package}\n' 'cutefish-*' 'xdg-desktop-portal-cutefish' 2>/dev/null | tr '\n' ' ')
chroot root /bin/sh -c "export DEBIAN_FRONTEND=noninteractive; apt-get install -y -q --only-upgrade $CF" \
    >> "$W/chroot-apt.log" 2>&1 || { tail -30 "$W/chroot-apt.log"; exit 1; }
chroot root apt-cache policy cutefish-core | sed -n '2,3p'

chroot root apt-get clean
umount_chroot
rm -f root/usr/sbin/policy-rc.d root/etc/resolv.conf root/etc/resolv.conf.rekindle
mv root/etc/resolv.conf.orig root/etc/resolv.conf 2>/dev/null || true
# Live-Benutzer/Rechnername auf Rekindle
for f in tree/isolinux/live.cfg tree/boot/grub/grub.cfg; do
    sed -i -e 's/username=cutefish/username=rekindle/g' -e 's/hostname=cutefish/hostname=rekindle/g' \
           -e 's/Live system (amd64)/Rekindle OS '"$VERSION"' (Live)/g' \
           -e 's/Live system (amd64 fail-safe mode)/Rekindle OS '"$VERSION"' (Live, safe mode)/g' "$f"
done

log "Live-initrd mit Rekindle-Startbildschirm übernehmen"
K=$(ls root/boot/vmlinuz-* | grep -v -- '-t2-' | sort -V | tail -1); KV=${K##*/vmlinuz-}
if [ -f "root/boot/initrd.img-$KV" ] && [ -f "tree/live/vmlinuz-$KV" ]; then
    cp "root/boot/initrd.img-$KV" "tree/live/initrd.img-$KV"; cp "root/boot/initrd.img-$KV" tree/live/initrd.img
fi

T2K=$(ls root/boot/vmlinuz-*-t2-* 2>/dev/null | sort -V | tail -1 || true)
if [ -n "$T2K" ] && ! grep -q "/live/vmlinuz-t2" tree/boot/grub/grub.cfg; then
    log "Boot-Eintrag „T2-Mac“ anlegen (${T2K##*/vmlinuz-})"
    cp "$T2K" tree/live/vmlinuz-t2; cp "root/boot/initrd.img-${T2K##*/vmlinuz-}" tree/live/initrd-t2.img
    # Ersten Live-Eintrag kopieren: T2-Kernel, Parameter laut t2linux, t2bce_vhci laden
    awk -v title="Rekindle OS $VERSION (Live, T2-Mac 2018–2020)" '
        !done && /^[[:space:]]*menuentry / { inb=1; buf="" }
        inb { buf = buf $0 "\n"; if ($0 ~ /^[[:space:]]*}/) { inb=0; printf "%s", buf;
              if (!done && buf ~ /\/live\/vmlinuz/) { done=1; t=buf
                  sub(/menuentry "[^"]*"/, "menuentry \"" title "\" --id rekindle-t2", t); gsub(/--hotkey=[^ ]* /, "", t)
                  gsub(/\/live\/vmlinuz[^ \t\n]*/, "/live/vmlinuz-t2", t)
                  gsub(/\/live\/initrd[^ \t\n]*/, "/live/initrd-t2.img", t)
                  sub(/\/live\/vmlinuz-t2[^\n]*/, "& intel_iommu=on iommu=pt pm_async=off modules-load=t2bce_vhci", t)
                  printf "%s", t } } ; next }
        { print }' tree/boot/grub/grub.cfg > tree/boot/grub/grub.cfg.new
    if grep -q "/live/vmlinuz-t2" tree/boot/grub/grub.cfg.new; then
        mv tree/boot/grub/grub.cfg.new tree/boot/grub/grub.cfg
        # Menü immer zeigen; auf T2-Macs den T2-Eintrag vorwählen (Modell aus SMBIOS, wie rekindle-hwsetup).
        # Am Ende der Datei, damit es Einstellungen aus vorher eingelesenen Dateien überschreibt.
        cat >> tree/boot/grub/grub.cfg <<'EOG'

# Rekindle: Startmenü zeigen, auf Macs mit T2-Chip automatisch „T2-Mac“ wählen
set timeout_style=menu
set timeout=10
if insmod smbios; then
    smbios --type 1 --get-string 5 --set rk_model
    if regexp '^(MacBookPro1[56]|MacBookAir[89]|Macmini8|iMac20|iMacPro1|MacPro7),' "$rk_model"; then
        set default=rekindle-t2
    fi
fi
EOG
        grep -A3 "T2-Mac" tree/boot/grub/grub.cfg | head -4
    else
        rm -f tree/boot/grub/grub.cfg.new; echo "WARNUNG: kein Live-Eintrag in grub.cfg gefunden, T2-Eintrag fehlt"
    fi
fi

log "Paketliste und squashfs neu schreiben"
chroot root dpkg-query -W --showformat='${Package} ${Version}\n' > tree/live/filesystem.packages

if [ "${PRUNE:-1}" = 1 ]; then
    log "Eingebettetes Archiv verkleinern: schon installierte Pakete und Debug-Pakete raus (PRUNE=0 überspringt das)"
    # Was im Live-System installiert ist, braucht keine zweite Kopie als .deb. Übrig bleiben die Pakete,
    # die rekindle-hwsetup nach der Installation je nach Mac-Modell nachinstalliert.
    EMB="$W/apt-embedded"; rm -rf "$EMB"; mkdir -p "$EMB"
    cp tree/live/filesystem.packages "$W/installed.list"
    OWNER=${SUDO_USER:-root}; chown "$OWNER" "$EMB" "$W/installed.list"
    # Signieren mit dem Schlüssel des Benutzers (../os-private/apt-signing), nicht als root
    sudo -u "$OWNER" env APT_EXCLUDE="$W/installed.list" "$REPO/tools/apt-publish.sh" "$EMB" > "$W/apt-embedded.log" 2>&1 \
        || { tail -20 "$W/apt-embedded.log"; exit 1; }
    echo "Archiv vorher: $(du -sh "$ARCHIVE" | cut -f1), eingebettet jetzt: $(du -sh "$EMB" | cut -f1)"
    rm -rf root/var/lib/rekindle-apt; cp -a "$EMB" root/var/lib/rekindle-apt; chown -R root:root root/var/lib/rekindle-apt
    # Alte Paketlisten der Rekindle-Quelle weg; rekindle-hwsetup und Discover lesen sie mit apt-get update neu ein
    rm -f root/var/lib/apt/lists/*rekindle-apt*
fi
log "Größte Ordner im Live-System (für die 2-GiB-Grenze von GitHub)"
du -xh --max-depth=3 root 2>/dev/null | sort -h | tail -15
rm -f tree/live/filesystem.squashfs
mksquashfs root tree/live/filesystem.squashfs -comp xz -b 1M -noappend -quiet
du -sh tree/live/filesystem.squashfs
echo "Rekindle OS $VERSION amd64 $STAMP (based on Cutefish nightly)" > tree/.disk/info
(cd tree && find . -type f ! -name sha256sum.txt ! -path './isolinux/*' -print0 | sort -z | xargs -0 sha256sum > sha256sum.txt)

log "ISO schreiben"
rm -f "$OUT"
xorriso -indev "$SRC" -outdev "$OUT" -boot_image any replay \
    -volid "REKINDLE_${VERSION//./_}" \
    -map tree/live /live -map tree/isolinux /isolinux -map tree/boot/grub/grub.cfg /boot/grub/grub.cfg \
    -map tree/.disk /.disk -map tree/sha256sum.txt /sha256sum.txt 2>&1 | grep -E "Writing|FAILURE|SORRY|xorriso : (NOTE|WARNING)" | tail -5
ls -la "$OUT"
# Prüfsumme nur mit Dateinamen, damit "sha256sum -c" nach dem Download funktioniert
(cd "$(dirname "$OUT")" && sha256sum "$(basename "$OUT")") | tee "$OUT.sha256"
if [ "$(stat -c %s "$OUT")" -ge $((2 * 1024 * 1024 * 1024)) ]; then
    echo "WARNUNG: Das ISO ist größer als 2 GiB, GitHub Releases nimmt es so nicht an." >&2
fi
