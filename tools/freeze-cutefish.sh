#!/bin/bash
# Rekindle: aktuellen Stand der Cutefish-Nightly einfrieren.
# Lädt alle Cutefish-Pakete (außer denen, die Rekindle selbst baut) nach testing/pkg/cutefish-freeze/
# und schreibt die Liste nach packages/cutefish-freeze/FREEZE.txt. Danach: tools/apt-publish.sh
# Kette geprüft: InRelease-Signatur (Cutefish-Schlüssel) -> Packages.gz-Prüfsumme -> deb-Prüfsummen.
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
BASE=https://download.cutefish.org/debian
SUITE=trixie-nightly
OWN="cutefish-settings cutefish-terminal cutefish-installer cutefish-compositor cutefish-filemanager"   # baut Rekindle selbst (+rekindle1)
OUT=$REPO/testing/pkg/cutefish-freeze
LIST=$REPO/packages/cutefish-freeze/FREEZE.txt
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
gpg --batch --dearmor < "$REPO/packages/cutefish-freeze/cutefish-archive-key.asc" > "$T/key.gpg"
curl -sSf "$BASE/dists/$SUITE/InRelease" -o "$T/InRelease"
gpgv --keyring "$T/key.gpg" "$T/InRelease" 2>&1 | grep -q "Good signature" || { echo "InRelease-Signatur ungültig" >&2; exit 1; }
want=$(awk '/^SHA256:/{s=1;next} /^[A-Z]/{s=0} s && $3=="main/binary-amd64/Packages.gz"{print $1}' "$T/InRelease")
curl -sSf "$BASE/dists/$SUITE/main/binary-amd64/Packages.gz" -o "$T/Packages.gz"
echo "$want  $T/Packages.gz" | sha256sum -c --quiet
zcat "$T/Packages.gz" > "$T/Packages"
rm -rf "$OUT"; mkdir -p "$OUT"
{
  echo "# Eingefrorener Cutefish-Stand für Rekindle OS"
  echo "# Quelle: $BASE $SUITE, eingefroren am $(date -u +%Y-%m-%d) (InRelease-Datum: $(sed -n 's/^Date: //p' "$T/InRelease"))"
  echo "# Selbst gebaut (nicht übernommen): $OWN"
} > "$LIST"
awk -v RS= '{p=v=f=s=""; n=split($0,L,"\n"); for(i=1;i<=n;i++){
    if(L[i]~/^Package: /)p=substr(L[i],10); if(L[i]~/^Version: /)v=substr(L[i],10);
    if(L[i]~/^Filename: /)f=substr(L[i],11); if(L[i]~/^SHA256: /)s=substr(L[i],9)}
    print p, v, f, s}' "$T/Packages" | sort | while read -r p v f s; do
    case " $OWN " in *" $p "*) continue ;; esac
    curl -sSf "$BASE/$f" -o "$OUT/$(basename "$f")"
    echo "$s  $OUT/$(basename "$f")" | sha256sum -c --quiet
    echo "$p $v" >> "$LIST"
done
echo "Eingefroren: $(grep -vc '^#' "$LIST") Pakete -> $OUT"
du -sh "$OUT"
