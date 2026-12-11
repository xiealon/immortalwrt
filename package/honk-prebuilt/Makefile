# SPDX-License-Identifier: GPL-2.0-only
#
# honk, taken as the prebuilt aarch64 apk set from xiealon's installer
# (CloudRunFilesBuilder release "honk-apk") instead of building the Rust
# sources in the buildroot. The installer is a makeself archive holding the
# honk/luci/vmlinux apks; they are extracted with the host apk tool and the
# resulting tree is installed as-is. Geo data comes from v2ray-geoip/geosite.

include $(TOPDIR)/rules.mk

PKG_NAME:=honk-prebuilt
PKG_VERSION:=2026.11.12
PKG_RELEASE:=4
PKG_LICENSE:=GPL-3.0-only
PKG_SOURCE:=25-openwrt-honk-2026.11.12-r4-aarch64_cortex-a53.run
PKG_SOURCE_URL:=https://github.com/xiealon/CloudRunFilesBuilder/releases/download/honk-apk
PKG_HASH:=82e91231d33168bdfa099971ea12a3367df172c2378288a315602c5b5558f62c
HONK_APK:=25.12.6-honk-0.1.0_beta4-aarch64_cortex-a53.apk
HONK_APK_SHA256:=30f0e44b641e561e4f24fd102ef39fe86640db320fee93f41e69a4a3291b5a8a
HONK_APK_URL:=https://github.com/xiealon/honk-sr1010/releases/download/openwrt-25.12.6-6.12.112-20261211/$(HONK_APK)
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)

include $(INCLUDE_DIR)/package.mk

define Package/honk-prebuilt
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Web Servers/Proxies
  TITLE:=honk eBPF transparent proxy (prebuilt from xiealon installer)
  URL:=https://github.com/xiealon/honk-openwrt-packages
  DEPENDS:=+libstdcpp +kmod-veth +kmod-sched-core +kmod-sched-bpf \
	+kmod-nft-queue +kmod-nfnetlink-queue +kmod-nf-conntrack \
	+v2ray-geoip +v2ray-geosite
endef

define Package/honk-prebuilt/description
 honk-core with its doona UI, the LuCI app and the init/config files, installed
 from the prebuilt OpenWrt 25.12 aarch64 apks. The kernel needs BTF and the
 function tracer, both enabled in this device's config.
endef

define Package/honk-prebuilt/conffiles
/etc/config/honk
/etc/honk/config.dae
/etc/honk/system.dae
endef

define Build/Prepare
	rm -rf $(PKG_BUILD_DIR)
	mkdir -p $(PKG_BUILD_DIR)/root
	sh $(DL_DIR)/$(PKG_SOURCE) --noexec --target $(PKG_BUILD_DIR)/payload >/dev/null
	# LuCI apps and the default configs come from the installer payload ...
	for f in $(PKG_BUILD_DIR)/payload/*.apk; do \
		$(STAGING_DIR_HOST)/bin/apk extract --allow-untrusted \
			--destination $(PKG_BUILD_DIR)/root "$$$$f" >/dev/null; \
	done
	# ... then the honk-core built by xiealon/honk-sr1010 overwrites its copy.
	[ -s $(DL_DIR)/$(HONK_APK) ] || \
		curl -fL --retry 3 --max-time 600 -o $(DL_DIR)/$(HONK_APK) $(HONK_APK_URL)
	echo "$(HONK_APK_SHA256)  $(DL_DIR)/$(HONK_APK)" | sha256sum -c -
	rm -rf $(PKG_BUILD_DIR)/honk-apk
	mkdir -p $(PKG_BUILD_DIR)/honk-apk
	$(STAGING_DIR_HOST)/bin/apk extract --allow-untrusted \
		--destination $(PKG_BUILD_DIR)/honk-apk $(DL_DIR)/$(HONK_APK) >/dev/null
	cp -a $(PKG_BUILD_DIR)/honk-apk/. $(PKG_BUILD_DIR)/root/
	rm -rf $(PKG_BUILD_DIR)/honk-apk
	rm -rf $(PKG_BUILD_DIR)/root/lib/apk
endef

define Build/Compile
endef

define Package/honk-prebuilt/install
	$(INSTALL_DIR) $(1)
	$(CP) $(PKG_BUILD_DIR)/root/. $(1)/
	chmod 644 $(1)/etc/config/honk
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/honk-state.init $(1)/etc/init.d/honk-state
	$(INSTALL_DIR) $(1)/usr/share/honk
	$(LN) ../v2ray/geoip.dat $(1)/usr/share/honk/geoip.dat
	$(LN) ../v2ray/geosite.dat $(1)/usr/share/honk/geosite.dat
endef

$(eval $(call BuildPackage,honk-prebuilt))
