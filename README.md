# Volume-Panel-Width-RRO

Overlay RRO universal (Android 12+ / SDK 31–35, AOSP, LineageOS, crDroid) calibrado con los `dimens` reales de `SystemUI.apk` (`borag`, 720x1600 @ 280dpi).

## Estructura
- `overlay_src/`: `AndroidManifest.xml` y `res/values/dimens.xml`.
- `module_gsi/`: módulo base para Magisk / KernelSU (`customize.sh`, `service.sh`, `system/product/overlay/`).
- `.github/workflows/build-overlay.yml`: compila, alinea y firma `VolumePanelWidthRRO.apk` con `aapt2` + `apksigner`.
- `dist/`: paquete ZIP base del módulo.
