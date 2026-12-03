{{flutter_js}}
{{flutter_build_config}}

// Prefer the skwasm renderer (WebAssembly) over CanvasKit.
// skwasm is only available when the app is built with `--wasm`
// (e.g. `flutter run -d chrome --wasm`). Without a Wasm build we fall back
// to the loader's default so the app still starts.
const hasWasmBuild = (_flutter.buildConfig?.builds ?? []).some(
  (build) => build.compileTarget === "dart2wasm",
);

_flutter.loader.load({
  config: hasWasmBuild ? { renderer: "skwasm" } : {},
});
