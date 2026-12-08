#!/bin/sh
# Restore the newest backup created by install.sh
set -eu
DEST="/www/luci-static/resources/view"
MENU="/usr/share/luci/menu.d"

restore() {
  dir="$1"; base="$2"
  latest="$(ls -1 "$dir/$base.uu.bak-"* 2>/dev/null | tail -n 1 || true)"
  if [ -n "$latest" ]; then
    cp -f "$latest" "$dir/$base"
    printf 'restored %s from %s\n' "$base" "$latest"
  else
    printf 'no backup for %s\n' "$base"
  fi
}

[ "$(id -u)" = "0" ] || { echo "run as root" >&2; exit 1; }
restore "$DEST/nlbw" "display.js"
restore "$DEST" "nlbw.css"
restore "$MENU" "luci-app-nlbwmon.json"
rm -f /tmp/luci-indexcache* 2>/dev/null || true
/etc/init.d/uhttpd restart >/dev/null 2>&1 || true
echo "done. hard refresh the LuCI page."
