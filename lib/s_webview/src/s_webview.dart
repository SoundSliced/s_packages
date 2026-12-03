// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';
import 'package:s_packages/s_packages_extra1.dart';

import '_proxy_html_utils.dart';
import '_debug_log.dart';
import '_s_webview/webview_controller/webview_controller.dart';
import '_s_webview/widget/widget.dart';
import '_s_webview/web_utils/web_utils.dart' as web_utils;

// Internal _s_webview implementation provides optimal performance
// across all platforms (iOS, Android, Web, Windows, macOS, Linux)
// TOOLBAR FIXED: showToolbar parameter now correctly controls toolbar visibility
// When showToolbar=false, the toolbar is never shown (even if page fails to load)
// When showToolbar=true, the toolbar with retry and open-in-new-tab buttons is displayed

class SWebViewConfig {
  /// Automatically detect frame restrictions and apply proxy only when needed.
  final bool autoDetectFrameRestrictions;

  /// List of CORS proxies used on the web platform when a site forbids
  /// iframe embedding.
  ///
  /// There is no built-in default proxy (`const []`). Deploy or run the
  /// self-hosted Cloudflare Worker in `lib/s_webview/proxy_worker/` and pass
  /// its URL (e.g. `https://<your-worker>.workers.dev/?url=`) here.
  final List<String> corsProxyUrls;

  /// Domains known to block iframe embedding.
  final Set<String> knownRestrictedDomains;

  /// Restriction cache entry TTL.
  final Duration proxyCacheTtl;

  /// When true, cache proxy decisions by host instead of full URL.
  final bool cacheProxyByHost;

  /// Optional custom HTTP headers to be sent with requests routed through a CORS proxy.
  final Map<String, String>? proxyHeaders;

  /// Timeout for each CORS proxy fetch attempt (default 8 seconds).
  final Duration proxyTimeout;

  /// When true, loads proxied pages by pointing the iframe `src` directly at
  /// the worker with `render=html` (using Cloudflare `HTMLRewriter`) instead of
  /// fetching the HTML in Dart and loading via `srcdoc`.
  final bool useWorkerRenderedMode;

  const SWebViewConfig({
    this.autoDetectFrameRestrictions = true,
    this.corsProxyUrls = const [],
    this.knownRestrictedDomains = const {
      'google.com',
      'github.com',
      'windy.com',
      'facebook.com',
      'twitter.com',
      'instagram.com',
      'linkedin.com',
      'pinterest.com',
      'reddit.com',
      'amazon.com',
      'ebay.com',
      'youtube.com',
      'stackoverflow.com',
      'nytimes.com',
      'ycombinator.com',
      'pub.dev',
      'flutter.dev',
      'dart.dev',
    },
    this.proxyCacheTtl = const Duration(days: 7),
    this.cacheProxyByHost = true,
    this.proxyHeaders,
    this.proxyTimeout = const Duration(seconds: 8),
    this.useWorkerRenderedMode = false,
  });
}

class _RestrictionCacheEntry {
  final bool needsProxy;
  final int updatedAtMillis;

  const _RestrictionCacheEntry({
    required this.needsProxy,
    required this.updatedAtMillis,
  });

  Map<String, dynamic> toJson() => {
    'needsProxy': needsProxy,
    'updatedAtMillis': updatedAtMillis,
  };

  factory _RestrictionCacheEntry.fromJson(Map<String, dynamic> json) {
    return _RestrictionCacheEntry(
      needsProxy: json['needsProxy'] == true,
      updatedAtMillis: (json['updatedAtMillis'] as num?)?.toInt() ?? 0,
    );
  }
}

class _ProxyFetchResult {
  final String html;
  final String proxyBase;
  final String finalUrl;

  const _ProxyFetchResult({
    required this.html,
    required this.proxyBase,
    required this.finalUrl,
  });
}

class _RestrictionPlan {
  final bool needsProxy;
  final _ProxyFetchResult? prefetched;

  const _RestrictionPlan({required this.needsProxy, this.prefetched});
}

class SWebView extends StatefulWidget {
  /// The URL to load in the WebView
  final String url;

  /// Optional externally managed controller.
  ///
  /// When provided, [SWebView] will not dispose it.
  final WebViewController? controller;

  /// Optional advanced typed config.
  final SWebViewConfig config;

  /// Callback for load errors.
  ///
  /// Called only when a load fails.
  final Function(String? error)? onError;

  /// Callback when page load succeeds.
  final VoidCallback? onLoaded;

  /// Callback when iframe is blocked (web platform only)
  final VoidCallback? onIframeBlocked;

