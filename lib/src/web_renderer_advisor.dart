import 'package:flutter/foundation.dart';

/// Debug-time advisor that encourages using the **skwasm** (WebAssembly)
/// web renderer instead of CanvasKit when running `s_packages` on the web.
///
/// Heavy widgets such as `SSpreadsheet`, `SGlow` and the interleaved overlay
/// stack render noticeably smoother under skwasm.
///
/// The check only fires when **all** of the following are true:
/// - the app runs in debug mode ([kDebugMode]),
/// - on the web ([kIsWeb]),
/// - and was **not** compiled to WebAssembly ([kIsWasm] is false), which means
///   the CanvasKit renderer is in use.
///
/// It prints a single console warning per session, so it is free in release,
/// on mobile/desktop, and under skwasm.
///
/// To use skwasm, build or run with the `--wasm` flag:
/// ```sh
/// flutter run -d chrome --wasm
/// flutter build web --wasm
/// ```
///
/// To silence the advisor (for example if you deliberately target browsers
/// without WasmGC support), set this early in `main()`:
/// ```dart
/// SPackagesWebRenderer.adviseSkwasm = false;
/// ```
class SPackagesWebRenderer {
  const SPackagesWebRenderer._();

  /// Whether `s_packages` should print the skwasm recommendation in debug web
  /// builds that use CanvasKit. Defaults to `true`.
  static bool adviseSkwasm = true;

  static bool _hasAdvised = false;

  /// `true` when the current build uses the skwasm (WebAssembly) renderer.
  static bool get isSkwasm => kIsWeb && kIsWasm;

  /// `true` when the current build is a web build using CanvasKit.
  static bool get isCanvasKit => kIsWeb && !kIsWasm;

  /// Prints the skwasm recommendation once, if applicable.
  ///
  /// Called automatically by core `s_packages` entry points (such as
  /// `Modal.appBuilder`, `OverlayInterleaveManager` and `SSpreadsheet`); you
  /// normally don't need to call it yourself.
  static void debugAdviseSkwasm() {
    if (!kDebugMode || !adviseSkwasm || _hasAdvised || !isCanvasKit) return;
    _hasAdvised = true;
    debugPrint(
      '\n'
      '┌─ s_packages ─────────────────────────────────────────────────────\n'
      '│ This web build uses the CanvasKit renderer.\n'
      '│ For smoother performance (SSpreadsheet, SGlow, overlays), use the\n'
      '│ skwasm (WebAssembly) renderer instead:\n'
      '│     flutter run -d chrome --wasm\n'
      '│     flutter build web --wasm\n'
      '│ Silence this tip with: SPackagesWebRenderer.adviseSkwasm = false;\n'
      '└──────────────────────────────────────────────────────────────────\n',
    );
  }

  /// Resets the one-time guard. Intended for tests only.
  @visibleForTesting
  static void debugResetAdvice() => _hasAdvised = false;
}
