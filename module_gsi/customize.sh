#!/system/bin/sh
SKIPUNZIP=1

ui_print "- Extrayendo Volume Panel Height RRO..."
unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >&2

# Limpia restos de overlays anteriores que forzaban ancho reducido
rm -rf /data/adb/modules/volume-panel-width-rro 2>/dev/null || true
cmd overlay disable com.elmendezz.overlay.volumepanel 2>/dev/null || true

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
