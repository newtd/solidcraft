# SolidCraft for HarmonyOS

HarmonyOS shell app that runs [SolidCraft](https://github.com/tangency-labs/solidcraft) —
the open-source parametric 3D CAD built in Rust — on a HarmonyOS PC.

SolidCraft ships an official WebAssembly web build in every GitHub Release
(`solidcraft-web-<version>.zip`). This project wraps that build into a HarmonyOS HAP
using the ArkWeb `Web` component, and runs it **fully offline**.

## How it works

- `entry/src/main/ets/pages/Index.ets`
  - Loads `https://solidcraft.local/index.html` in a `Web` component.
  - `onInterceptRequest` serves every request from the app's `rawfile/web/` directory via
    `resourceManager.getRawFileContentSync()` → `WebResourceResponse`, with proper MIME
    types (`application/wasm`, `text/javascript`, fonts, ...).
  - A plain `resource://rawfile/...` URL (`$rawfile('index.html')`) does **not** work here:
    `fetch()`, ES modules and `WebAssembly.instantiateStreaming` fail under it. The virtual
    https origin keeps the normal web loading path (module scripts, streaming wasm, workers).
- `entry/src/main/resources/rawfile/web/` — the official web build, fetched by the script
  below (not committed; ~300 MB unpacked, the wasm alone is 277 MB).
- `entry/src/main/module.json5` — `deviceTypes: ["2in1"]`, `ohos.permission.INTERNET`.

## Requirements

- DevEco Studio for HarmonyOS PC (HarmonyOS 7.0+, API 26) or the DevEco command line tools
  (`devecocli`, hvigor 7.x).
- A HarmonyOS device of type `2in1` (tested on a HarmonyOS PC, HarmonyOS 7.0.0.136).

## Build

1. Fetch the web build from the upstream GitHub Release:

   ```sh
   sh scripts/fetch-web-assets.sh 0.79.0
   ```

2. Open this `harmonyos/` folder in DevEco Studio → Sync.
3. Signing: **File → Project Structure → Project → Signing Configs → Automatically
   generate signature** (sign in with a Huawei account). The default `bundleName` is
   `com.example.solidcraft`; change it in `AppScope/app.json5` to your own.
4. Pick the device and press **Run**.

CLI equivalent (optional):

```sh
devecocli build --product default
devecocli run --product default
```

## Notes

- This is a shell: SolidCraft's core is Rust/egui and has no native HarmonyOS backend, so
  the official WASM web build is used unchanged.
- The build output is large (~305 MB HAP) because the wasm + fonts are bundled.
- Licences: MIT OR Apache-2.0, same as upstream. The web build contains third-party
  notices and fonts — see `rawfile/web/THIRD-PARTY-LICENSES.txt` and `rawfile/web/fonts/*/OFL.txt`.
- Tested with SolidCraft 0.79.0.
