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
      rekindle-hwsetup cutefish-settings cutefish-terminal cutefish-installer open-quickshare ulauncher plocate libnotify-bin artcraft-launcher rekindle-welcome rekindle-backup rekindle-install-guide rekindle-connect rekindle-airplay rekindle-phone rekindle-unlock rekindle-icloud"
log() { echo "== $*"; }

mkdir -p "$W"; cd "$W"
# /tmp ist unter Debian 13 ein tmpfs mit nodev: Gerätedateien des Live-Systems gehen dort nicht, deshalb
# wird unten /dev des Bau-Rechners eingehängt. Ein Ordner im Home ist trotzdem die bessere Wahl (Platz).
if findmnt -no OPTIONS --target "$W" | tr ',' '\n' | grep -qx nodev; then
    echo "Hinweis: $W liegt auf einem Dateisystem mit nodev (z. B. /tmp); besser ~/rekindle-iso nehmen." >&2
fi
# Altes Ergebnis sofort löschen: bricht der Bau ab, kann kein veraltetes ISO versehentlich hochgeladen werden
rm -f "$OUT" "$OUT.sha256"
# Immer frisch aus dem Cutefish-ISO auspacken. Früher blieb tree/ liegen; dann wurde beim nächsten Lauf das
# schon umgebaute (oder bei einem Abbruch halb geschriebene) squashfs noch einmal umgebaut.
umount_chroot() { for m in dev/pts dev proc; do umount "$W/root/$m" 2>/dev/null || true; done; }
umount_chroot   # Reste eines abgebrochenen Laufs, sonst löscht rm -rf das /dev des Bau-Rechners
log "ISO auspacken"
rm -rf --one-file-system tree; mkdir tree
xorriso -osirrox on -indev "$SRC" -extract / tree >/dev/null 2>&1; chmod -R u+w tree
unsquashfs -s tree/live/filesystem.squashfs >/dev/null 2>&1 \
    || { echo "FEHLER: $SRC enthält kein gültiges Live-System (Download beschädigt?). sha256sum prüfen." >&2; exit 1; }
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

log "Firmware für Hardware entfernen, die in keinem Mac steckt (Server-Netzwerk, Rechenzentrums-GPUs)"
# netronome (~140 MB), marvell-prestera (~60 MB), nvidia-tesla-gsp (~60 MB), dazu Netzwerkkarten für Server
# (cavium, bnx2, bnx2x, qlogic, netxen, myricom; ~19 MB, stecken auch in jeder initrd). Grafik-Firmware für AMD und Nvidia
# bleibt (alte Macs und auch PCs brauchen sie). Fliegt auch aus den initrds, die die Firmware mitschleppen.
DROPFW=""
for p in firmware-netronome firmware-marvell-prestera firmware-nvidia-tesla-535-gsp \
         firmware-cavium firmware-bnx2 firmware-bnx2x firmware-qlogic firmware-netxen firmware-myricom; do
    chroot root dpkg-query -W -f '${Status}' "$p" 2>/dev/null | grep -q "ok installed" && DROPFW="$DROPFW $p"
done
if [ -n "$DROPFW" ]; then
    chroot root /bin/sh -c "export DEBIAN_FRONTEND=noninteractive; apt-get purge -y -q $DROPFW" >> "$W/chroot-apt.log" 2>&1 \
        || { tail -30 "$W/chroot-apt.log"; exit 1; }
    grep -E "^(Removing|Purging) " "$W/chroot-apt.log" | sed 's/^/  /'
fi

