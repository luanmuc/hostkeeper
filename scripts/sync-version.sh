#!/bin/sh
# Single-source version sync: module.prop is canonical; regenerate fallback strings in package files.
# Usage: sh scripts/sync-version.sh [--check]
#   --check : exit 1 if any derived file is stale (does not write)
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT" || exit 1
MODE=${1:-write}
case $MODE in write|--check) ;; *) printf 'usage: %s [--check]\n' "$0" >&2; exit 2 ;; esac

VER=$(sed -n 's/^version=//p' module.prop | head -n 1)
VCODE=$(sed -n 's/^versionCode=//p' module.prop | head -n 1)
case $VER in v[0-9]*.[0-9]*.[0-9]*) ;; *) printf 'invalid version in module.prop: %s\n' "$VER" >&2; exit 1 ;; esac
case $VCODE in ''|*[!0-9]*) printf 'invalid versionCode in module.prop: %s\n' "$VCODE" >&2; exit 1 ;; esac
VER_NUM=${VER#v}

TMP=$(mktemp -d "${TMPDIR:-/tmp}/hk-sync.XXXXXX")
trap 'rm -rf "$TMP"' EXIT INT TERM

# hostkeeper.sh: fallback constants
sed -e "s/^HK_VER=.*/HK_VER=$VER/" -e "s/^HK_VCODE=.*/HK_VCODE=$VCODE/" hostkeeper.sh > "$TMP/hostkeeper.sh"
# customize.sh: fallback when module.prop missing
sed -e "4s#.*#[ -n \"\$HK_VER\" ] || HK_VER=$VER#" customize.sh > "$TMP/customize.sh"
# webroot/app.js: fallback UI version
sed -e "s/^  const VERSION = '.*';/  const VERSION = '$VER';/" -e "s/^  const VERSION_CODE = .*;/  const VERSION_CODE = $VCODE;/" webroot/app.js > "$TMP/app.js"
# webroot/index.html: brand, credits, three ?v= cache keys
sed -e "s/\\(id=\"ver\">\\)[^<]*<\\/span>/\\1$VER<\\/span>/" \
    -e "s/\\(id=\"credits-ver\">HostKeeper \\)[^ ]*/\\1$VER/" \
    -e "s/?v=[0-9][0-9]*\\.[0-9][0-9]*\\.[0-9][0-9]*/?v=$VER_NUM/g" webroot/index.html > "$TMP/index.html"

FAIL=0
check_diff() {
  src=$1; out=$2
  if ! cmp -s "$src" "$out"; then
    if [ "$MODE" = "--check" ]; then
      printf 'STALE %s\n' "$src" >&2
      FAIL=1
    else
      cp "$out" "$src"
      printf 'synced %s\n' "$src"
    fi
  fi
}
check_diff hostkeeper.sh "$TMP/hostkeeper.sh"
check_diff customize.sh "$TMP/customize.sh"
check_diff webroot/app.js "$TMP/app.js"
check_diff webroot/index.html "$TMP/index.html"
[ "$MODE" = "--check" ] && { [ "$FAIL" -eq 0 ] && printf 'version sync OK: %s (%s)\n' "$VER" "$VCODE"; exit "$FAIL"; }
printf 'version synced from module.prop: %s (%s)\n' "$VER" "$VCODE"
