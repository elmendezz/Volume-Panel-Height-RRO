#!/system/bin/sh
PKG="com.elmendezz.overlay.volumeheight"
OLD_PKG="com.elmendezz.overlay.volumepanel"

cmd overlay disable "$OLD_PKG" 2>/dev/null || true

for _ in $(seq 1 30); do
  if cmd overlay list 2>/dev/null | grep -q "$PKG"; then
    cmd overlay disable "$PKG" 2>/dev/null || true
    cmd overlay enable "$PKG" 2>/dev/null || true
    cmd overlay set-priority "$PKG" highest 2>/dev/null || true
    break
  fi
  sleep 2
done