log "Startdateien (initrd) mit xz statt zstd packen und für alle Kernel neu erzeugen"
# Die initrds stecken viermal im ISO (Live-Start und System, normaler und T2-Kernel), je ~140 MB mit zstd.
# xz macht sie deutlich kleiner; beide Kernel können xz-initrds lesen. Gilt auch im installierten System.
echo "COMPRESS=xz" > root/etc/initramfs-tools/conf.d/rekindle-compress.conf
chroot root update-initramfs -u -k all >> "$W/chroot-apt.log" 2>&1 || { tail -30 "$W/chroot-apt.log"; exit 1; }
ls -la root/boot/initrd.img-* | awk '{print "  " $5, $9}'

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
EFI_NEW=""; EFI_MAP=""; EFI_PART=""
if [ -n "$T2K" ]; then
    log "Boot-Eintrag „T2-Mac“ anlegen (${T2K##*/vmlinuz-})"
    cp "$T2K" tree/live/vmlinuz-t2; cp "root/boot/initrd.img-${T2K##*/vmlinuz-}" tree/live/initrd-t2.img
    # Eine GRUB-Datei mit Live-Einträgen anpassen: ersten Live-Eintrag als „T2-Mac“ kopieren (T2-Kernel,
    # Parameter laut t2linux, t2bce_vhci), Menü immer zeigen und auf T2-Macs den T2-Eintrag vorwählen.
    patch_menu() {
        local f=$1
        grep -q "/live/vmlinuz" "$f" || return 1
        grep -q "/live/vmlinuz-t2" "$f" && return 0
        sed -i -e 's/username=cutefish/username=rekindle/g' -e 's/hostname=cutefish/hostname=rekindle/g' \
               -e 's/Live system (amd64)/Rekindle OS '"$VERSION"' (Live)/g' "$f"
        awk -v title="Rekindle OS $VERSION (Live, T2-Mac 2018–2020)" '
            !done && /^[[:space:]]*menuentry / { inb=1; buf="" }
            inb { buf = buf $0 "\n"; if ($0 ~ /^[[:space:]]*}/) { inb=0; printf "%s", buf;
                  if (!done && buf ~ /\/live\/vmlinuz/) { done=1; t=buf
                      sub(/menuentry ("[^"]*"|\047[^\047]*\047)/, "menuentry \"" title "\" --id rekindle-t2", t)
                      gsub(/--hotkey=[^ ]* /, "", t)
                      gsub(/\/live\/vmlinuz[^ \t\n]*/, "/live/vmlinuz-t2", t)
                      gsub(/\/live\/initrd[^ \t\n]*/, "/live/initrd-t2.img", t)
                      sub(/\/live\/vmlinuz-t2[^\n]*/, "& intel_iommu=on iommu=pt pm_async=off modules-load=t2bce_vhci", t)
                      printf "%s", t } } ; next }
            { print }' "$f" > "$f.new"
        grep -q "/live/vmlinuz-t2" "$f.new" || { rm -f "$f.new"; return 1; }
        mv "$f.new" "$f"
        cat >> "$f" <<'EOG'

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
    }
    # 1. Alle GRUB-Dateien im ISO-Baum (nicht nur grub.cfg; manche ISOs haben die Einträge in eigenen Dateien)
    n=0
    for f in $(grep -rlE --include='*.cfg' "menuentry|/live/vmlinuz" tree/boot tree/EFI 2>/dev/null); do
        if patch_menu "$f"; then echo "  T2-Eintrag in ${f#tree}"; n=$((n+1)); else echo "  (ohne Live-Eintrag: ${f#tree})"; fi
    done
    # 2. Das EFI-Startbild (FAT): bringt manches ISO mit eigener grub.cfg mit. Was Macs mit „EFI Boot“ starten,
    #    kommt von hier, nicht aus /boot/grub/grub.cfg.
    command -v mcopy >/dev/null || { echo "mtools fehlt: sudo apt install mtools" >&2; exit 1; }
    REP=$(xorriso -indev "$SRC" -report_el_torito as_mkisofs 2>/dev/null)
    echo "$REP" | grep -E "^-e |^-append_partition|efi" | sed 's/^/  Boot: /'
    EFI_PART=$(echo "$REP" | sed -n "s/^-append_partition \([0-9]*\) 0x[eE][fF] .*/\1/p" | head -1)
    EFI_PATH=$(echo "$REP" | sed -n "s/^-e '\(\/[^']*\)'.*/\1/p" | head -1)
    rm -rf "$W/bootimg"; mkdir -p "$W/bootimg"
    if [ -n "$EFI_PATH" ] && [ -f "tree$EFI_PATH" ]; then
        cp "tree$EFI_PATH" "$W/bootimg/efi.img"
    else
        xorriso -osirrox on -indev "$SRC" -extract_boot_images "$W/bootimg/" >/dev/null 2>&1 || true
        mv "$(ls "$W"/bootimg/*uefi* "$W"/bootimg/*efi* 2>/dev/null | head -1)" "$W/bootimg/efi.img" 2>/dev/null || true
    fi
    if [ -f "$W/bootimg/efi.img" ] && mdir -i "$W/bootimg/efi.img" :: >/dev/null 2>&1; then
        changed=no
        for c in $(mdir -/ -b -i "$W/bootimg/efi.img" :: 2>/dev/null | grep -iE '\.cfg$'); do
            mcopy -n -i "$W/bootimg/efi.img" "$c" "$W/bootimg/x.cfg"
            echo "  efi-Bild ${c#::}:"; grep -vE '^\s*(#|$)' "$W/bootimg/x.cfg" | head -12 | sed 's/^/      /'
            if patch_menu "$W/bootimg/x.cfg"; then
                mcopy -o -i "$W/bootimg/efi.img" "$W/bootimg/x.cfg" "$c"; changed=yes; n=$((n+1))
                echo "  T2-Eintrag im EFI-Bild: ${c#::}"
            fi
        done
        if [ "$changed" = yes ]; then
            EFI_NEW="$W/bootimg/efi.img"
            [ -n "$EFI_PATH" ] && [ -f "tree$EFI_PATH" ] && cp "$EFI_NEW" "tree$EFI_PATH" && EFI_MAP=$EFI_PATH
        fi
    else
        echo "  kein EFI-Startbild gefunden"
    fi
    [ "$n" -gt 0 ] || echo "WARNUNG: keine GRUB-Datei mit Live-Eintrag gefunden, T2-Eintrag fehlt"
