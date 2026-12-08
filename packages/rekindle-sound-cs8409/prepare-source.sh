#!/bin/bash
# Erzeugt src/ fuer eine neue Kernelreihe neu: Linux-Quellen (sound/hda) + Apple-Patches von davidjo.
#   bash prepare-source.sh 7.3.4 [davidjo-commit]
# Danach: BUILD_EXCLUSIVE_KERNEL in debian/rekindle-sound-cs8409-dkms.dkms und die Version anpassen.
set -e
KV=${1:?Kernelversion, z.B. 7.3.4}; DJ=${2:-1931615}
HERE=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d)
cd $T
curl -sSfLO https://cdn.kernel.org/pub/linux/kernel/v${KV%%.*}.x/linux-$KV.tar.xz
mkdir k && tar --strip-components=2 -xf linux-$KV.tar.xz -C k linux-$KV/sound/hda
git clone -q https://github.com/davidjo/snd_hda_macbookpro dj && git -C dj checkout -q $DJ
H=k/hda
for m in "" common/ codecs/ codecs/cirrus/; do mv $H/${m}Makefile $H/${m}Makefile.orig; done
cp dj/makefiles/Makefile $H/; cp dj/makefiles/Makefile_common $H/common/Makefile
cp dj/makefiles/Makefile_codecs $H/codecs/Makefile; cp dj/makefiles/Makefile_cirrus $H/codecs/cirrus/Makefile
for f in cirrus_apple.h patch_cirrus_boot84.h patch_cirrus_new84.h patch_cirrus_real84.h patch_cirrus_hda_generic_copy.h patch_cirrus_real84_i2c.h; do
  cp dj/patch_cirrus/$f $H/codecs/cirrus/; done
(cd $H && patch -p1 < ../../dj/patch_cs8409.c.diff && patch -p1 < ../../dj/patch_cs8409.h.diff)
S=$HERE/src/hda; rm -rf $S; mkdir -p $S/common $S/codecs/cirrus $S/codecs/side-codecs
cp $H/Makefile $S/; cp $H/common/Makefile $H/common/*.h $S/common/; cp $H/codecs/Makefile $H/codecs/generic.h $S/codecs/
cp $H/codecs/side-codecs/hda_component.h $S/codecs/side-codecs/
cp $H/codecs/cirrus/Makefile $H/codecs/cirrus/*.h $H/codecs/cirrus/cs8409*.c $S/codecs/cirrus/
echo "src/ erzeugt aus Linux $KV und davidjo $DJ"; rm -rf $T