  /// Callback fired when a proxy-fetched page is detected as incompatible
  /// with `data:` URL origin (e.g. Cloudflare anti-bot challenge pages).
  ///
  /// Use this to trigger a fallback action such as opening the URL in a
  /// new browser tab. When this callback is provided it is called instead
  /// of [onIframeBlocked] for this specific case.
  ///
  /// Example:
  /// ```dart
  /// SWebView(
  ///   url: 'https://flightradar24.com',
  ///   onProxyIncompatibleDocument: () {
  ///     SWebView.openInNewTab('https://flightradar24.com',
  ///         addToProxyCacheForNextTime: false);
  ///   },
  /// )
  /// ```
  final VoidCallback? onProxyIncompatibleDocument;

  /// Show the toolbar with retry with proxy and open-in-new-tab buttons
  /// Default: true when on Web platform
  final bool showToolbar;

  /// Automatically detect X-Frame-Options and CSP restrictions (default: true on web)
  /// When true, SWebView will check headers and apply CORS proxy only if needed
  /// This eliminates the need to manually pass useCorsProxy parameter
  final bool autoDetectFrameRestrictions;

  /// List of CORS proxies to try in order (with fallback)
  /// Default is empty: falls back to [config.corsProxyUrls].
  final List<String> corsProxyUrls;

  /// When true, SWebView debug logs are shown in debug mode.
  /// Default: false
  final bool showDebugLogs;

  /// When true, the embedded WebView ignores all pointer events.
  /// Default: false
  final bool ignorePointerEvents;

  /// When true, renders the WebView in dark mode.
  /// On Web, this applies a CSS invert/hue-rotate filter to the iframe container.
  /// On Desktop platforms, this sets native webview brightness to dark.
  final bool darkMode;

  /// Optional custom builder for displaying a fallback UI when page loading fails
  /// (e.g. because of iframe embed restriction or proxy incompatibility).
  final Widget Function(
    BuildContext context,
    VoidCallback onRetryWithProxy,
    VoidCallback onOpenInNewTab,
  )?
  fallbackBuilder;

  /// Callback with page loading progress (0..100).
  final ValueChanged<int>? onProgress;

  /// Callback when a page starts loading.
  final ValueChanged<Uri>? onPageStarted;

  /// Callback when URL changes.
  final ValueChanged<Uri>? onUrlChanged;

  /// Callback when a page finishes loading.
  final ValueChanged<Uri>? onPageFinished;

  /// Callback to decide whether navigation is allowed.
  final SWebViewNavigationRequestCallback? onNavigationRequest;

  /// Callback for JavaScript channel messages.
  final ValueChanged<String>? onJavaScriptMessage;

  const SWebView({
    super.key,
    this.url = "https://flutter.dev",
    this.controller,
    this.config = const SWebViewConfig(),
    this.onError,
    this.onLoaded,
    this.onIframeBlocked,
    this.onProxyIncompatibleDocument,
    this.autoDetectFrameRestrictions = /* kIsWeb ? true : false */ true,
    this.corsProxyUrls = const [],
    this.showToolbar = kIsWeb,
    this.showDebugLogs = false,
    this.ignorePointerEvents = false,
    this.darkMode = false,
    this.fallbackBuilder,
    this.onProgress,
    this.onPageStarted,
    this.onUrlChanged,
    this.onPageFinished,
    this.onNavigationRequest,
    this.onJavaScriptMessage,
  });

  @override
  State<SWebView> createState() => _SWebViewState();

  /// A convenience widget that wraps any child with PointerInterceptor
  ///
  /// Use this to wrap buttons or other interactive widgets that are stacked
  /// on top of SWebView in a Stack. This ensures they receive pointer events
  /// on Flutter Web where WebView iframes capture all events.
  ///
  /// **Example:**
  /// ```dart
  /// Stack(
  ///   children: [
  ///     SWebView(url: 'https://flutter.dev'),
  ///     Positioned(
  ///       top: 100,
  ///       right: 100,
  ///       child: SWebView.tapTarget(
  ///         child: ElevatedButton(
  ///           onPressed: () => print('Tapped!'),
  ///           child: Text('Tap me'),
  ///         ),
  ///       ),
  ///     ),
  ///   ],
  /// )
  /// ```
  static Widget tapTarget({required Widget child, Key? key}) {
    if (kIsWeb) {
      return PointerInterceptor(key: key, child: child);
    }
    return child;
  }

