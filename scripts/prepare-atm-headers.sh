#!/bin/sh
# linux-atm (pulled in by ppp) needs linux/atmsvc.h and friends. The 7.3 kernel
# no longer installs them into the toolchain, so copy the host's uapi copies
# into the staging include dirs before building.
set -e
TOP="$(cd "$(dirname "$0")/.." && pwd)"
[ -d "$TOP/staging_dir" ] || { echo "run after the toolchain exists"; exit 1; }
for d in "$TOP"/staging_dir/toolchain-*/include/linux; do
	[ -d "$d" ] || continue
	for h in /usr/include/linux/atm*.h; do
		[ -f "$h" ] || continue
		cp -n "$h" "$d/$(basename "$h")"
	done
done
for d in "$TOP"/build_dir/target-*/linux-*/user_headers/include/linux; do
	[ -d "$d" ] || continue
	for h in /usr/include/linux/atm*.h; do
		[ -f "$h" ] || continue
		cp -n "$h" "$d/$(basename "$h")"
	done
done
echo "ATM uapi headers copied"
