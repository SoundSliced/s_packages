/// Web implementation of web utilities.
///
/// This file is only loaded on web platforms and provides
/// access to browser-specific functionality, through `package:web` so it
/// works with both dart2js and dart2wasm.
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;
// ignore: depend_on_referenced_packages
import 'package:webview_flutter/webview_flutter.dart'
    show PlatformWebViewControllerCreationParams;
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_web/webview_flutter_web.dart'
    show WebWebViewControllerCreationParams;

const String _srcdocSandboxFlags =
    'allow-scripts allow-forms allow-popups '
    'allow-popups-to-escape-sandbox allow-modals allow-downloads';

/// Creates the creation params for the web (iframe) WebView controller.
///
/// When the page is cross-origin isolated (COOP + COEP, which `flutter run
/// --wasm` and multi-threaded skwasm deployments use), the browser blocks
/// cross-origin iframes unless they opt in to COEP themselves. Marking the
/// iframe `credentialless` lets them load (Chromium-based browsers).
/// The attribute must be set before the first navigation.
PlatformWebViewControllerCreationParams createWebViewCreationParams() {
  final params = WebWebViewControllerCreationParams();
  if (web.window.crossOriginIsolated) {
    // ignore: invalid_use_of_visible_for_testing_member
    params.iFrame.setAttribute('credentialless', '');
  }
  return params;
}

/// Extracts the underlying `HTMLIFrameElement` from [params].
Object? extractWebIframe(PlatformWebViewControllerCreationParams params) {
  if (params is WebWebViewControllerCreationParams) {
    // ignore: invalid_use_of_visible_for_testing_member
    return params.iFrame;
  }
  return null;
}

web.HTMLIFrameElement? _asIframe(Object? value) {
  if (value == null) return null;
  final jsValue = value as JSAny;
  return jsValue.isA<web.HTMLIFrameElement>()
      ? jsValue as web.HTMLIFrameElement
      : null;
}

/// Loads [html] into [iframe] using `srcdoc` and a restricted `sandbox`
/// (explicitly omitting `allow-same-origin` so the document runs in an
/// opaque origin isolated from the host app).
void loadHtmlInIframe(Object? iframe, String html) {
  final el = _asIframe(iframe);
  if (el == null) return;
  el.setAttribute('sandbox', _srcdocSandboxFlags);
  el.srcdoc = html.toJS;
}

/// Removes `srcdoc` and `sandbox` attributes from [iframe] before a direct
/// URL load (`srcdoc` takes precedence over `src` in HTML).
void prepareIframeForDirectLoad(Object? iframe) {
  final el = _asIframe(iframe);
  if (el == null) return;
  el.removeAttribute('srcdoc');
  el.removeAttribute('sandbox');
}

/// Attaches a DOM `load` listener to [iframe] and returns a disposer callback.
void Function() attachIframeLoadListener(
  Object? iframe,
  void Function() onLoad,
) {
  final el = _asIframe(iframe);
  if (el == null) return () {};
  final listener = ((web.Event _) => onLoad()).toJS;
  el.addEventListener('load', listener);
  return () {
    el.removeEventListener('load', listener);
  };
}

/// Attaches a `window` `message` listener that accepts only messages whose
/// `event.source` matches [iframe]'s `contentWindow`.
void Function() attachWindowMessageListener(
  Object? iframe,
  void Function(Map<String, dynamic> data) onMessage,
) {
  final el = _asIframe(iframe);
  if (el == null) return () {};
  final listener = ((web.MessageEvent event) {
    final contentWindow = el.contentWindow;
    if (contentWindow == null || event.source != contentWindow) return;
    final raw = event.data.dartify();
    if (raw is Map) {
      onMessage(Map<String, dynamic>.from(raw));
    }
  }).toJS;
  web.window.addEventListener('message', listener);
  return () {
    web.window.removeEventListener('message', listener);
  };
}

/// Returns `true` when the page is cross-origin isolated (`COOP` + `COEP`)
/// and the browser does not support `HTMLIFrameElement.prototype.credentialless`
/// (e.g. Firefox / Safari).
bool isCrossOriginIsolatedWithoutCredentialless() {
  if (!web.window.crossOriginIsolated) return false;
  final proto =
      (globalContext['HTMLIFrameElement'] as JSObject?)?['prototype']
          as JSObject?;
  if (proto == null) return true;
  return !proto.has('credentialless');
}

/// Opens a URL in a new browser tab (web platform only).
void openInNewTab(String url) {
  web.window.open(url, '_blank');
}

/// Applies a CSS filter to [iframe] (or falls back to searching by [src]).
void applyIframeFilter(String src, String filter, {Object? iframe}) {
  final el = _asIframe(iframe);
  if (el != null) {
    el.style.filter = filter;
    return;
  }
  final body = web.document.body;
  if (body == null) return;
  final found = _findIframeBySrc(body, src);
  if (found != null) {
    found.style.filter = filter;
  }
}

web.HTMLIFrameElement? _findIframeBySrc(web.Node parent, String src) {
  if (parent.isA<web.HTMLIFrameElement>()) {
    final frame = parent as web.HTMLIFrameElement;
    final frameSrc = frame.src;
    if (frameSrc == src || frameSrc.startsWith(src)) return frame;
  }
  final children = parent.childNodes;
  for (var i = 0; i < children.length; i++) {
    final child = children.item(i);
    if (child == null) continue;
    final found = _findIframeBySrc(child, src);
    if (found != null) return found;
  }
  if (parent.isA<web.Element>()) {
    final shadowRoot = (parent as web.Element).shadowRoot;
    if (shadowRoot != null) {
      final found = _findIframeBySrc(shadowRoot, src);
      if (found != null) return found;
    }
  }
  return null;
}