  /// Static method to load a URL via CORS proxy
  /// Can be called from custom buttons stacked over the widget
  /// This will mark the URL for proxy usage and trigger a reload
  ///
  /// **Example usage:**
  /// ```dart
  /// Stack(children: [
  ///   SWebView(url: 'https://example.com'),
  ///   Positioned(
  ///     top: 10,
  ///     right: 10,
  ///     child: PointerInterceptor(
  ///       child: ElevatedButton(
  ///         onPressed: () => SWebView.retryWithProxy('https://example.com'),
  ///         child: Text('Retry with Proxy'),
  ///       ),
  ///     ),
  ///   ),
  /// ])
  /// ```
  static Future<void> retryWithProxy(
    String url, {
    bool showDebugLogs = false,
  }) async {
    final key = _SWebViewState.cacheKeyFromUrl(url, cacheByHost: true);
    _SWebViewState._restrictionCache[key] = _RestrictionCacheEntry(
      needsProxy: true,
      updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
    await _SWebViewState._saveCache(showDebugLogs: showDebugLogs);
  }

  /// Static method to open a URL in a new browser tab
  /// Can be called from custom buttons stacked over the widget
  /// Web platform only - no-op on native platforms
  ///
  /// **Parameters:**
  /// - `url`: The URL to open in a new tab
  /// - `addToProxyCacheForNextTime`: If true, the URL will be marked as requiring
  ///   a proxy for future loads. Default is true (maintains existing behavior).
  ///
  /// **Example usage:**
  /// ```dart
  /// Stack(children: [
  ///   SWebView(url: 'https://example.com'),
  ///   Positioned(
  ///     top: 10,
  ///     right: 10,
  ///     child: PointerInterceptor(
  ///       child: ElevatedButton(
  ///         // With proxy cache update (default)
  ///         onPressed: () => SWebView.openInNewTab('https://example.com'),
  ///         child: Text('Open in New Tab'),
  ///       ),
  ///     ),
  ///   ),
  /// ])
  /// ```
  ///
  /// **Example without proxy caching:**
  /// ```dart
  /// ElevatedButton(
  ///   onPressed: () => SWebView.openInNewTab(
  ///     'https://example.com',
  ///     addToProxyCacheForNextTime: false,
  ///   ),
  ///   child: Text('Open'),
  /// )
  /// ```
  static Future<void> openInNewTab(
    String url, {
    bool addToProxyCacheForNextTime = true,
    bool showDebugLogs = false,
  }) async {
    // Mark URL as needing proxy for future loads (default behavior)
    if (addToProxyCacheForNextTime) {
      final key = _SWebViewState.cacheKeyFromUrl(url, cacheByHost: true);
      _SWebViewState._restrictionCache[key] = _RestrictionCacheEntry(
        needsProxy: true,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
      );
    }
    await _SWebViewState._saveCache(showDebugLogs: showDebugLogs);

    // Open in new tab (web platform)
    if (kIsWeb) {
      web_utils.openInNewTab(url);
    }
  }

  /// Static method to remove a URL from the proxy cache
  /// Use this to remove a URL that was previously marked as requiring a proxy
  /// The next load attempt will try a direct connection without the proxy
  ///
  /// **Example usage:**
  /// ```dart
  /// Stack(children: [
  ///   SWebView(url: 'https://example.com'),
  ///   Positioned(
  ///     top: 10,
  ///     right: 10,
  ///     child: PointerInterceptor(
  ///       child: ElevatedButton(
  ///         onPressed: () => SWebView.removeFromCache('https://example.com'),
  ///         child: Text('Clear Proxy Cache'),
  ///       ),
  ///     ),
  ///   ),
  /// ])
  /// ```
  static Future<void> removeFromCache(
    String url, {
    bool showDebugLogs = false,
  }) async {
    final key = _SWebViewState.cacheKeyFromUrl(url, cacheByHost: true);
    _SWebViewState._restrictionCache.remove(key);
    await _SWebViewState._saveCache(showDebugLogs: showDebugLogs);
  }

  /// Get a read-only copy of the current proxy cache
  /// Returns a map of URLs to whether they require a proxy
  /// Key: URL string, Value: bool (true = needs proxy)
  static Map<String, bool> getProxyCache() {
    return _SWebViewState._restrictionCache.map(
      (key, value) => MapEntry(key, value.needsProxy),
    );
  }

  /// Check if a specific URL is in the proxy cache and requires a proxy
  /// Returns true if the URL is cached and requires a proxy, false otherwise
  static bool isUrlInProxyCache(String url) {
    final key = _SWebViewState.cacheKeyFromUrl(url, cacheByHost: true);
    return _SWebViewState._restrictionCache[key]?.needsProxy ?? false;
  }
}

class _SWebViewState extends State<SWebView> {
  WebViewController? webViewController;
  bool _ownsController = false;
  bool? isLoaded;
  bool _isUsingProxy = false;
  int _loadToken = 0;

