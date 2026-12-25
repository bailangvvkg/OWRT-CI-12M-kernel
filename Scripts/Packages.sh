#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

#安装和更新软件包
UPDATE_PACKAGE() {
	local PKG_NAME=$1
	local PKG_REPO=$2
	local PKG_BRANCH=$3
	local PKG_SPECIAL=$4
	local PKG_LIST=("$PKG_NAME" $5)  # 第5个参数为自定义名称列表
	local REPO_NAME=${PKG_REPO#*/}
	local REPO_PATH="./package/$REPO_NAME"

	echo " "

	# 删除本地可能存在的不同名称的软件包
	for NAME in "${PKG_LIST[@]}"; do
		# 查找匹配的目录
		echo "Search directory: $NAME"
		local FOUND_DIRS=$(find ./feeds/luci/ ./feeds/packages/ -maxdepth 3 -type d -iname "*$NAME*" 2>/dev/null)

		# 删除找到的目录
		if [ -n "$FOUND_DIRS" ]; then
			while read -r DIR; do
				rm -rf "$DIR"
				echo "Delete directory: $DIR"
			done <<< "$FOUND_DIRS"
		else
			echo "Not fonud directory: $NAME"
		fi
	done

	# 克隆 GitHub 仓库
	git clone --depth=1 --single-branch --branch $PKG_BRANCH "https://github.com/$PKG_REPO.git" $REPO_PATH

	# 处理克隆的仓库
	if [[ "$PKG_SPECIAL" == "pkg" ]]; then
		find $REPO_PATH/*/ -maxdepth 3 -type d -iname "*$PKG_NAME*" -prune -exec cp -rf {} ./package \;
		rm -rf $REPO_PATH
	fi
}

# 调用示例
# UPDATE_PACKAGE "OpenAppFilter" "destan19/OpenAppFilter" "master" "" "custom_name1 custom_name2"
# UPDATE_PACKAGE "open-app-filter" "destan19/OpenAppFilter" "master" "" "luci-app-appfilter oaf" 这样会把原有的open-app-filter，luci-app-appfilter，oaf相关组件删除，不会出现coremark错误。

# UPDATE_PACKAGE "包名" "项目地址" "项目分支" "pkg，可选，从大杂烩中单独提取包名插件"
UPDATE_PACKAGE "argon" "sbwml/luci-theme-argon" "openwrt-25.12"
UPDATE_PACKAGE "aurora" "eamonxg/luci-theme-aurora" "master"
UPDATE_PACKAGE "aurora-config" "eamonxg/luci-app-aurora-config" "master"
UPDATE_PACKAGE "fluent" "LazuliKao/luci-theme-fluent" "main"
UPDATE_PACKAGE "footstrap" "VizzleTF/luci-theme-footstrap" "main"
UPDATE_PACKAGE "kucat" "sirpdboy/luci-theme-kucat" "master"
UPDATE_PACKAGE "kucat-config" "sirpdboy/luci-app-kucat-config" "master"
UPDATE_PACKAGE "shadcn" "eamonxg/luci-theme-shadcn" "main"
UPDATE_PACKAGE "vantage" "anothaDev/luci-theme-vantage" "main"

UPDATE_PACKAGE "momo" "nikkinikki-org/OpenWrt-momo" "main"
UPDATE_PACKAGE "nikki" "nikkinikki-org/OpenWrt-nikki" "main"
UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg"
UPDATE_PACKAGE "passwall" "Openwrt-Passwall/openwrt-passwall" "main" "pkg"
UPDATE_PACKAGE "passwall2" "Openwrt-Passwall/openwrt-passwall2" "main" "pkg"

UPDATE_PACKAGE "easytier" "EasyTier/luci-app-easytier" "main"
UPDATE_PACKAGE "qmodem" "FUjr/QModem" "main"
UPDATE_PACKAGE "viking" "VIKINGYFY/packages" "main" "" "axonhub diskmanager gecoosac miniupnpd sing-box luci-app-homeproxy luci-app-timewol luci-app-upnp luci-app-wolplus luci-app-wolultra"

UPDATE_PACKAGE "diskman" "sbwml/luci-app-diskman" "main"
UPDATE_PACKAGE "mosdns" "sbwml/luci-app-mosdns" "v5" "" "v2dat"
UPDATE_PACKAGE "openlist2" "sbwml/luci-app-openlist2" "main"
UPDATE_PACKAGE "qbittorrent" "sbwml/luci-app-qbittorrent" "master" "" "qt6base qt6tools rblibtorrent"
UPDATE_PACKAGE "quickfile" "sbwml/luci-app-quickfile" "main"

UPDATE_PACKAGE "ddns-go" "sirpdboy/luci-app-ddns-go" "main"
UPDATE_PACKAGE "netspeedtest" "sirpdboy/netspeedtest" "main" "" "homebox ookla-speedtest"
UPDATE_PACKAGE "netwizard" "sirpdboy/luci-app-netwizard" "main"
UPDATE_PACKAGE "timecontrol" "sirpdboy/luci-app-timecontrol" "main"

UPDATE_PACKAGE "natmapt" "muink/openwrt-natmapt" "master"
UPDATE_PACKAGE "stuntman" "muink/openwrt-stuntman" "master"
UPDATE_PACKAGE "luci-app-natmapt" "muink/luci-app-natmapt" "master"

UPDATE_PACKAGE "airpi3000m-fancontrol" "LianXia233/luci-app-airpi3000m-fancontrol" "main"
UPDATE_PACKAGE "chfs" "LianXia233/luci-app-chfs" "main"
UPDATE_PACKAGE "fm350" "LianXia233/luci-app-fm350" "main"
UPDATE_PACKAGE "h5000m-netmode" "LianXia233/luci-app-h5000m-netmode" "main"
UPDATE_PACKAGE "mt5700" "LianXia233/luci-app-mt5700" "main"
UPDATE_PACKAGE "mt5700m" "LianXia233/luci-app-mt5700m" "main"
UPDATE_PACKAGE "netmonitor" "LianXia233/luci-app-netmonitor" "main"
UPDATE_PACKAGE "qmodem-generic" "LianXia233/luci-app-qmodem-generic" "main"

# Migrate both imported packages and the real feed directories behind package/feeds.
MIGRATE_RUST_PACKAGE_HELPERS() {
	local makefile
	while IFS= read -r -d '' makefile; do
		if grep -Fq 'rust-package.mk' "$makefile"; then
			# Dynamic Rust binaries also need the target libstd package.
			sed -i "s/\$(RUST_ARCH_DEPENDS)/\$(RUST_PKG_DEPENDS)/g" "$makefile"
			# Old-style packages (no vendor tarball/tree) need registry access instead
			# of the core default --offline.
			if ! grep -Eq '^[[:space:]]*CARGO_PKG_ARGS[[:space:]]*[:+]?=' "$makefile" &&
			   ! grep -Eq 'cargo-vendor|vendor\.tar' "$makefile" &&
			   [[ ! -d ${makefile%/*}/src/vendor ]]; then
				sed -i '/^[[:space:]]*include .*rust-package\.mk$/a CARGO_PKG_ARGS:=--locked' "$makefile"
			fi
		fi
		sed -i -E \
			-e 's|\$\(TOPDIR\)/feeds/packages/lang/rust/rust-package\.mk|\$(TOPDIR)/include/rust-package.mk|g' \
			-e 's|\$\(TOPDIR\)/feeds/packages/lang/rust/rust-host-build\.mk|\$(TOPDIR)/include/rust-host-build.mk|g' \
			-e 's|\$\(TOPDIR\)/feeds/packages/lang/rust/rust-values\.mk|\$(TOPDIR)/include/rust-values.mk|g' \
			-e 's|\$\(TOPDIR\)/feeds/packages/lang/rust|\$(TOPDIR)/include|g' \
			-e '/^[[:space:]]*PKG_BUILD_DEPENDS[[:space:]]*[:+]?=[[:space:]]*rust\/host[[:space:]]*$/d' \
			-e 's/(PACKAGE_[A-Za-z0-9_]+:)?rust\/host[[:space:]]+//g' \
			-e 's/[[:space:]]+(PACKAGE_[A-Za-z0-9_]+:)?rust\/host//g' \
			-e '/^[[:space:]]*PKG_BUILD_DEPENDS[[:space:]]*[:+]?=[[:space:]]*$/d' \
			"$makefile"
	done < <(find ./package ./feeds -type f -name Makefile -exec grep -lZF \
		-e 'feeds/packages/lang/rust' -e 'rust/host' {} +)
}
MIGRATE_RUST_PACKAGE_HELPERS

#更新软件包版本
UPDATE_VERSION() {
	local PKG_NAME=$1
	local PKG_MARK=${2:-false}
	local PKG_FILES=$(find ./package/ ./feeds/packages/ -maxdepth 3 -type f -wholename "*/$PKG_NAME/Makefile")

	if [ -z "$PKG_FILES" ]; then
		echo "$PKG_NAME not found!"
		return
	fi

	echo -e "\n$PKG_NAME version update has started!"

	for PKG_FILE in $PKG_FILES; do
		local PKG_REPO=$(grep -Po "PKG_SOURCE_URL:=https://.*github.com/\K[^/]+/[^/]+(?=.*)" $PKG_FILE)
		local PKG_TAG=$(curl -sL "https://api.github.com/repos/$PKG_REPO/releases" | jq -r "map(select(.prerelease == $PKG_MARK)) | first | .tag_name")

		local OLD_VER=$(grep -Po "PKG_VERSION:=\K.*" "$PKG_FILE")
		local OLD_URL=$(grep -Po "PKG_SOURCE_URL:=\K.*" "$PKG_FILE")
		local OLD_FILE=$(grep -Po "PKG_SOURCE:=\K.*" "$PKG_FILE")
		local OLD_HASH=$(grep -Po "PKG_HASH:=\K.*" "$PKG_FILE")

		local PKG_URL=$([[ "$OLD_URL" == *"releases"* ]] && echo "${OLD_URL%/}/$OLD_FILE" || echo "${OLD_URL%/}")

		local NEW_VER=$(echo $PKG_TAG | sed -E 's/[^0-9]+/\./g; s/^\.|\.$//g')
		local NEW_URL=$(echo $PKG_URL | sed "s/\$(PKG_VERSION)/$NEW_VER/g; s/\$(PKG_NAME)/$PKG_NAME/g")
		local NEW_HASH=$(curl -sL "$NEW_URL" | sha256sum | cut -d ' ' -f 1)

		echo "old version: $OLD_VER $OLD_HASH"
		echo "new version: $NEW_VER $NEW_HASH"

		if [[ "$NEW_VER" =~ ^[0-9].* ]] && dpkg --compare-versions "$OLD_VER" lt "$NEW_VER"; then
			sed -i "s/PKG_VERSION:=.*/PKG_VERSION:=$NEW_VER/g" "$PKG_FILE"
			sed -i "s/PKG_HASH:=.*/PKG_HASH:=$NEW_HASH/g" "$PKG_FILE"
			echo "$PKG_FILE version has been updated!"
		else
			echo "$PKG_FILE version is already the latest!"
		fi
	done
}

#UPDATE_VERSION "软件包名" "测试版，true，可选，默认为否"
#UPDATE_VERSION "sing-box"

#引入私有扩展脚本
if [ -f "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh" ]; then
	source "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh"
fi

SCRIPT_RUN_DIR=$(pwd)
if [ -x "$SCRIPT_RUN_DIR/scripts/feeds" ] && [ -d "$SCRIPT_RUN_DIR/package" ]; then
	OPENWRT_ROOT="$SCRIPT_RUN_DIR"
	OPENWRT_PACKAGE_DIR="$SCRIPT_RUN_DIR/package"
elif [ -x "$SCRIPT_RUN_DIR/../scripts/feeds" ] && [ -d "$SCRIPT_RUN_DIR/../package" ]; then
	OPENWRT_ROOT=$(cd "$SCRIPT_RUN_DIR/.." && pwd)
	OPENWRT_PACKAGE_DIR="$SCRIPT_RUN_DIR"
else
	echo "OpenWrt root not found from $SCRIPT_RUN_DIR" >&2
	exit 1
fi

# Git稀疏克隆，只克隆指定目录到本地
function git_sparse_clone() {
	local PACKAGE_DIR
	local REPO_DIR
	branch="$1" repourl="$2" && shift 2
	PACKAGE_DIR=$(PACKAGE_WORK_DIR)
	REPO_DIR=$(basename "$repourl")

	rm -rf "$REPO_DIR"
	if ! git clone --recursive --depth=1 -b "$branch" --single-branch --filter=blob:none --sparse "$repourl" "$REPO_DIR"; then
		rm -rf "$REPO_DIR"
		return 1
	fi

	if ! (
		cd "$REPO_DIR" || exit 1
		git sparse-checkout set "$@"
		mkdir -p "$PACKAGE_DIR"
		mv -f "$@" "$PACKAGE_DIR"
	); then
		rm -rf "$REPO_DIR"
		return 1
	fi

	rm -rf "$REPO_DIR"
}

OPENWRT_ROOT_DIR() {
	echo "$OPENWRT_ROOT"
}

PACKAGE_WORK_DIR() {
	echo "$OPENWRT_PACKAGE_DIR"
}

RUN_FEEDS_INSTALL() {
	local ROOT_DIR
	ROOT_DIR=$(OPENWRT_ROOT_DIR)

	(cd "$ROOT_DIR" && ./scripts/feeds install -a)
}

FEEDS_WORK_DIR() {
	echo "$OPENWRT_ROOT/feeds"
}

git_package_clone() {
	local REPO_URL=$1
	local TARGET_NAME=$2
	local REPO_BRANCH=${3:-}
	local PACKAGE_DIR

	PACKAGE_DIR=$(PACKAGE_WORK_DIR)
	rm -rf "$PACKAGE_DIR/$TARGET_NAME"
	if [ -n "$REPO_BRANCH" ]; then
		git clone --depth 1 --single-branch --branch "$REPO_BRANCH" "$REPO_URL" "$PACKAGE_DIR/$TARGET_NAME"
	else
		git clone "$REPO_URL" "$PACKAGE_DIR/$TARGET_NAME"
	fi
}

PATCH_DAED() {
	local DAED_MAKEFILE
	local DAED_INIT

	DAED_MAKEFILE="$(PACKAGE_WORK_DIR)/dae/daed/Makefile"
	DAED_INIT="$(PACKAGE_WORK_DIR)/dae/luci-app-daed/root/etc/init.d/luci_daed"
	if [ ! -f "$DAED_MAKEFILE" ]; then
		echo "daed Makefile not found: $DAED_MAKEFILE" >&2
		return 1
	fi

	awk '
	{
		if ($0 ~ /^define Build\/Compile$/) {
			in_compile = 1
		}
		if ($0 ~ /GOFLAGS="-trimpath -buildvcs=false -pgo=auto"/) {
			sub(/GOFLAGS="-trimpath -buildvcs=false -pgo=auto"/, "GOFLAGS=\"-mod=mod -trimpath -buildvcs=false -pgo=auto\"")
		}
		if ($0 ~ /^[[:space:]]*git clone https:\/\/github.com\/daeuniverse\/dae-wing \$\(PKG_BUILD_DIR\) && \\$/) {
			print "\t\trm -rf $(PKG_BUILD_DIR) ; \\"
		}
		if ($0 ~ /^[[:space:]]*pnpm install ; \\$/) {
			sub(/pnpm install ; \\/, "pnpm install --no-frozen-lockfile ; \\")
		}
		gsub(/github.com\/daeuniverse\/quic-go/, "github.com/olicesx/quic-go")
		if (in_compile && $0 ~ /^[[:space:]]*go generate \.\/\.\.\. ; \\$/) {
			print "\t\tgo mod tidy ; \\"
		}
		print
		if (in_compile && $0 ~ /^[[:space:]]*pushd \$\(PKG_BUILD_DIR\) ; \\$/) {
			print "\t\tset -e ; \\"
		}
		if (in_compile && $0 ~ /^[[:space:]]*cd dae-core ; \\$/) {
			print "\t\tgo mod tidy ; \\"
		}
		if ($0 ~ /^endef$/ && in_compile) {
			in_compile = 0
		}
	}
	' "$DAED_MAKEFILE" >"$DAED_MAKEFILE.tmp" && mv "$DAED_MAKEFILE.tmp" "$DAED_MAKEFILE"

	if [ -f "$DAED_INIT" ]; then
		sed -i 's|/run/i\\  procd_set_param|/procd_set_param command/i \\\tprocd_set_param|g' "$DAED_INIT"
	fi
}

UPDATE_PODMAN() {
	local PODMAN_REPO="https://github.com/Zerogiven-OpenWRT-Packages/luci-app-podman.git"
	local PACKAGE_DIR
	local TARGET_DIR

	PACKAGE_DIR=$(PACKAGE_WORK_DIR)
	TARGET_DIR="$PACKAGE_DIR/luci-app-podman"

	rm -rf "$TARGET_DIR"
	if ! git clone --depth 1 --single-branch --recursive "$PODMAN_REPO" "$TARGET_DIR"; then
		return 1
	fi

	if [ ! -f "$TARGET_DIR/Makefile" ]; then
		echo "luci-app-podman Makefile not found: $TARGET_DIR/Makefile" >&2
		return 1
	fi
}

UPDATE_LANSPEED() {
	local LANSPEED_REPO="https://github.com/qimaoww/luci-app-lanspeed.git"
	local PACKAGE_DIR
	local TMP_DIR
	local NSS_CONTROL_KBUILD

	PACKAGE_DIR=$(PACKAGE_WORK_DIR)
	TMP_DIR=$(mktemp -d)
	NSS_CONTROL_KBUILD="$TMP_DIR/net/lanspeed-nss-control/src/Makefile"

	rm -rf \
		"$PACKAGE_DIR/luci-app-lanspeed" \
		"$PACKAGE_DIR/lanspeedd" \
		"$PACKAGE_DIR/lanspeed-nss-control"
	if ! git clone --depth 1 --single-branch "$LANSPEED_REPO" "$TMP_DIR"; then
		rm -rf "$TMP_DIR"
		return 1
	fi

	if [ ! -f "$TMP_DIR/applications/luci-app-lanspeed/Makefile" ]; then
		echo "luci-app-lanspeed Makefile not found in $LANSPEED_REPO" >&2
		rm -rf "$TMP_DIR"
		return 1
	fi

	if [ ! -f "$TMP_DIR/net/lanspeedd/Makefile" ]; then
		echo "lanspeedd Makefile not found in $LANSPEED_REPO" >&2
		rm -rf "$TMP_DIR"
		return 1
	fi
	if [ ! -f "$TMP_DIR/net/lanspeed-nss-control/Makefile" ]; then
		echo "lanspeed-nss-control Makefile not found in $LANSPEED_REPO" >&2
		rm -rf "$TMP_DIR"
		return 1
	fi
	if [ ! -f "$NSS_CONTROL_KBUILD" ]; then
		echo "lanspeed-nss-control Kbuild Makefile not found in $LANSPEED_REPO" >&2
		rm -rf "$TMP_DIR"
		return 1
	fi

	cp -rf "$TMP_DIR/applications/luci-app-lanspeed" "$PACKAGE_DIR/luci-app-lanspeed"
	cp -rf "$TMP_DIR/net/lanspeedd" "$PACKAGE_DIR/lanspeedd"

	# The package passes NSS headers through EXTRA_CFLAGS, so its Kbuild file
	# must opt in to those flags or nss_api_if.h cannot be found.
	if grep -rqs --include=Makefile '^define[[:space:]]\+KernelPackage/qca-nss-drv' \
		"$(OPENWRT_ROOT_DIR)/package" "$(FEEDS_WORK_DIR)"; then
		if ! grep -Eq '^[[:space:]]*(subdir-)?ccflags-y[[:space:]]*\+?=[[:space:]]*\$\(EXTRA_CFLAGS\)([[:space:]]|$)' "$NSS_CONTROL_KBUILD"; then
			sed -i '1i ccflags-y += $(EXTRA_CFLAGS)' "$NSS_CONTROL_KBUILD"
		fi
		cp -rf "$TMP_DIR/net/lanspeed-nss-control" "$PACKAGE_DIR/lanspeed-nss-control"
	else
		# 源码树里没有 qca-nss-drv（immortalwrt owrt 分支只有 nss-wifi-drv），
		# 它的 <nss_api_if.h> 就无从得到，硬编这份 kmod 会直接编译失败。
		# 这种情况下关掉默认在 qualcommax 上开启的 NSS 开关，
		# 并摘掉 lanspeedd 对缺失 kmod 的依赖，只保留 TC-BPF 路径。
		echo "qca-nss-drv not found in source tree, disable lanspeed NSS acceleration" >&2
		sed -i 's/^\([[:space:]]*\)default y if TARGET_qualcommax$/\1default n/' "$PACKAGE_DIR/luci-app-lanspeed/Makefile"
		sed -i 's/^LANSPEED_NSS_CONTROL_DEPENDS:=.*/LANSPEED_NSS_CONTROL_DEPENDS:=/' "$PACKAGE_DIR/lanspeedd/Makefile"
		if grep -q 'default y if TARGET_qualcommax' "$PACKAGE_DIR/luci-app-lanspeed/Makefile"; then
			echo "failed to disable lanspeed NSS support" >&2
			return 1
		fi
	fi

	rm -rf "$TMP_DIR"
}

UPDATE_LUCKY() {
  local lucky_repo="https://github.com/gdy666/luci-app-lucky.git"
  local lucky_release_root="https://release.66666.host"
  local package_dir
  local tmp_dir candidate_tag candidate_base candidate_url
  local lucky_tag="" lucky_binary_version="" lucky_package_version=""
  local lucky_makefile=""

  # 发布服务器(release.66666.host)走了 TencentEdgeOne CDN，同一地址有时返回 JSON
  # 有时返回 HTML（run 677/678/685/686 均因拿到 HTML 导致 jq 解析失败而中断），
  # 因此不再依赖 jq：从 JSON 的 "name" 字段或 HTML 的 href 链接里提取
  # v主.次.补丁[beta数字] 形式的目录名，按版本号数值从大到小逐个探测可用性。
  package_dir=$(PACKAGE_WORK_DIR)
  lucky_makefile="$package_dir/lucky/Makefile"

  while IFS= read -r candidate_tag; do
    candidate_base="${candidate_tag#v}"
    candidate_base="${candidate_base%%beta*}"
    candidate_url="$lucky_release_root/$candidate_tag/${candidate_base}_lucky_docker/lucky_${candidate_base}_Linux_arm64_lucky_docker.tar.gz"
    if curl --retry 3 --retry-all-errors --connect-timeout 15 --max-time 60 \
        -fsIL "$candidate_url" >/dev/null 2>&1; then
      lucky_tag="$candidate_tag"
      lucky_binary_version="$candidate_base"
      break
    fi
    echo "[packages] Lucky release not usable, trying next: $candidate_tag" >&2
  done < <(
    curl --retry 3 --retry-all-errors --connect-timeout 15 --max-time 60 \
      -fsSL -H 'Accept: application/json' "$lucky_release_root/" |
      grep -oE '"name":[[:space:]]*"v[0-9]+\.[0-9]+\.[0-9]+(beta[0-9]*)?"|href="\./v[0-9]+\.[0-9]+\.[0-9]+(beta[0-9]*)?/"' |
      sed -e 's/^"name":[[:space:]]*"//' -e 's/^href="\.\///' -e 's/"$//' -e 's/\/$//' |
      sort -Vru
  )

  if [ -z "$lucky_tag" ]; then
    echo "[packages] no usable Lucky release was found on $lucky_release_root" >&2
    return 1
  fi

  lucky_package_version="${lucky_tag#v}"
  # apk-tools 要求预发布后缀(beta)以下划线分隔
  lucky_package_version="${lucky_package_version/beta/_beta}"
  echo "[packages] latest Lucky release: $lucky_package_version ($lucky_tag)"

  rm -rf "$package_dir/lucky" "$package_dir/luci-app-lucky"
  find "$(FEEDS_WORK_DIR)" -maxdepth 4 -type d \
    \( -name lucky -o -name luci-app-lucky \) \
    -prune -exec rm -rf {} + 2>/dev/null || true

  tmp_dir=$(mktemp -d)
  if ! git clone --depth=1 --filter=blob:none --no-checkout "$lucky_repo" "$tmp_dir"; then
    rm -rf "$tmp_dir"
    return 1
  fi
  if ! (
    cd "$tmp_dir" || exit 1
    git sparse-checkout init --cone
    git sparse-checkout set luci-app-lucky lucky
    git checkout --quiet
  ); then
    rm -rf "$tmp_dir"
    return 1
  fi
  cp -rf "$tmp_dir/luci-app-lucky" "$package_dir/luci-app-lucky"
  cp -rf "$tmp_dir/lucky" "$package_dir/lucky"
  rm -rf "$tmp_dir"

  [[ -f "$lucky_makefile" ]] || {
    echo "[packages] Lucky Makefile not found at $lucky_makefile" >&2
    return 1
  }
  # gdy666 的 lucky/Makefile 已改为标准 PKG_SOURCE 下载机制(默认从 GitHub Releases 拉稳定版)，
  # 这里改指到发布服务器并强制使用 lucky_docker 归档：aarch64(arm64)/armv7/i386/x86_64。
  # 注意 LUCKY_RELEASE_VARIANT/SUFFIX 必须用递归赋值(=)，因为插入位置在 LUCKY_ARCH 的
  # ifeq 判定之前，若用立即展开(:=)会拿到空的 LUCKY_ARCH，导致 arm64 误选普通版。
  sed -i \
    -e "s|^PKG_VERSION:=.*|PKG_VERSION:=$lucky_package_version|" \
    -e "s|^PKG_SOURCE:=.*|PKG_SOURCE:=lucky_${lucky_binary_version}_Linux_\$(LUCKY_ARCH)\$(LUCKY_RELEASE_SUFFIX).tar.gz|" \
    -e "s|^PKG_SOURCE_URL:=.*|PKG_SOURCE_URL:=$lucky_release_root/$lucky_tag/${lucky_binary_version}_\$(LUCKY_RELEASE_VARIANT)|" \
    -e '/^PKG_RELEASE:=/a LUCKY_DOCKER_ARCHS:=arm64 armv7 i386 x86_64' \
    -e '/^PKG_RELEASE:=/a LUCKY_RELEASE_VARIANT=$(if $(filter $(LUCKY_ARCH),$(LUCKY_DOCKER_ARCHS)),lucky_docker,lucky)' \
    -e '/^PKG_RELEASE:=/a LUCKY_RELEASE_SUFFIX=$(if $(filter $(LUCKY_ARCH),$(LUCKY_DOCKER_ARCHS)),_lucky_docker)' \
    "$lucky_makefile"

  if ! grep -Fq "PKG_VERSION:=$lucky_package_version" "$lucky_makefile" ||
    ! grep -Fq 'LUCKY_DOCKER_ARCHS:=arm64 armv7 i386 x86_64' "$lucky_makefile" ||
    ! grep -Fq "PKG_SOURCE:=lucky_${lucky_binary_version}_Linux_\$(LUCKY_ARCH)\$(LUCKY_RELEASE_SUFFIX).tar.gz" "$lucky_makefile" ||
    ! grep -Fq "PKG_SOURCE_URL:=$lucky_release_root/$lucky_tag/${lucky_binary_version}_\$(LUCKY_RELEASE_VARIANT)" "$lucky_makefile"; then
    echo "[packages] failed to update Lucky Makefile for $lucky_package_version" >&2
    return 1
  fi

  if [ -f "$package_dir/lucky/files/luckyuci" ]; then
    sed -i "s/option enabled '1'/option enabled '0'/g" "$package_dir/lucky/files/luckyuci"
    sed -i "s/option logger '1'/option logger '0'/g" "$package_dir/lucky/files/luckyuci"
  fi
}
UPDATE_LUCKY || exit 1

#删除官方的默认插件
# rm -rf ../feeds/luci/applications/luci-app-{passwall*,mosdns,dockerman,dae*,bypass*}
# rm -rf ../feeds/packages/net/{shadowsocks-rust,shadowsocksr-libev,xray*,v2ray*,dae*,sing-box,geoview}
rm -rf "$(FEEDS_WORK_DIR)"/luci/applications/luci-app-dae*
rm -rf "$(FEEDS_WORK_DIR)"/packages/net/dae*

# QiuSimons luci-app-daed
git_package_clone https://github.com/QiuSimons/luci-app-daed dae kix
PATCH_DAED || exit 1
mkdir -p ./package/libcron && wget -O ./package/libcron/Makefile https://raw.githubusercontent.com/immortalwrt/packages/refs/heads/master/libs/libcron/Makefile

# # luci-app-daed-next
# git clone https://github.com/sbwml/luci-app-daed-next package/daed-next

git_sparse_clone main https://github.com/kenzok8/small-package daed-next luci-app-daed-next gost luci-app-gost luci-app-adguardhome

git_sparse_clone main https://github.com/kiddin9/op-packages luci-app-cloudflarespeedtest luci-app-wechatpush || exit 1

# docker：改用官方 feeds（luci: luci-app-dockerman；packages: docker/dockerd/docker-compose，dockerd 29.6.1）。
# 不再克隆 kiddin9/op-packages 的 dockerd(27.3.1)：其仅有 iptables 兼容层，
# 由下方 PATCH_DOCKER_NATIVE_NFTABLES 切换到 Docker Engine 原生 nftables 后端
# （daemon.json "firewall-backend": "nftables"，需 moby >= 28.4，feeds 已满足）。
# git_sparse_clone main https://github.com/kiddin9/op-packages luci-app-dockerman dockerd || exit 1

# git clone --depth 1 --single-branch https://github.com/breeze303/openwrt-podman package/podman
UPDATE_PODMAN || exit 1

# libffi 从 feeds 迁回核心仓库后的补位。
# immortalwrt/packages 70ac3a84(2026-10-19) 删除了 libs/libffi(提交说明为
# "move to core repo")，对应实现是 immortalwrt/openwrt 9b835ec6 + 32bec3df。
# 但 VIKINGYFY/immortalwrt 的 main/owrt 分支都还没同步，结果是两边都没有 libffi：
# run 700 中 python3 编译 _ctypes 报 "fatal error: ffi.h: No such file or directory"，
# 同时 glib2 / lua-ffi / micropython / node-ffi-napi 全部提示
# "has a dependency on 'libffi', which does not exist"，整个固件构建中断。
# 因此在 feeds 安装前检查：核心已有 libffi(上游同步完成)或 feeds 仍有 libffi 时跳过，
# 否则从核心仓库固定提交取回 Makefile。用 sha 固定可避免上游后续改动带来的漂移。
RESTORE_LIBFFI() {
	local ROOT_DIR PACKAGE_DIR LIBFFI_MAKEFILE
	local LIBFFI_URL="https://raw.githubusercontent.com/immortalwrt/immortalwrt/32bec3df4163228f00dd1cd054a28e7053f4d2ac/package/libs/libffi/Makefile"

	ROOT_DIR=$(OPENWRT_ROOT_DIR)
	PACKAGE_DIR=$(PACKAGE_WORK_DIR)
	LIBFFI_MAKEFILE="$PACKAGE_DIR/libs/libffi/Makefile"

	if [ -f "$ROOT_DIR/package/libs/libffi/Makefile" ] ||
		[ -f "$ROOT_DIR/feeds/packages/libs/libffi/Makefile" ]; then
		echo "[packages] libffi already provided by core/feeds"
		return 0
	fi

	mkdir -p "$(dirname "$LIBFFI_MAKEFILE")"
	if ! curl -fsSL --retry 3 --retry-all-errors --connect-timeout 15 --max-time 60 \
		-o "$LIBFFI_MAKEFILE" "$LIBFFI_URL" || [ ! -s "$LIBFFI_MAKEFILE" ]; then
		rm -rf "$(dirname "$LIBFFI_MAKEFILE")"
		# libs 可能是本函数新建的空目录，非空时 rmdir 会失败，属正常情况
		rmdir "$PACKAGE_DIR/libs" 2>/dev/null || true
		echo "[packages] failed to download libffi Makefile: $LIBFFI_URL" >&2
		return 1
	fi

	# 校验下载到的是真正的 libffi 包：包名正确且带完整 sha256 校验值
	if ! grep -q '^PKG_NAME:=libffi$' "$LIBFFI_MAKEFILE" ||
		! grep -Eq '^PKG_HASH:=[0-9a-f]{64}$' "$LIBFFI_MAKEFILE"; then
		rm -rf "$(dirname "$LIBFFI_MAKEFILE")"
		rmdir "$PACKAGE_DIR/libs" 2>/dev/null || true
		echo "[packages] invalid libffi Makefile: $LIBFFI_MAKEFILE" >&2
		return 1
	fi

	echo "[packages] restored libffi from immortalwrt core (feeds dropped it on 2026-10-19)"
}
RESTORE_LIBFFI || exit 1

RUN_FEEDS_INSTALL || exit 1

# Docker Engine 原生 nftables 后端（方案移植自 minihuber/openwrt-7.X）。
# - 去掉 dockerd 硬依赖的 iptables/ip6tables/kmod-ipt-* 兼容层，改为 +firewall4 +kmod-br-netfilter
# - dockerd.init 注入 UCI firewall_backend（默认 nftables），写入 daemon.json 的 "firewall-backend"
# - 删除 iptables_add_blocking_rule（原生 nft 表自行处理阻断，LuCI 不再报「检测到旧版规则」）
# - 注入 enable_cgroup_controllers，确保 cgroup v2 控制器在 procd 实例 cgroup 创建前启用
# - 内置 uci-defaults 首次开机归一：新刷/旧固件升级（sysupgrade 保留旧 /etc/config/dockerd）
#   都会自动补写 firewall_backend='nftables' 并 commit，对用户无感（哪怕之前是混合规则）
# 目标 package/feeds/packages/dockerd 为 symlink 指向 feeds/，重跑 feeds install 不会回滚补丁。
PATCH_DOCKER_NATIVE_NFTABLES() {
	local ROOT_DIR DOCKERD_DIR DOCKERD_MAKEFILE DOCKERD_INIT DOCKERD_CONFIG

	ROOT_DIR=$(OPENWRT_ROOT_DIR)
	DOCKERD_DIR="$ROOT_DIR/package/feeds/packages/dockerd"
	DOCKERD_MAKEFILE="$DOCKERD_DIR/Makefile"
	DOCKERD_INIT="$DOCKERD_DIR/files/dockerd.init"
	DOCKERD_CONFIG="$DOCKERD_DIR/files/etc/config/dockerd"

	for path in "$DOCKERD_MAKEFILE" "$DOCKERD_INIT" "$DOCKERD_CONFIG"; do
		[ -f "$path" ] || {
			echo "[packages] Docker nftables patch target missing: $path" >&2
			return 1
		}
	done

	# 幂等：已打过的锚点跳过，feeds 升级导致锚点漂移时立即报错
	python3 - "$DOCKERD_MAKEFILE" "$DOCKERD_INIT" <<'PATCH_DOCKER'
import re
import sys
from pathlib import Path

makefile_path = Path(sys.argv[1])
init_path = Path(sys.argv[2])

makefile_lines = makefile_path.read_text().splitlines()
forbidden = re.compile(
    r"^\s*\+(?:"
    r"iptables(?:-nft|-mod-extra)?|"
    r"IPV6:ip6tables(?:-nft)?|"
    r"IPV6:kmod-ipt-nat6|"
    r"kmod-ipt-nat|kmod-ipt-physdev|kmod-nf-ipvs"
    r")\s*\\$"
)
native = re.compile(r"^\s*\+(?:firewall4|kmod-br-netfilter)\s*\\$")
makefile_lines = [
    line for line in makefile_lines
    if not forbidden.search(line) and not native.search(line)
]
anchors = [index for index, line in enumerate(makefile_lines) if line.strip() == "+containerd \\"]
if len(anchors) != 1:
    raise SystemExit(f"expected one dockerd +containerd dependency, found {len(anchors)}")
makefile_lines[anchors[0] + 1:anchors[0] + 1] = [
    "    +firewall4 \\", "    +kmod-br-netfilter \\"
]
makefile_text = "\n".join(makefile_lines) + "\n"
install_anchor = "\t$(INSTALL_CONF) ./files/etc/config/dockerd $(1)/etc/config/dockerd\n"
install_block = (
    "\n"
    "\t# Force the native nftables backend on first boot (fresh installs and upgrades)\n"
    "\t$(INSTALL_DIR) $(1)/etc/uci-defaults\n"
    "\t$(INSTALL_BIN) ./files/etc/uci-defaults/99-dockerd-native-nftables \\\n"
    "\t\t$(1)/etc/uci-defaults/99-dockerd-native-nftables\n"
)
if "99-dockerd-native-nftables" not in makefile_text:
    if install_anchor not in makefile_text:
        raise SystemExit("could not patch dockerd install section for uci-defaults")
    makefile_text = makefile_text.replace(install_anchor, install_anchor + install_block, 1)
makefile_path.write_text(makefile_text)

content = init_path.read_text()

def replace_required(old, new, description):
    global content
    if new in content:
        return
    if old not in content:
        raise SystemExit(f"could not patch {description} in {init_path}")
    content = content.replace(old, new, 1)

cgroup_function = """\
enable_cgroup_controllers() {
\tlocal controller path

\t[ -f /sys/fs/cgroup/cgroup.controllers ] || return 0
\t[ -w /sys/fs/cgroup/cgroup.subtree_control ] || return 0

\t# procd places dockerd in /services/dockerd/instance1.  Docker probes
\t# memory.swap.max in that cgroup, so enable the resource controllers at
\t# each required parent before procd creates the instance cgroup.
\tmkdir -p /sys/fs/cgroup/services/dockerd
\tfor path in /sys/fs/cgroup /sys/fs/cgroup/services /sys/fs/cgroup/services/dockerd; do
\t\t[ -f "${path}/cgroup.controllers" ] || continue
\t\tfor controller in cpuset cpu io memory pids; do
\t\t\tgrep -qw "${controller}" "${path}/cgroup.controllers" || continue
\t\t\techo "+${controller}" >"${path}/cgroup.subtree_control" 2>/dev/null || logger -t dockerd-init -p notice "failed to enable ${controller} in ${path}"
\t\tdone
\tdone
}

"""
if cgroup_function not in content:
    if "process_config() {" not in content:
        raise SystemExit("could not patch dockerd cgroup preparation function")
    content = content.replace("process_config() {", cgroup_function + "process_config() {", 1)

replace_required(
    "\tlocal alt_config_file data_root log_level iptables ip6tables bip\n",
    "\tlocal alt_config_file data_root log_level iptables ip6tables firewall_backend bip\n",
    "the dockerd process_config variable list",
)
replace_required(
    "\tlocal nofile=$(cat /proc/sys/fs/nr_open)\n\n\tprocess_config\n",
    "\tlocal nofile=$(cat /proc/sys/fs/nr_open)\n\n\tenable_cgroup_controllers\n\tprocess_config\n",
    "the dockerd cgroup preparation call",
)
replace_required(
    '\tconfig_get_bool ip6tables globals ip6tables "0"\n',
    '\tconfig_get_bool ip6tables globals ip6tables "0"\n'
    '\tconfig_get firewall_backend globals firewall_backend "nftables"\n',
    "the dockerd firewall_backend UCI read",
)
replace_required(
    '\tjson_add_boolean "ip6tables" "${ip6tables}"\n',
    '\tjson_add_boolean "ip6tables" "${ip6tables}"\n'
    '\tjson_add_string "firewall-backend" "${firewall_backend}"\n',
    "the dockerd firewall-backend JSON setting",
)

content = content.replace(
    '\t[ "${iptables}" -eq "1" ] && config_foreach iptables_add_blocking_rule firewall\n',
    "",
)
function_start = content.find("iptables_add_blocking_rule() {")
if function_start != -1:
    function_end = content.find("\nstop_service() {", function_start)
    if function_end == -1:
        raise SystemExit(f"could not remove iptables_add_blocking_rule from {init_path}")
    content = content[:function_start] + content[function_end + 1:]
init_path.write_text(content)
PATCH_DOCKER

	cat >"$DOCKERD_CONFIG" <<'DOCKERD_UCI'
# Docker Engine settings rendered to /tmp/dockerd/daemon.json by procd.
config globals 'globals'
	option data_root '/opt/docker/'
	option log_level 'warn'
	option firewall_backend 'nftables'
	option iptables '1'

config proxies 'proxies'
DOCKERD_UCI

	# 首次开机归一（新刷 + 旧固件升级都生效）：
	# sysupgrade 会保留旧的 /etc/config/dockerd（没有 firewall_backend 选项），
	# 本脚本开机早期（S10boot，早于 dockerd START=99）补写选项并 commit，用户无感。
	mkdir -p "$DOCKERD_DIR/files/etc/uci-defaults"
	cat >"$DOCKERD_DIR/files/etc/uci-defaults/99-dockerd-native-nftables" <<'UCIDEFAULTS'
#!/bin/sh
# Docker Engine native nftables backend: force-align on first boot.
# Covers fresh installs and sysupgrade from mixed iptables/nftables images
# (old /etc/config/dockerd is preserved). This firmware ships no iptables
# frontend, so any other value would leave Docker without firewall rules.
[ -f /etc/config/dockerd ] || exit 0

uci -q get dockerd.globals >/dev/null || uci -q set dockerd.globals='globals'
uci -q set dockerd.globals.firewall_backend='nftables'
uci -q commit dockerd

exit 0
UCIDEFAULTS
	chmod 0755 "$DOCKERD_DIR/files/etc/uci-defaults/99-dockerd-native-nftables"

	# 验收：任一关键点缺失即失败（防 feeds 升级后锚点漂移静默回退）
	grep -q '^    +firewall4 \\' "$DOCKERD_MAKEFILE" &&
	grep -q '^    +kmod-br-netfilter \\' "$DOCKERD_MAKEFILE" &&
	! grep -Eq '^[[:space:]]*\+(iptables|ip6tables|IPV6:ip6tables|IPV6:kmod-ipt-nat6|kmod-ipt-nat|kmod-ipt-physdev|kmod-nf-ipvs)' "$DOCKERD_MAKEFILE" &&
	grep -qF 'config_get firewall_backend globals firewall_backend "nftables"' "$DOCKERD_INIT" &&
	grep -qF 'json_add_string "firewall-backend" "${firewall_backend}"' "$DOCKERD_INIT" &&
	! grep -q 'iptables_add_blocking_rule' "$DOCKERD_INIT" &&
	grep -qF 'enable_cgroup_controllers' "$DOCKERD_INIT" &&
	grep -qF "option firewall_backend 'nftables'" "$DOCKERD_CONFIG" || {
		echo "[packages] failed to configure Docker native nftables backend" >&2
		return 1
	}

	# uci-defaults 归一脚本必须存在且被 Makefile 安装（防 feeds 升级后静默丢失）
	grep -qF '99-dockerd-native-nftables' "$DOCKERD_MAKEFILE" &&
	[ -x "$DOCKERD_DIR/files/etc/uci-defaults/99-dockerd-native-nftables" ] &&
	grep -qF "firewall_backend='nftables'" "$DOCKERD_DIR/files/etc/uci-defaults/99-dockerd-native-nftables" || {
		echo "[packages] failed to install dockerd uci-defaults for nftables migration" >&2
		return 1
	}

	echo "[packages] Docker native nftables backend configured (firewall-backend=nftables, no iptables compat)"
}
PATCH_DOCKER_NATIVE_NFTABLES || exit 1

PATCH_NGINX() {
	local ROOT_DIR
	local NGINX_UTIL_DIR
	local NGINX_CONFIG
	local UCI_TEMPLATE
	local UCI_DEFAULTS_DIR
	local UCI_DEFAULTS_FILE
	local NGINX_CONFIG_URL="https://r2.lovelyy.eu.org/raw/immortalwrt/nginx/ngnx.conf"

	ROOT_DIR=$(OPENWRT_ROOT_DIR)
	NGINX_UTIL_DIR="$ROOT_DIR/feeds/packages/net/nginx-util"
	NGINX_CONFIG="$NGINX_UTIL_DIR/files/nginx.config"
	UCI_TEMPLATE="$NGINX_UTIL_DIR/files/uci.conf.template"
	UCI_DEFAULTS_DIR="$ROOT_DIR/package/base-files/files/etc/uci-defaults"
	UCI_DEFAULTS_FILE="$UCI_DEFAULTS_DIR/99-nginx-large-client-header"

	if [ ! -d "$NGINX_UTIL_DIR/files" ]; then
		echo "nginx-util files directory not found: $NGINX_UTIL_DIR/files" >&2
		return 1
	fi

	echo "Patch nginx config: $NGINX_CONFIG"
	if ! wget -O "$NGINX_CONFIG" "$NGINX_CONFIG_URL" || [ ! -s "$NGINX_CONFIG" ]; then
		echo "nginx config download failed: $NGINX_CONFIG_URL" >&2
		return 1
	fi

	if ! grep -q "large_client_header_buffers.*8 32k" "$NGINX_CONFIG"; then
		echo "nginx config patch missing large_client_header_buffers: $NGINX_CONFIG" >&2
		return 1
	fi

	if [ -f "$UCI_TEMPLATE" ]; then
		sed -i 's/^[[:space:]]*large_client_header_buffers .*/large_client_header_buffers 8 32k;/' "$UCI_TEMPLATE"
	else
		echo "nginx uci template not found: $UCI_TEMPLATE" >&2
		return 1
	fi

	if ! grep -q "large_client_header_buffers 8 32k;" "$UCI_TEMPLATE"; then
		echo "nginx uci template patch failed: $UCI_TEMPLATE" >&2
		return 1
	fi

	mkdir -p "$UCI_DEFAULTS_DIR"
cat >"$UCI_DEFAULTS_FILE" <<'EOF'
#!/bin/sh

uci -q get nginx._lan >/dev/null || uci set nginx._lan='server'
uci -q set nginx._lan.large_client_header_buffers='8 32k'
uci -q set nginx._lan.client_max_body_size='128M'
uci -q commit nginx

if [ -f /etc/nginx/uci.conf.template ]; then
	sed -i 's/^[[:space:]]*large_client_header_buffers .*/large_client_header_buffers 8 32k;/' /etc/nginx/uci.conf.template
fi

exit 0
EOF
	chmod +x "$UCI_DEFAULTS_FILE"
}

# 不再需要 Nginx：已改回 Uhttpd，跳过 nginx 配置补丁
# PATCH_NGINX || exit 1

# 查看在线端
git_package_clone https://github.com/zzsj0928/luci-app-pushbot luci-app-pushbot

# 移除 openwrt feeds 自带的核心库（保留已适配新版 Rust 打包的 shadow-tls）
rm -rf "$(FEEDS_WORK_DIR)"/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-libev,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,trojan-plus,tuic-client,v2ray-plugin,xray-plugin,geoview}
git_package_clone https://github.com/Openwrt-Passwall/openwrt-passwall-packages passwall-packages
# passwall-packages 自带的 sing-box(1.14.3) 与 viking 仓库的 sing-box(1.15.0_alpha12) 同名,
# 元数据扫描时后者被前者覆盖,导致 luci-app-homeproxy(依赖 sing-box>=1.15.0_alpha10)
# 在 package/install 阶段依赖冲突(run 688/689 因此失败)。passwall 对 sing-box 无版本
# 约束(仅 select PACKAGE_sing-box),删掉这份旧的,统一使用 viking 的新版。
rm -rf "$(PACKAGE_WORK_DIR)"/passwall-packages/sing-box
# passwall-packages 里的 shadow-tls / smartdns 仍是旧式 Rust Makefile；改用 feeds
# 中已适配新版核心 Rust 打包的版本。shadowsocks-rust 保留 passwall 自带版本（1.25.0，
# 走在线 crates 拉取，由下方 MIGRATE_RUST_PACKAGE_HELPERS 补 CARGO_PKG_ARGS:=--locked）。
rm -rf \
	"$(PACKAGE_WORK_DIR)"/passwall-packages/shadow-tls \
	"$(PACKAGE_WORK_DIR)"/passwall-packages/smartdns
# 移除 openwrt feeds 过时的luci版本
rm -rf "$(FEEDS_WORK_DIR)"/luci/applications/luci-app-passwall
git_package_clone https://github.com/Openwrt-Passwall/openwrt-passwall passwall-luci

UPDATE_LANSPEED || exit 1

# 本地追加克隆的包（lanspeed 等）也要迁移到 OpenWrt 核心 Rust 辅助 Makefile，
# 否则 feeds/packages/lang/rust 已移除后 defconfig/编译会报文件不存在。
MIGRATE_RUST_PACKAGE_HELPERS
