define Package/base-files/install-target
	mkdir -p $(1)/lib/firmware/brcm

	$(LN) brcmfmac43455-sdio.bin $(1)/lib/firmware/brcm/brcmfmac43455-sdio.easepi,a2.bin
	$(LN) brcmfmac43455-sdio.clm_blob $(1)/lib/firmware/brcm/brcmfmac43455-sdio.easepi,a2.clm_blob
	$(LN) brcmfmac43455-sdio.txt $(1)/lib/firmware/brcm/brcmfmac43455-sdio.easepi,a2.txt

	$(LN) brcmfmac43455-sdio.bin $(1)/lib/firmware/brcm/brcmfmac43455-sdio.linkease,easepi-r2.bin
	$(LN) brcmfmac43455-sdio.clm_blob $(1)/lib/firmware/brcm/brcmfmac43455-sdio.linkease,easepi-r2.clm_blob
	$(LN) brcmfmac43455-sdio.txt $(1)/lib/firmware/brcm/brcmfmac43455-sdio.linkease,easepi-r2.txt
endef
