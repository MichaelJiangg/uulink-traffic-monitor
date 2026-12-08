#!/bin/sh
# UU NLBW Theme Pack
# Tech-palette charts + mobile layout for luci-app-nlbwmon (OpenWrt 25.x)
set -eu

RAW="${UU_NLBW_RAW:-https://raw.githubusercontent.com/MichaelJiangg/uulink-traffic-monitor/main}"
BASE="$RAW/files"
DEST="/www/luci-static/resources/view"
MENU="/usr/share/luci/menu.d"
STAMP="$(date +%Y%m%d-%H%M%S)"

log() { printf '%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" = "0" ] || die "run as root"
[ -f /etc/openwrt_release ] || die "this is not an OpenWrt system"
command -v apk >/dev/null 2>&1 || die "OpenWrt 25.x (apk) is required"

RELEASE="$(. /etc/openwrt_release; printf '%s' "$DISTRIB_RELEASE")"
case "$RELEASE" in
  25.*) : ;;
  *) log "[warn] tested on OpenWrt 25.12, this is $RELEASE" ;;
esac

fetch() {
  if command -v wget >/dev/null 2>&1; then
    wget -q -O "$2" "$1"
  elif command -v curl >/dev/null 2>&1; then
    curl -fsSL -o "$2" "$1"
  else
    die "need wget or curl"
  fi
}

log "==> installing luci-app-nlbwmon"
apk add luci-app-nlbwmon luci-i18n-nlbwmon-zh-cn >/dev/null 2>&1 || \
  apk add luci-app-nlbwmon luci-i18n-nlbwmon-zh-cn

VER="$(apk list --installed 2>/dev/null | grep -o 'luci-app-nlbwmon-[0-9][^ ]*' | sed 's/^luci-app-nlbwmon-//' | head -1)"
case "$VER" in
  26.339*) : ;;
  "") log "[warn] luci-app-nlbwmon version not detected" ;;
  *) log "[warn] theme built for 26.339, found $VER - layout may differ" ;;
esac

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

log "==> downloading theme files"
fetch "$BASE/www/luci-static/resources/view/nlbw/display.js" "$TMP/display.js"
fetch "$BASE/www/luci-static/resources/view/nlbw.css" "$TMP/nlbw.css"
fetch "$BASE/usr/share/luci/menu.d/luci-app-nlbwmon.json" "$TMP/menu.json"

log "==> backing up originals"
[ -f "$DEST/nlbw/display.js" ] && cp -f "$DEST/nlbw/display.js" "$DEST/nlbw/display.js.uu.bak-$STAMP"
[ -f "$DEST/nlbw.css" ] && cp -f "$DEST/nlbw.css" "$DEST/nlbw.css.uu.bak-$STAMP"
[ -f "$MENU/luci-app-nlbwmon.json" ] && cp -f "$MENU/luci-app-nlbwmon.json" "$MENU/luci-app-nlbwmon.json.uu.bak-$STAMP"

log "==> applying files"
cp -f "$TMP/display.js" "$DEST/nlbw/display.js"
cp -f "$TMP/nlbw.css" "$DEST/nlbw.css"
cp -f "$TMP/menu.json" "$MENU/luci-app-nlbwmon.json"
chmod 644 "$DEST/nlbw/display.js" "$DEST/nlbw.css" "$MENU/luci-app-nlbwmon.json"

log "==> clearing LuCI caches"
rm -f /tmp/luci-indexcache* 2>/dev/null || true
/etc/init.d/uhttpd restart >/dev/null 2>&1 || true

log "done. reload the LuCI page (hard refresh) - Services > Bandwidth Monitor"
log "uninstall: sh uninstall.sh  (or restore the newest *.uu.bak-* files)"
