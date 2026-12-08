# Rekindle OS: DKMS-Build fuer snd-hda-codec-cs8409 mit Apple-Patches (davidjo/snd_hda_macbookpro)
KBUILD_EXTRA_CFLAGS = "-DAPPLE_PINSENSE_FIXUP -DAPPLE_CODECS -DCONFIG_SND_HDA_RECONFIG=1 -Wno-unused-variable -Wno-unused-function"
KDIR ?= /lib/modules/$(shell uname -r)/build

all:
	$(MAKE) -C $(KDIR) CFLAGS_MODULE=$(KBUILD_EXTRA_CFLAGS) M=$(CURDIR)/hda modules

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR)/hda clean
