/// Stub implementation of web utilities for non-web platforms.
///
/// On native platforms (iOS, Android, macOS, Windows, Linux),
/// web-specific functionality is not available.
library;

// ignore: depend_on_referenced_packages
import 'package:webview_flutter/webview_flutter.dart'
    show PlatformWebViewControllerCreationParams;

/// Default creation params on non-web platforms.
PlatformWebViewControllerCreationParams createWebViewCreationParams() =>
    const PlatformWebViewControllerCreationParams();

/// Extracts the underlying iframe reference from [params] (null on non-web).
Object? extractWebIframe(PlatformWebViewControllerCreationParams params) =>
    null;

/// Loads [html] into [iframe] via `srcdoc` with a restricted `sandbox`
/// (no-op on non-web platforms).
void loadHtmlInIframe(Object? iframe, String html) {}

/// Clears `srcdoc` and `sandbox` attributes before a direct URL load
/// (no-op on non-web platforms).
void prepareIframeForDirectLoad(Object? iframe) {}

/// Attaches a `load` event listener to [iframe] and returns a disposer
/// (no-op on non-web platforms).
void Function() attachIframeLoadListener(
  Object? iframe,
  void Function() onLoad,
) => () {};

/// Attaches a `window.message` listener filtered to [iframe]'s `contentWindow`
/// and returns a disposer (no-op on non-web platforms).
void Function() attachWindowMessageListener(
  Object? iframe,
  void Function(Map<String, dynamic> data) onMessage,
) => () {};

/// Returns `true` when the browser is cross-origin isolated but lacks
/// `credentialless` iframe support (always `false` on non-web platforms).
bool isCrossOriginIsolatedWithoutCredentialless() => false;

/// Opens a URL in a new browser tab (no-op on non-web platforms).
void openInNewTab(String url) {
  // No-op on native platforms
}

/// Applies a CSS filter to the iframe (no-op on non-web platforms).
void applyIframeFilter(String src, String filter, {Object? iframe}) {
  // No-op on native platforms
}
