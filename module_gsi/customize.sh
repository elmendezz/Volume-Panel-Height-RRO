#!/sbin/sh
SKIPUNZIP=1
ui_print "- Instalando Volume-Panel-Width-RRO (v2.0.0)..."
unzip -o "$ZIPFILE" 'module.prop' 'service.sh' 'system/*' -d "$MODPATH" >&2
set_perm_recursive "$MODPATH" 0 0 0755 0644
chmod 0755 "$MODPATH/service.sh"
ui_print "- Listo. Reinicia el equipo para aplicar."
