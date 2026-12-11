#!/bin/sh
# Drop the Clash external_ui hook so honk never fetches the zashboard bundle;
# the doona UI on 9527 is unaffected.
root="$1"
c="$root/usr/share/honk/control.sh"
m="$root/usr/share/honk/maintenance.sh"
[ -f "$c" ] || exit 0
# the rendered system.dae format string
sed -i "s|\\\\n        external_ui: '/usr/share/honk/zashboard'||g" "$c"
# the check that requires that line to exist
sed -i "/external_ui: '\\/usr\\/share\\/honk\\/zashboard'/d" "$c"
[ -f "$m" ] && sed -i "/external_ui: '\\/usr\\/share\\/honk\\/zashboard'/d" "$m"