fi

# Doppelte Kernel/initrd im Ordner /live: Live-Build legt vmlinuz und initrd.img zusätzlich mit Versionsnummer ab.
# Liest kein Startmenü die Fassung mit Versionsnummer, fliegt sie aus dem ISO (spart ~150 MB).
# Das BIOS-Menü (isolinux) nutzt die Namen ohne Version, GRUB die mit Version: isolinux auf die Namen mit
# Version umstellen, dann werden die Kopien ohne Version nicht mehr gebraucht.
DROP=()
if [ -f "$W/bootimg/efi.img" ] && [ -f "tree/live/vmlinuz-$KV" ] && [ -f "tree/live/initrd.img-$KV" ]; then
    sed -i -E -e "s#/live/vmlinuz([[:space:]]|\$)#/live/vmlinuz-$KV\1#g" \
              -e "s#/live/initrd\.img([[:space:]]|\$)#/live/initrd.img-$KV\1#g" tree/isolinux/*.cfg 2>/dev/null || true
    CFGTEXT=$(cat $(grep -rl --include='*.cfg' . tree/boot tree/isolinux tree/EFI 2>/dev/null) 2>/dev/null
              for c in $(mdir -/ -b -i "$W/bootimg/efi.img" :: 2>/dev/null | grep -iE '\.cfg$'); do mtype -i "$W/bootimg/efi.img" "$c"; done)
    for f in vmlinuz initrd.img "vmlinuz-$KV" "initrd.img-$KV"; do
        fe=$(printf '%s' "$f" | sed 's/[.+]/\\&/g')   # Punkte und + im Namen wörtlich nehmen
        if [ -f "tree/live/$f" ] && ! grep -qE "/live/$fe([[:space:]]|\$)" <<< "$CFGTEXT"; then
            rm -f "tree/live/$f"; DROP+=(-rm "/live/$f" --); echo "  doppelt, entfernt: /live/$f"
        fi
    done
fi

log "Paketliste und squashfs neu schreiben"
chroot root dpkg-query -W --showformat='${Package} ${Version}\n' > tree/live/filesystem.packages

if [ "${PRUNE:-1}" = 1 ]; then
    log "Eingebettetes Archiv verkleinern: schon installierte Pakete und Debug-Pakete raus (PRUNE=0 überspringt das)"
    # Was im Live-System installiert ist, braucht keine zweite Kopie als .deb. Übrig bleiben die Pakete,
    # die rekindle-hwsetup nach der Installation je nach Mac-Modell nachinstalliert.
    EMB="$W/apt-embedded"; rm -rf "$EMB"; mkdir -p "$EMB"
    # Nur Paketnamen, ohne Version: sonst rutscht statt der installierten Fassung eine ältere aus testing/pkg
    # hinein. cutefish-webkit (~36 MB) und ghostty-vt-dev braucht kein installiertes Rekindle-Paket.
    { awk '{print $1}' tree/live/filesystem.packages; echo cutefish-webkit; echo cutefish-ghostty-vt-dev; } > "$W/installed.list"
    OWNER=${SUDO_USER:-root}; chown "$OWNER" "$EMB" "$W/installed.list"
    # Signieren mit dem Schlüssel des Benutzers (../os-private/apt-signing), nicht als root
    sudo -u "$OWNER" env APT_EXCLUDE="$W/installed.list" "$REPO/tools/apt-publish.sh" "$EMB" > "$W/apt-embedded.log" 2>&1 \
        || { tail -20 "$W/apt-embedded.log"; exit 1; }
    echo "Archiv vorher: $(du -sh "$ARCHIVE" | cut -f1), eingebettet jetzt: $(du -sh "$EMB" | cut -f1)"
    rm -rf root/var/lib/rekindle-apt; cp -a "$EMB" root/var/lib/rekindle-apt; chown -R root:root root/var/lib/rekindle-apt
    # Alte Paketlisten der Rekindle-Quelle weg; rekindle-hwsetup und Discover lesen sie mit apt-get update neu ein
    rm -f root/var/lib/apt/lists/*rekindle-apt*
fi
log "Paketlisten und apt-Zwischenspeicher leeren (werden beim ersten apt-get update neu geholt)"
rm -rf root/var/lib/apt/lists/* root/var/cache/apt/*.bin root/var/cache/apt/archives/*.deb
mkdir -p root/var/lib/apt/lists/partial
log "Größte Ordner im Live-System (für die 2-GiB-Grenze von GitHub)"
du -xh --max-depth=3 root 2>/dev/null | sort -h | tail -15
rm -f tree/live/filesystem.squashfs
# -Xbcj x86: Filter für Programmdateien, macht das squashfs etwa 5–10 % kleiner
mksquashfs root tree/live/filesystem.squashfs -comp xz -Xbcj x86 -b 1M -noappend -quiet
du -sh tree/live/filesystem.squashfs
echo "Rekindle OS $VERSION amd64 $STAMP (based on Cutefish nightly)" > tree/.disk/info
(cd tree && find . -type f ! -name sha256sum.txt ! -path './isolinux/*' -print0 | sort -z | xargs -0 sha256sum > sha256sum.txt)

log "ISO schreiben"
rm -f "$OUT"
XARGS=(-map tree/live /live -map tree/isolinux /isolinux -map tree/boot /boot -map tree/.disk /.disk -map tree/sha256sum.txt /sha256sum.txt)
[ -d tree/EFI ] && XARGS+=(-map tree/EFI /EFI)
# Geändertes EFI-Bild auch als angehängte EFI-Partition (die liest der Mac beim Start vom USB-Stick)
[ -n "$EFI_NEW" ] && [ -n "$EFI_PART" ] && XARGS+=(-append_partition "$EFI_PART" 0xef "$EFI_NEW")
XARGS+=("${DROP[@]}")
xorriso -indev "$SRC" -outdev "$OUT" -boot_image any replay \
    -volid "REKINDLE_${VERSION//./_}" "${XARGS[@]}" 2>&1 | grep -E "Writing|FAILURE|SORRY|xorriso : (NOTE|WARNING)" | tail -5
ls -la "$OUT"
# Prüfsumme nur mit Dateinamen, damit "sha256sum -c" nach dem Download funktioniert
(cd "$(dirname "$OUT")" && sha256sum "$(basename "$OUT")") | tee "$OUT.sha256"
if [ "$(stat -c %s "$OUT")" -ge $((2 * 1024 * 1024 * 1024)) ]; then
    echo "WARNUNG: Das ISO ist größer als 2 GiB, GitHub Releases nimmt es so nicht an." >&2
fi