  void _log(String message) {
    SWebViewDebug.log(message);
  }

  @override
  void initState() {
    super.initState();
    SWebViewDebug.enabled = widget.showDebugLogs;
    _initializeWithCache();
  }

  /// Initialize with cached data loaded
  Future<void> _initializeWithCache() async {
    // Skip cache loading in test mode to avoid SharedPreferences dependency
    if (!WebViewController.isTestMode) {
      await _ensureCacheLoaded(showDebugLogs: widget.showDebugLogs);
    }
    if (!mounted) return;
    await _load(widget.url, forceInit: true);
  }

  /// Cache for frame restriction detection
  /// Maps URL/host keys to whether they require a proxy.
  static final Map<String, _RestrictionCacheEntry> _restrictionCache = {};

  /// Whether the restriction probe failed in this session; not persisted.
  static bool _sessionProxyDown = false;
  static Future<void>? _cacheLoadFuture;
  static const String _cacheKey = 'swebview_restriction_cache';

  static String cacheKeyFromUrl(String rawUrl, {required bool cacheByHost}) {
    if (!cacheByHost) {
      return rawUrl;
    }
    final uri = Uri.tryParse(rawUrl);
    final host = uri?.host.trim().toLowerCase();
    if (host == null || host.isEmpty) {
      return rawUrl;
    }
    return host;
  }

  bool get _autoDetectFrameRestrictions =>
      widget.config.autoDetectFrameRestrictions &&
      widget.autoDetectFrameRestrictions;

  List<String> get _corsProxyUrls => widget.corsProxyUrls.isNotEmpty
      ? widget.corsProxyUrls
      : widget.config.corsProxyUrls;

  bool get _cacheByHost => widget.config.cacheProxyByHost;

  Duration get _proxyCacheTtl => widget.config.proxyCacheTtl;

  Set<String> get _knownRestrictedDomains =>
      widget.config.knownRestrictedDomains;

  String _cacheKeyFor(String url) =>
      cacheKeyFromUrl(url, cacheByHost: _cacheByHost);

  bool _isKnownRestrictedHost(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    return SWebViewProxyHtmlUtils.isKnownRestrictedDomain(
      host,
      _knownRestrictedDomains,
    );
  }

  _RestrictionCacheEntry? _lookupCachedEntry(String url) {
    final primaryKey = _cacheKeyFor(url);
    final primary = _restrictionCache[primaryKey];
    if (primary != null) return primary;
    if (!_cacheByHost) {
      final hostKey = cacheKeyFromUrl(url, cacheByHost: true);
      return _restrictionCache[hostKey];
    }
    return null;
  }

  bool _isEntryFresh(_RestrictionCacheEntry entry) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final age = now - entry.updatedAtMillis;
    return age <= _proxyCacheTtl.inMilliseconds;
  }

