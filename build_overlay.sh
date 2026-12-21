#!/data/data/com.termux/files/usr/bin/bash
# Version: 2.0.0
# Changelog:
# - Version 1.0.0: Estructura base RRO para SystemUI y módulo GSI.
# - Version 1.0.3: Reconstrucción limpia desde cero en bash.
# - Version 2.0.0: Dimens verificados desde SystemUI.apk (borag, SDK 33),
#   soporte universal Android 12+ (minSdk 31), workflow GitHub Actions para
#   compilar/firmar el APK RRO y script service.sh para activar overlay.

set -euo pipefail

ROOT_DIR="$(pwd)"
SRC_DIR="$ROOT_DIR/overlay_src"
MOD_DIR="$ROOT_DIR/module_gsi"
DIST_DIR="$ROOT_DIR/dist"
WF_DIR="$ROOT_DIR/.github/workflows"

mkdir -p "$SRC_DIR/res/values" "$MOD_DIR/system/product/overlay" "$DIST_DIR" "$WF_DIR"

cat <<'XML' > "$SRC_DIR/AndroidManifest.xml"
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.elmendezz.overlay.volumepanel">

    <uses-sdk android:minSdkVersion="31" android:targetSdkVersion="35" />

    <overlay
        android:targetPackage="com.android.systemui"
        android:targetName="VolumePanelOverlay"
        android:priority="999"
        android:isStatic="false" />
</manifest>
XML

cat <<'XML' > "$SRC_DIR/res/values/dimens.xml"
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Calibrado para 720x1600 @ 280dpi (Android 12+ AOSP / LineageOS / crDroid) -->
    <dimen name="volume_dialog_panel_width">210dp</dimen>
    <dimen name="volume_dialog_panel_width_half">105dp</dimen>
    <dimen name="volume_dialog_panel_height">360dp</dimen>
    <dimen name="volume_dialog_slider_width">56dp</dimen>
    <dimen name="volume_dialog_track_width">48dp</dimen>
    <dimen name="volume_dialog_elevation">6dp</dimen>
    <dimen name="volume_dialog_row_margin_bottom">8dp</dimen>
    <dimen name="volume_dialog_stream_padding">12dp</dimen>
    <dimen name="volume_dialog_tap_target_size">44dp</dimen>
    <dimen name="volume_row_slider_height">160dp</dimen>
</resources>
XML

cat <<'PROP' > "$MOD_DIR/module.prop"
id=volume-panel-width-rro
name=Volume Panel Width RRO (Universal Android 12+)
version=v2.0.0
versionCode=200
author=elmendezz
description=Overlay RRO universal (SDK 31+) para corregir el ancho y escalado del panel de volumen en AOSP/LineageOS/crDroid.
PROP

cat <<'SH' > "$MOD_DIR/customize.sh"
#!/sbin/sh
SKIPUNZIP=1
ui_print "- Instalando Volume-Panel-Width-RRO (v2.0.0)..."
unzip -o "$ZIPFILE" 'module.prop' 'service.sh' 'system/*' -d "$MODPATH" >&2
set_perm_recursive "$MODPATH" 0 0 0755 0644
chmod 0755 "$MODPATH/service.sh"
ui_print "- Listo. Reinicia el equipo para aplicar."
SH

cat <<'SH' > "$MOD_DIR/service.sh"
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
SH

cat <<'YML' > "$WF_DIR/build-overlay.yml"
name: Build Signed RRO Overlay

on:
  workflow_dispatch:
  push:
    branches: [ "main" ]
    paths:
      - "overlay_src/**"
      - ".github/workflows/build-overlay.yml"

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "17"
      - uses: android-actions/setup-android@v3
      - name: Compile and sign RRO APK
        run: |
          SDK_ROOT="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
          BUILD_TOOLS=$(ls -d "$SDK_ROOT/build-tools/"* | sort -V | tail -n 1)
          PLATFORM_JAR=$(ls "$SDK_ROOT/platforms/android-"*/android.jar | sort -V | tail -n 1)
          mkdir -p build/compiled build/out
          "$BUILD_TOOLS/aapt2" compile --dir overlay_src/res -o build/compiled/
          "$BUILD_TOOLS/aapt2" link \
            --proto-format \
            -o build/out/unsigned.apk \
            -I "$PLATFORM_JAR" \
            --manifest overlay_src/AndroidManifest.xml \
            build/compiled/*.flat
          if [ ! -f debug.keystore ]; then
            keytool -genkeypair -v -keystore debug.keystore \
              -storepass android -alias androiddebugkey -keypass android \
              -keyalg RSA -keysize 2048 -validity 10000 \
              -dname "CN=Android Debug,O=Android,C=US"
          fi
          "$BUILD_TOOLS/zipalign" -p -f 4 build/out/unsigned.apk build/out/aligned.apk
          "$BUILD_TOOLS/apksigner" sign \
            --ks debug.keystore --ks-key-alias androiddebugkey \
            --ks-pass pass:android --key-pass pass:android \
            --out build/out/VolumePanelWidthRRO.apk \
            build/out/aligned.apk
      - uses: actions/upload-artifact@v4
        with:
          name: VolumePanelWidthRRO-apk
          path: build/out/VolumePanelWidthRRO.apk
YML

cat <<'MD' > "$ROOT_DIR/README.md"
# Volume-Panel-Width-RRO

Overlay RRO universal (Android 12+ / SDK 31–35, AOSP, LineageOS, crDroid) calibrado con los `dimens` reales de `SystemUI.apk` (`borag`, 720x1600 @ 280dpi).

## Estructura
- `overlay_src/`: `AndroidManifest.xml` y `res/values/dimens.xml`.
- `module_gsi/`: módulo base para Magisk / KernelSU (`customize.sh`, `service.sh`, `system/product/overlay/`).
- `.github/workflows/build-overlay.yml`: compila, alinea y firma `VolumePanelWidthRRO.apk` con `aapt2` + `apksigner`.
- `dist/`: paquete ZIP base del módulo.
MD

cat <<'IGN' > "$ROOT_DIR/.gitignore"
dist/*.apk
build/
*.keystore
*.idsig
IGN

chmod +x "$MOD_DIR/customize.sh" "$MOD_DIR/service.sh"
(cd "$MOD_DIR" && zip -qr "$DIST_DIR/Volume-Panel-Width-RRO-module.zip" .)
echo "Generado: $DIST_DIR/Volume-Panel-Width-RRO-module.zip"
