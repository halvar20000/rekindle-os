#!/usr/bin/env bash
# Installiert alle ArtCraft-Apps (github.com/storytold) als RPM ins Image.
# Es wird jeweils das neueste Release geladen und gegen SHA256SUMS.txt geprüft.
# Da das Image täglich neu gebaut wird, sind die Apps damit immer aktuell.
set -oue pipefail

APPS=(
  artcraft      # Crafting-Engine für Künstler, Designer, Filmemacher
  photocraft    # Bildbearbeitung
  lightcraft    # nicht-destruktive Fotoentwicklung
  vectorcraft   # Vektorgrafik
  designcraft   # Seiten- und Layout-Design
  filmcraft     # Videoschnitt
  effectcraft   # Motion Graphics / Compositing
  pdfcraft      # PDF lesen und bearbeiten
)
ARCH="x86_64"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Ohne GitHub-API (kein Rate-Limit): /releases/latest leitet auf den Tag weiter.
latest_tag() {
  curl -fsSLI -o /dev/null -w '%{url_effective}' --retry 5 --retry-delay 5 \
    "https://github.com/storytold/$1/releases/latest" | sed 's#.*/tag/##'
}

RPMS=()
for app in "${APPS[@]}"; do
  tag="$(latest_tag "$app")"          # z. B. "v0.24.1" oder "artcraft-v0.41.1"
  ver="${tag##*v}"
  base="https://github.com/storytold/${app}/releases/download/${tag}"
  rpm_name="${app}-${ver}-linux-${ARCH}.rpm"
  echo "==> ${app} ${ver}"

  curl -fsSL --retry 5 --retry-delay 5 -o "${WORK}/${rpm_name}" "${base}/${rpm_name}"
  if curl -fsSL --retry 5 -o "${WORK}/${app}.sha256" "${base}/SHA256SUMS.txt"; then
    (cd "$WORK" && grep -E "  ${rpm_name}\$" "${app}.sha256" | sha256sum -c -)
  else
    echo "WARNUNG: ${app} hat keine SHA256SUMS.txt – Prüfsumme übersprungen" >&2
  fi

  RPMS+=("${WORK}/${rpm_name}")
done

echo "==> Installiere ${#RPMS[@]} ArtCraft-Pakete"
dnf5 -y install "${RPMS[@]}"