  Future<void> _cacheRestriction(String key, bool needsProxy) async {
    _restrictionCache[key] = _RestrictionCacheEntry(
      needsProxy: needsProxy,
      updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCache(showDebugLogs: widget.showDebugLogs);
  }

  /// Load restriction cache from persistent storage once per app run.
  static Future<void> _ensureCacheLoaded({bool showDebugLogs = false}) {
    return _cacheLoadFuture ??= _loadCache(showDebugLogs: showDebugLogs);
  }

  /// Load restriction cache from persistent storage
  static Future<void> _loadCache({bool showDebugLogs = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheJson = prefs.getString(_cacheKey);

      if (cacheJson != null) {
        final Map<String, dynamic> decoded = json.decode(cacheJson);
        decoded.forEach((key, value) {
          if (_restrictionCache.containsKey(key)) return;
          if (value is bool) {
            _restrictionCache[key] = _RestrictionCacheEntry(
              needsProxy: value,
              updatedAtMillis: 0,
            );
          } else if (value is Map<String, dynamic>) {
            _restrictionCache[key] = _RestrictionCacheEntry.fromJson(value);
          } else if (value is Map) {
            _restrictionCache[key] = _RestrictionCacheEntry.fromJson(
              Map<String, dynamic>.from(value),
            );
          }
        });
      }
    } catch (e) {
      // no-op
    }
  }

  /// Save restriction cache to persistent storage
  static Future<void> _saveCache({bool showDebugLogs = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheJson = json.encode(
        _restrictionCache.map((key, value) => MapEntry(key, value.toJson())),
      );
      await prefs.setString(_cacheKey, cacheJson);
    } catch (e) {
      // no-op
    }
  }

  /// Detects frame restrictions using known domains, cache, or a single
  /// probe through the first configured CORS proxy. When the probe confirms
  /// a restriction and returns an HTML body, [prefetched] carries it so the
  /// caller does not have to fetch the page a second time.
  Future<_RestrictionPlan> _resolveLoadPlan(String url) async {
    if (!kIsWeb) return const _RestrictionPlan(needsProxy: false);

    if (web_utils.isCrossOriginIsolatedWithoutCredentialless()) {
      _log('Cross-origin isolated without credentialless support -> proxy');
      return const _RestrictionPlan(needsProxy: true);
    }

    final cacheKey = _cacheKeyFor(url);

    // Known restricted domains are never persisted to SharedPreferences so
    // "Clear URL from Proxy" isn't a no-op.
    if (_isKnownRestrictedHost(url)) {
      _log('Known restricted domain for $url -> proxy');
      return const _RestrictionPlan(needsProxy: true);
    }

    // Check cache first (supports both host-keyed and full-URL-keyed entries).
    final cachedEntry = _lookupCachedEntry(url);
    if (cachedEntry != null && _isEntryFresh(cachedEntry)) {
      return _RestrictionPlan(needsProxy: cachedEntry.needsProxy);
    }
    if (cachedEntry != null && !_isEntryFresh(cachedEntry)) {
      _restrictionCache.remove(cacheKey);
    }

    final probeProxy = _corsProxyUrls.firstOrNull;
    if (probeProxy == null || _sessionProxyDown) {
      return const _RestrictionPlan(needsProxy: false);
    }

    try {
      final proxyUrl = SWebViewProxyHtmlUtils.buildProxiedUrl(probeProxy, url);
      final response = await http
          .get(Uri.parse(proxyUrl), headers: widget.config.proxyHeaders)
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final xFrameOptions =
            response.headers['x-frame-options']?.toLowerCase() ?? '';
        final csp = response.headers['content-security-policy'] ?? '';

        final hasRestrictedXFrame =
            xFrameOptions.contains('deny') ||
            xFrameOptions.contains('sameorigin');
        final hasRestrictedCsp =
            SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(csp);

        final shouldUseProxy = hasRestrictedXFrame || hasRestrictedCsp;
        await _cacheRestriction(cacheKey, shouldUseProxy);

        if (shouldUseProxy) {
          final decodedBody = SWebViewProxyHtmlUtils.decodeResponseBody(
            response.bodyBytes,
            response.headers,
          );
          final normalized = SWebViewProxyHtmlUtils.normalizeProxyHtml(
            decodedBody,
            headers: response.headers,
          );
          if (SWebViewProxyHtmlUtils.looksLikeHtml(normalized)) {
            final finalUrlHeader = response.headers['x-final-url']?.trim();
            final effectiveUrl =
                (finalUrlHeader != null && finalUrlHeader.isNotEmpty)
                ? finalUrlHeader
                : url;
            return _RestrictionPlan(
              needsProxy: true,
              prefetched: _ProxyFetchResult(
                html: normalized,
                proxyBase: probeProxy,
                finalUrl: effectiveUrl,
              ),
            );
          }
        }
        return _RestrictionPlan(needsProxy: shouldUseProxy);
      }
    } catch (e) {
      _log('Restriction probe failed (disabling probe for session): $e');
      _sessionProxyDown = true;
    }

    return const _RestrictionPlan(needsProxy: false);
  }

