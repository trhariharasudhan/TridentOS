#!/bin/bash
# Static checks for the TridentOS build config. Runs anywhere (no root, no build).
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
err() { echo "FAIL: $*"; fail=1; }

# Scripts exist and are executable.
for f in auto/config auto/build auto/clean config/hooks/normal/*.hook.chroot config/includes.chroot/usr/local/bin/trident-check; do
	[ -x "$f" ] || err "$f is not executable"
done

# Package lists: no duplicates across lists, no stray spaces.
dups=$(grep -hv '^\s*#' config/package-lists/*.list.chroot | sed '/^\s*$/d' | sort | uniq -d)
[ -z "$dups" ] || err "duplicate packages: $dups"
grep -nE '\s+$' config/package-lists/*.list.chroot && err "trailing whitespace in package lists"

# Security packages the hook relies on are listed.
for p in ufw apparmor unattended-upgrades desktop-base; do
	grep -qx "$p" config/package-lists/*.list.chroot || err "package $p missing (the hook needs it)"
done

# sysctl file: every line is a comment or key = value.
grep -vE '^\s*(#.*)?$|^[a-z0-9_.]+ = [0-9]+$' config/includes.chroot/etc/sysctl.d/99-tridentos.conf && err "bad sysctl line"

# Boot line keeps AppArmor on.
grep -q 'apparmor=1 security=apparmor' auto/config || err "AppArmor missing from the boot line"

# Wallpaper is a real PNG.
head -c 8 config/includes.chroot/usr/share/backgrounds/tridentos/wallpaper.png | od -An -c | grep -q 'P   N   G' || err "wallpaper is not a PNG"

# trident-check runs and prints its summary (on any Linux; results don't matter here).
out=$(bash config/includes.chroot/usr/local/bin/trident-check || true)
echo "$out" | grep -q 'to fix' || err "trident-check did not finish"

[ "$fail" -eq 0 ] && echo "config OK"
exit "$fail"
