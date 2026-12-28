# -----------------------------------------------------------------------------
# FNF-V0.1 - Wii U build
#
#   make rpx      -> export/Main.rpx
#   make wuhb     -> export/Main.wuhb (installable bundle, default)
#   make wup      -> export/wup_out (installable WUP title, needs Java + NUSPacker)
#   make rpx-assets -> export/rpx-assets/ (RPX + assets for Homebrew Launcher)
#   make timramisu  -> export/timramisu/ (RPX + assets + meta.xml for HBL)
#   make bundle   -> export/FNF-V0.1-wiiu.zip (RPX + assets + meta.xml zipped)
#   make all      -> rpx + wuhb + wup + bundle
#   make clean
#
# Needs haxe, hxcpp (hxcpp-wiiu), g2x (G2X-WiiU), devkitPro and wuhbtool on
# the PATH.
# -----------------------------------------------------------------------------

HAXE       ?= haxe
HXML       ?= build.hxml
BUILD      ?= export
TARGET     ?= Main

RESOURCES  ?= resources
-include $(RESOURCES)/meta.mk

APP_NAME   ?= Friday Night Funkin'
APP_SHORT  ?= FNF
APP_AUTHOR ?= Ethantobot

ICON       ?= $(RESOURCES)/icon.png
BANNER     ?= $(RESOURCES)/banner.png
AUDIO      ?= $(RESOURCES)/audio.wav

RPX        := $(BUILD)/$(TARGET).rpx
WUHB       := $(BUILD)/$(TARGET).wuhb
ROMFS      ?= assets/romfs
CONTENT    := $(BUILD)/content

WUHB_FLAGS := --name="$(APP_NAME)" --short-name="$(APP_SHORT)" --author="$(APP_AUTHOR)"

ifneq (,$(wildcard $(ICON)))
WUHB_FLAGS += --icon=$(ICON)
endif
ifneq (,$(wildcard $(BANNER)))
WUHB_FLAGS += --tv-image=$(BANNER) --drc-image=$(BANNER)
endif

.PHONY: all rpx wuhb assets content wup rpx-assets timramisu bundle clean

all: rpx wuhb wup bundle

rpx:
	$(HAXE) $(HXML)

# Generate the Wii U asset tree: .cea animation files from the PNG+XML
# atlases (PNG/OGG/MP3 originals are used as-is, like the original FNF).
assets:
	python3 convert_assets_wiiu.py