  /// Fetches page source through CORS proxy with parallel race & cancellation.
  Future<_ProxyFetchResult?> _fetchPageSourceViaProxy(String url) async {
    if (!kIsWeb) return null;

    final proxies = _corsProxyUrls;
    if (proxies.isEmpty) return null;

    final completer = Completer<_ProxyFetchResult?>();
    final abortCompleter = Completer<void>();
    final client = http.Client();
    var pending = proxies.length;

    void abortRemaining() {
      if (!abortCompleter.isCompleted) {
        abortCompleter.complete();
      }
      client.close();
    }

    void settle() {
      pending--;
      if (pending == 0 && !completer.isCompleted) {
        abortRemaining();
        completer.complete(null);
      }
    }

    for (var i = 0; i < proxies.length; i++) {
      final proxyBase = proxies[i];
      final proxiedUrl = SWebViewProxyHtmlUtils.buildProxiedUrl(proxyBase, url);
      final req = http.AbortableRequest(
        'GET',
        Uri.parse(proxiedUrl),
        abortTrigger: abortCompleter.future,
      );
      if (widget.config.proxyHeaders != null) {
        req.headers.addAll(widget.config.proxyHeaders!);
      }

      client
          .send(req)
          .then((streamed) => http.Response.fromStream(streamed))
          .timeout(widget.config.proxyTimeout)
          .then((response) {
            if (completer.isCompleted) return;
            if (response.statusCode != 200) return;

            final decodedBody = SWebViewProxyHtmlUtils.decodeResponseBody(
              response.bodyBytes,
              response.headers,
            );
            final normalized = SWebViewProxyHtmlUtils.normalizeProxyHtml(
              decodedBody,
              headers: response.headers,
            );
            if (!SWebViewProxyHtmlUtils.looksLikeHtml(normalized)) return;

            final finalUrlHeader = response.headers['x-final-url']?.trim();
            final effectiveUrl =
                (finalUrlHeader != null && finalUrlHeader.isNotEmpty)
                ? finalUrlHeader
                : url;

            abortRemaining();
            completer.complete(
              _ProxyFetchResult(
                html: normalized,
                proxyBase: proxyBase,
                finalUrl: effectiveUrl,
              ),
            );
          })
          .catchError((Object e) {
            _log('Proxy[$i] failed: $e');
          })
          .whenComplete(settle);
    }

    return completer.future;
  }

  String _buildProxyHtmlOrThrow({
    required String pageSource,
    required String finalUrl,
    required String proxyBase,
  }) {
    var html = SWebViewProxyHtmlUtils.injectBaseTagIfMissing(
      pageSource,
      finalUrl,
    );

    html = SWebViewProxyHtmlUtils.injectProxyCompatibilityScript(
      html,
      proxyBase: proxyBase,
    );

    if (widget.darkMode) {
      html = _injectDarkModeStyleBlock(html);
    }

    if (SWebViewProxyHtmlUtils.isLikelyProxyIncompatibleDocument(html)) {
      throw _ProxyIncompatibleDocumentException(
        'Proxy-injected page requires first-party origin (likely anti-bot/challenge page). '
        'Use Open in New Tab for this URL.',
      );
    }

    return html;
  }

  Future<void> _loadThroughProxy(
    String url, {
    required bool useInitController,
    required int loadToken,
    _ProxyFetchResult? prefetched,
  }) async {
    if (_corsProxyUrls.isEmpty) {
      throw Exception(
        'Embedding is restricted by this site and no CORS proxy is configured.',
      );
    }

    _isUsingProxy = true;

    if (widget.config.useWorkerRenderedMode) {
      final proxied = SWebViewProxyHtmlUtils.buildProxiedUrl(
        _corsProxyUrls.first,
        url,
      );
      final workerUri = Uri.parse(proxied);
      final renderUri = workerUri.replace(
        queryParameters: {...workerUri.queryParameters, 'render': 'html'},
      );
      if (useInitController) {
        await _initControllerWithUri(renderUri);
      } else {
        await webViewController!.go(uri: renderUri);
      }
      return;
    }

    final fetched = prefetched ?? await _fetchPageSourceViaProxy(url);
    if (!mounted || loadToken != _loadToken) return;

    if (fetched == null) {
      throw Exception('Failed to load via proxy');
    }

    final html = _buildProxyHtmlOrThrow(
      pageSource: fetched.html,
      finalUrl: fetched.finalUrl,
      proxyBase: fetched.proxyBase,
    );

    final baseUri = Uri.tryParse(fetched.finalUrl) ?? Uri.parse(url);
    if (useInitController) {
      await _initControllerWithUri(baseUri, initialHtml: html);
    } else {
      await webViewController!.loadHtmlString(html, baseUri: baseUri);
    }
  }

  void _updateIframeTheme() {
    if (!kIsWeb) return;
    final filter = widget.darkMode ? 'invert(1) hue-rotate(180deg)' : 'none';
    final currentUri = webViewController?.currentUrlNotifier.value;
    web_utils.applyIframeFilter(
      currentUri?.toString() ?? '',
      filter,
      iframe: webViewController?.webIframe,
    );
  }

  String _injectDarkModeStyleBlock(String html) {
    const styleBlock = '''
<style id="swebview-dark-mode-override">
  img, video, canvas, picture, [style*="background-image"] {
    filter: invert(1) hue-rotate(-180deg) !important;
  }
</style>
''';
    final headTag = RegExp(r'<head\b[^>]*>', caseSensitive: false);
    if (headTag.hasMatch(html)) {
      return html.replaceFirstMapped(headTag, (match) {
        return '${match.group(0)}$styleBlock';
      });
    }
    return '$styleBlock$html';
  }

