#!/system/bin/sh
# Espera a que arranque SystemUI y activa el overlay si existe
PKG="com.elmendezz.overlay.volumepanel"
for _ in $(seq 1 30); do
  if cmd overlay list 2>/dev/null | grep -q "$PKG"; then
    cmd overlay enable "$PKG" 2>/dev/null || true
    cmd overlay set-priority "$PKG" highest 2>/dev/null || true
    break
  fi
  sleep 2
done