content: assets
	rm -rf $(CONTENT)
	mkdir -p $(CONTENT)
	[ ! -d "$(ROMFS)" ] || cp -r $(ROMFS)/* $(CONTENT)/
	[ ! -f "$(AUDIO)" ] || cp $(AUDIO) $(CONTENT)/banner.wav

wuhb: rpx content
	wuhbtool $(RPX) $(WUHB) --content=$(CONTENT) $(WUHB_FLAGS)
	@echo built ... $(WUHB)

# ---- Installable WUP title (needs Java + NUSPacker) ----
NUSPACKER  ?= java -jar C:/Java/NUSPacker/NUSPacker.jar
TITLE_ID   ?= 0005000014F4E000
COMMON_KEY ?= d7b00402659ba2abd2cb0db27fa2b656
RPX_NAME   ?= app.rpx
WUP_DIR    := $(BUILD)/wup
WUP_OUT    := $(BUILD)/wup_out

GROUP_ID   := 0000$(shell echo $(TITLE_ID) | cut -c11-14)

wup: rpx content
	rm -rf $(WUP_DIR) $(WUP_OUT)
	mkdir -p $(WUP_DIR)/code $(WUP_DIR)/content $(WUP_DIR)/meta
	cp $(RPX) $(WUP_DIR)/code/$(RPX_NAME)
	cp -r $(CONTENT)/* $(WUP_DIR)/content/
	cp -f $(RESOURCES)/wup/*.tga $(WUP_DIR)/meta/
	[ ! -f $(RESOURCES)/wup/bootSound.btsnd ] || cp -f $(RESOURCES)/wup/bootSound.btsnd $(WUP_DIR)/meta/
	[ ! -f $(RESOURCES)/wup/bootMovie.h264 ] || cp -f $(RESOURCES)/wup/bootMovie.h264 $(WUP_DIR)/meta/
	python3 tools/fix_wup_tga.py $(WUP_DIR)/meta
	sed -e 's/@TITLE_ID@/$(TITLE_ID)/g' -e 's/@GROUP_ID@/$(GROUP_ID)/g' -e 's/@APP_NAME@/$(APP_NAME)/g' -e 's/@APP_SHORT@/$(APP_SHORT)/g' -e 's/WUP-P-FNF0/WUP-P-$(shell echo $(TITLE_ID) | cut -c11-14)/g' $(RESOURCES)/wup/meta.xml > $(WUP_DIR)/meta/meta.xml
	sed -e 's/@TITLE_ID@/$(TITLE_ID)/g' -e 's/@GROUP_ID@/$(GROUP_ID)/g' $(RESOURCES)/wup/app.xml > $(WUP_DIR)/code/app.xml
	sed -e 's/@GROUP_ID@/$(GROUP_ID)/g' -e 's/@RPX_NAME@/$(RPX_NAME)/g' $(RESOURCES)/wup/cos.xml > $(WUP_DIR)/code/cos.xml
	$(NUSPACKER) -in $(WUP_DIR) -out $(WUP_OUT) -tID $(TITLE_ID) -encryptKeyWith $(COMMON_KEY)
	python3 tools/fix_wup.py $(WUP_OUT) $(TITLE_ID) $(COMMON_KEY)
	@echo built ... $(WUP_OUT)

# ---- RPX + assets bundle for Homebrew Launcher (TimRamisu) ----
RPX_ASSETS := $(BUILD)/rpx-assets
TIMRAMISU  := $(BUILD)/timramisu
BUNDLE_ZIP := $(BUILD)/$(TARGET)-wiiu.zip

rpx-assets: rpx content
	rm -rf $(RPX_ASSETS)
	mkdir -p $(RPX_ASSETS)
	cp $(RPX) $(RPX_ASSETS)/$(TARGET).rpx
	cp -r $(CONTENT)/* $(RPX_ASSETS)/
	@echo built ... $(RPX_ASSETS)

timramisu: rpx-assets
	rm -rf $(TIMRAMISU)
	mkdir -p $(TIMRAMISU)
	cp $(RPX) $(TIMRAMISU)/$(TARGET).rpx
	cp -r $(CONTENT)/* $(TIMRAMISU)/
	@echo '<?xml version="1.0" encoding="UTF-8"?>' > $(TIMRAMISU)/meta.xml
	@echo '<app>' >> $(TIMRAMISU)/meta.xml
	@echo '  <name>$(APP_NAME)</name>' >> $(TIMRAMISU)/meta.xml
	@echo '  <coder>$(APP_AUTHOR)</coder>' >> $(TIMRAMISU)/meta.xml
	@echo '  <version>0.1</version>' >> $(TIMRAMISU)/meta.xml
	@echo '  <release_date>20261228000000</release_date>' >> $(TIMRAMISU)/meta.xml
	@echo '  <arguments>' >> $(TIMRAMISU)/meta.xml
	@echo '    <arg>--app</arg>' >> $(TIMRAMISU)/meta.xml
	@echo '  </arguments>' >> $(TIMRAMISU)/meta.xml
	@echo '  <access>' >> $(TIMRAMISU)/meta.xml
	@echo '    <hw_fs access="all" />' >> $(TIMRAMISU)/meta.xml
	@echo '    <hw_sdcard access="all" />' >> $(TIMRAMISU)/meta.xml
	@echo '  </access>' >> $(TIMRAMISU)/meta.xml
	@echo '  <ahb_prot>' >> $(TIMRAMISU)/meta.xml
	@echo '    <xorflash>' >> $(TIMRAMISU)/meta.xml
	@echo '    </xorflash>' >> $(TIMRAMISU)/meta.xml
	@echo '  </ahb_prot>' >> $(TIMRAMISU)/meta.xml
	@echo '</app>' >> $(TIMRAMISU)/meta.xml
	@echo built ... $(TIMRAMISU)

bundle: timramisu
	rm -f $(BUNDLE_ZIP)
	cd $(TIMRAMISU) && zip -r ../$(TARGET)-wiiu.zip . 2>/dev/null; \
	if [ ! -f ../$(TARGET)-wiiu.zip ]; then cd $(TIMRAMISU) && zip -r ../$(TARGET)-wiiu.zip *; fi
	@echo built ... $(BUNDLE_ZIP)

clean:
	rm -rf $(BUILD)