  Widget _buildFallbackUI() {
    final hasProxy = _corsProxyUrls.isNotEmpty;

    Future<void> onRetryWithProxy() async {
      if (!hasProxy) return;
      await SWebView.retryWithProxy(
        widget.url,
        showDebugLogs: widget.showDebugLogs,
      );
      if (!mounted) return;
      await _load(widget.url, forceInit: false);
    }

    void onOpenInNewTab() {
      SWebView.openInNewTab(widget.url, showDebugLogs: widget.showDebugLogs);
    }

    if (widget.fallbackBuilder != null) {
      return widget.fallbackBuilder!(context, onRetryWithProxy, onOpenInNewTab);
    }

    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: theme.colorScheme.outlineVariant,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                "Embedding Restricted",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                "This website prevents other applications from embedding it directly. You can open it in a new browser tab or configure a CORS proxy.",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasProxy && !_isUsingProxy) ...[
                    FilledButton.icon(
                      onPressed: onRetryWithProxy,
                      icon: const Icon(Icons.vpn_lock, size: 18),
                      label: const Text("Retry with Proxy"),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton.icon(
                    onPressed: onOpenInNewTab,
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text("Open in New Tab"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _ensureController() {
    final injected = widget.controller;
    if (injected != null) {
      if (!identical(webViewController, injected)) {
        webViewController = injected;
        _ownsController = false;
      }
      return;
    }

    if (webViewController == null) {
      webViewController = WebViewController();
      _ownsController = true;
    }
  }

  Future<void> _initControllerWithUri(Uri uri, {String? initialHtml}) async {
    _ensureController();
    await webViewController!.init(
      context: context,
      uri: uri,
      initialHtml: initialHtml,
      setState: (fn) {
        if (mounted) {
          setState(fn);
        }
      },
      onProgress: widget.onProgress,
      onPageStarted: (Uri pageUri) {
        _updateIframeTheme();
        widget.onPageStarted?.call(pageUri);
      },
      onUrlChanged: widget.onUrlChanged,
      onPageFinished: (Uri pageUri) {
        _updateIframeTheme();
        widget.onPageFinished?.call(pageUri);
      },
      onNavigationRequest: widget.onNavigationRequest,
      onWebNavigateRequest: _handleWebNavigateRequest,
      onJavaScriptMessage: widget.onJavaScriptMessage,
    );
  }

  void _handleWebNavigateRequest(String nextUrl) {
    final uri = Uri.tryParse(nextUrl);
    if (uri == null) return;
    final decision = widget.onNavigationRequest?.call(uri);
    if (decision == SWebViewNavigationDecision.prevent) return;
    unawaited(_load(nextUrl, forceInit: false));
  }

  /// Unified load pipeline for initial load and subsequent URL changes.
  /// Guards against overlapping loads using [_loadToken].
  Future<void> _load(String url, {required bool forceInit}) async {
    final useInitController =
        forceInit ||
        webViewController == null ||
        webViewController!.is_init == false;
    final loadToken = ++_loadToken;

    try {
      if (mounted) {
        setState(() {
          isLoaded = null;
        });
      }
      _ensureController();

      if (WebViewController.isTestMode) {
        if (useInitController) {
          await _initControllerWithUri(Uri.parse(url));
        }
        if (!mounted || loadToken != _loadToken) return;
        setState(() {
          isLoaded = true;
        });
        widget.onLoaded?.call();
        return;
      }

      if (kIsWeb && _autoDetectFrameRestrictions) {
        final plan = await _resolveLoadPlan(url);
        if (!mounted || loadToken != _loadToken) return;

        if (plan.needsProxy) {
          await _loadThroughProxy(
            url,
            useInitController: useInitController,
            loadToken: loadToken,
            prefetched: plan.prefetched,
          );
        } else {
          _isUsingProxy = false;
          final targetUri = Uri.parse(url);
          if (useInitController) {
            await _initControllerWithUri(targetUri);
          } else {
            await webViewController!.go(uri: targetUri);
          }
        }
      } else {
        _isUsingProxy = false;
        final targetUri = Uri.parse(url);
        if (useInitController) {
          await _initControllerWithUri(targetUri);
        } else {
          await webViewController!.go(uri: targetUri);
        }
      }

      if (!mounted || loadToken != _loadToken) return;
      setState(() {
        isLoaded = true;
      });
      widget.onLoaded?.call();
    } catch (e) {
      if (!mounted || loadToken != _loadToken) return;
      final errorMessage =
          'Failed to load: ${e.toString().replaceAll('Exception: ', '')}';

      if (e is _ProxyIncompatibleDocumentException) {
        setState(() {
          isLoaded = false;
        });
        if (widget.onProxyIncompatibleDocument != null) {
          widget.onProxyIncompatibleDocument!.call();
        } else {
          if (kIsWeb) widget.onIframeBlocked?.call();
          widget.onError?.call(errorMessage);
        }
        return;
      }

      if (kIsWeb) {
        widget.onIframeBlocked?.call();
      }

      setState(() {
        isLoaded = false;
      });
      widget.onError?.call(errorMessage);
    }
  }

  @override
  void didUpdateWidget(SWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showDebugLogs != widget.showDebugLogs) {
      SWebViewDebug.enabled = widget.showDebugLogs;
    }
    if (oldWidget.darkMode != widget.darkMode) {
      _updateIframeTheme();
    }
    if (!identical(oldWidget.controller, widget.controller)) {
      if (_ownsController) {
        webViewController?.dispose();
      }
      webViewController = widget.controller;
      _ownsController = widget.controller == null;
      unawaited(_load(widget.url, forceInit: true));
      return;
    }
    if (oldWidget.url != widget.url) {
      unawaited(_load(widget.url, forceInit: false));
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      webViewController?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Build the loading indicator widget
    Widget loadingWidget = Center(child: TickerFreeCircularProgressIndicator());

    // Build the webview widget only if controller is initialized
    Widget webviewWidget =
        webViewController != null && webViewController!.is_init
        ? WebView(
            controller: webViewController!,
            ignorePointerEvents: widget.ignorePointerEvents,
          )
        : const SizedBox.shrink();

    // Apply animations only when not in test mode
    if (!WebViewController.isTestMode) {
      loadingWidget = loadingWidget.animate(
        key: const ValueKey("loading"),
        effects: [
          FadeEffect(
            duration: Duration(seconds: 0, milliseconds: 500),
            curve: Curves.easeInOut,
          ),
        ],
      );
      webviewWidget = webviewWidget.animate(
        key: ValueKey("sWebview - ${widget.url}"),
        effects: [
          FadeEffect(
            duration: Duration(milliseconds: 250),
            curve: Curves.fastEaseInToSlowEaseOut,
          ),
        ],
      );
    }

    return Column(
      children: [
        // Toolbar with action buttons (web only)
        if (kIsWeb && widget.showToolbar) _buildToolbar(),

        // Main content
        Expanded(
          child: isLoaded == null
              ? loadingWidget
              : !isLoaded!
              ? _buildFallbackUI()
              : webviewWidget,
        ),
      ],
    );
  }

  Widget _buildToolbar() {
    final hasProxy = _corsProxyUrls.isNotEmpty;
    final isKnownRestricted = _isKnownRestrictedHost(widget.url);

    return SWebView.tapTarget(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 0.5,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (_isUsingProxy && !isKnownRestricted)
              Tooltip(
                message:
                    'Remove this URL from the proxy cache and reload directly',
                child: FilledButton.icon(
                  onPressed: () async {
                    await SWebView.removeFromCache(
                      widget.url,
                      showDebugLogs: widget.showDebugLogs,
                    );
                    if (!mounted) return;
                    _isUsingProxy = false;
                    await _load(widget.url, forceInit: false);
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Clear URL from Proxy'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .errorContainer,
                    foregroundColor: Theme.of(context)
                        .colorScheme
                        .onErrorContainer,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            if (!_isUsingProxy && hasProxy)
              Tooltip(
                message: 'Try loading this page through a CORS proxy',
                child: FilledButton.icon(
                  onPressed: () async {
                    await SWebView.retryWithProxy(
                      widget.url,
                      showDebugLogs: widget.showDebugLogs,
                    );
                    if (!mounted) return;
                    await _load(widget.url, forceInit: false);
                  },
                  icon: const Icon(Icons.vpn_lock, size: 18),
                  label: const Text('Retry with Proxy'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            Tooltip(
              message: 'Open this page in a new browser tab',
              child: OutlinedButton.icon(
                onPressed: () => SWebView.openInNewTab(
                  widget.url,
                  showDebugLogs: widget.showDebugLogs,
                ),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Open in New Tab'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ********************************** */

/// Exception thrown when a CORS-proxy-fetched HTML document is detected to be
/// incompatible with `data:` URL loading (e.g. Cloudflare challenge pages).
class _ProxyIncompatibleDocumentException implements Exception {
  final String message;

  const _ProxyIncompatibleDocumentException(this.message);

  @override
  String toString() => message;
}
