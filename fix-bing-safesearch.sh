#!/bin/bash
# Force Bing into SafeSearch by pinning bing.com to strict.bing.com's addresses.
# Fixes the verified gap where CleanBrowsing does NOT enforce Bing SafeSearch.
# Covers every browser and app on this Mac, not just Chrome.
#
#   sudo ./fix-bing-safesearch.sh          apply
#   sudo ./fix-bing-safesearch.sh remove   undo
#
# ponytail: strict.bing.com IPs are pinned, not resolved at runtime. If Microsoft
# moves them Bing breaks visibly rather than silently going unfiltered, which is the
# correct failure direction here. Re-run with `remove` then re-apply to refresh.

set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }

MARK_A="# BEGIN family-safety bing safesearch"
MARK_B="# END family-safety bing safesearch"

# Always strip any previous block first, so this is idempotent.
/usr/bin/sed -i '' "/${MARK_A}/,/${MARK_B}/d" /etc/hosts

if [ "${1:-apply}" = "remove" ]; then
  echo "Removed. Bing is back to unfiltered."
else
  cat >> /etc/hosts <<EOF
${MARK_A}
150.171.27.16	bing.com
150.171.27.16	www.bing.com
150.171.28.16	cn.bing.com
${MARK_B}
EOF
  echo "Applied. bing.com and www.bing.com now pinned to strict.bing.com."
fi

/usr/bin/dscacheutil -flushcache
/usr/bin/killall -HUP mDNSResponder 2>/dev/null || true
echo "DNS cache flushed."
echo
echo "Verify:  dscacheutil -q host -a name www.bing.com"
echo "Expect:  150.171.27.16   (not 204.79.197.220)"
