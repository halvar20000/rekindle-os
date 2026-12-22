#!/bin/sh
# Rekindle: Diagnose auf Apple Silicon (Debian Bananas). Ändert nichts. Ausgabe auch in ~/asahi-diag.txt
{
echo "== System"; . /etc/os-release; echo "$PRETTY_NAME ($VERSION_CODENAME), Kernel $(uname -r)"
echo "== Quellen"; grep -rhE "^(Types|URIs|Suites|Components):" /etc/apt/sources.list.d/ 2>/dev/null; grep -v '^#' /etc/apt/sources.list 2>/dev/null
echo "== Pins"; ls /etc/apt/preferences.d/; grep -h -A2 '^Package' /etc/apt/preferences.d/*bananas* 2>/dev/null | head -12
echo "== Asahi-Pakete"; dpkg-query -W -f '${Package} ${Version}\n' 'linux-image*' 'm1n1*' 'u-boot*' '*asahi*' 'libgl1-mesa-dri' 'mesa-*' 2>/dev/null | head -20
echo "== Versionen in Testing"; for p in libc6 libqt6core6t64 libicu78 libicu76 libavcodec61 libavcodec62; do apt-cache policy $p 2>/dev/null | sed -n '1,3p' | tr '\n' ' '; echo; done
echo "== Cutefish"; apt-cache policy cutefish-core cutefish-toolkit 2>&1 | head -12
for base in $(grep -rhE "^URIs:" /etc/apt/sources.list.d/*bananas* 2>/dev/null | awk '{print $2}' | sort -u); do
  for s in trixie-bananas forky-bananas; do
    printf "%s %s: " "$base" "$s"; curl -fsS -o /dev/null -w "%{http_code}\n" "${base%/}/dists/$s/Release" 2>&1 | tail -1
  done
done
} 2>&1 | tee ~/asahi-diag.txt
