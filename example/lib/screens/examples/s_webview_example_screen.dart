import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';
import 'package:s_packages/s_webview/src/_s_webview/webview_controller/webview_controller.dart';

class SWebviewExampleScreen extends StatefulWidget {
  const SWebviewExampleScreen({super.key});

  @override
  State<SWebviewExampleScreen> createState() => _SWebviewExampleScreenState();
}

class _SWebviewExampleScreenState extends State<SWebviewExampleScreen> {
  late final WebViewController _controller;

  String currentUrl = 'https://pub.dev';
  String lastSeenUrl = 'https://pub.dev';
  String? lastError;
  String? lastJsMessage;

  int progress = 0;
  bool isLoading = false;
  int _reloadToken = 0;

  // Advanced config & policy toggles
  bool ignorePointerEvents = false;
  bool blockCrossHostNavigation = false;
  bool autoDetectFrameRestrictions = true;
  bool cacheProxyByHost = true;
  bool darkMode = false;

  static const List<(String, String)> _presetUrls = [
    ('Pub.dev', 'https://pub.dev'),
    ('Flutter.dev', 'https://flutter.dev'),
    ('GitHub', 'https://github.com'),
    ('Hacker News', 'https://news.ycombinator.com'),
    ('Wikipedia', 'https://www.wikipedia.org'),
    ('Windy', 'https://www.windy.com'),
    ('StackOverflow', 'https://www.stackoverflow.com'),
    ('NY Times', 'https://www.nytimes.com'),
    ('YouTube', 'https://www.youtube.com'),
    ('Reddit', 'https://www.reddit.com'),
  ];

  static const String _customProxyUrl = String.fromEnvironment(
    'SWEBVIEW_PROXY_URL',
  );

  SWebViewConfig get _config => SWebViewConfig(
        autoDetectFrameRestrictions: autoDetectFrameRestrictions,
        proxyCacheTtl: const Duration(days: 7),
        cacheProxyByHost: cacheProxyByHost,
        corsProxyUrls:
            _customProxyUrl.isNotEmpty ? [_customProxyUrl] : const [],
      );

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setUrl(String url) {
    setState(() {
      currentUrl = url;
      lastError = null;
      progress = 0;
      isLoading = true;
    });
  }

  Future<void> _retryCurrentWithProxy() async {
    await SWebView.retryWithProxy(currentUrl, showDebugLogs: true);
    if (!mounted) return;
    setState(() {
      _reloadToken++;
      lastError = null;
      progress = 0;
      isLoading = true;
    });
  }

  Future<void> _clearCurrentFromProxyCache() async {
    await SWebView.removeFromCache(currentUrl, showDebugLogs: true);
    if (!mounted) return;
    setState(() {
      _reloadToken++;
      lastError = null;
    });
  }

  SWebViewNavigationDecision _handleNavigationDecision(Uri uri) {
    if (!blockCrossHostNavigation) {
      return SWebViewNavigationDecision.navigate;
    }

    final currentHost = Uri.tryParse(currentUrl)?.host.toLowerCase();
    final nextHost = uri.host.toLowerCase();

    if (currentHost != null &&
        currentHost.isNotEmpty &&
        nextHost != currentHost) {
      if (mounted) {
        setState(() {
          lastError =
              'Navigation prevented by policy: $nextHost (current host: $currentHost)';
        });
      }
      return SWebViewNavigationDecision.prevent;
    }

    return SWebViewNavigationDecision.navigate;
  }

  @override
  Widget build(BuildContext context) {
    final progressValue = (progress.clamp(0, 100)) / 100;
    final isCachedForProxy = SWebView.isUrlInProxyCache(currentUrl);
    final proxyCacheEntries = SWebView.getProxyCache();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SWebView Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'Cross-platform URL loading, progress & error/JS states',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          // URL presets & loading state
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: 6,
                      children: _presetUrls.map((entry) {
                        final (label, url) = entry;
                        final selected = currentUrl == url;
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: (_) => _setUrl(url),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Current: $currentUrl',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Last seen: $lastSeenUrl',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: isLoading ? progressValue : 1.0,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isLoading ? '$progress%' : 'Ready',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Error & JS message banners, kept in one always-present list slot:
          // adding/removing list children above SWebView would shift its
          // index, making the ListView rebuild it from scratch (and reload).
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Error banner
              if (lastError != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lastError!,
                          style: TextStyle(
                              fontSize: 12, color: Colors.red.shade700),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => lastError = null),
                      ),
                    ],
                  ),
                ),
              ],

              // JS message banner
              if (lastJsMessage != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.message_outlined, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'JS message: $lastJsMessage',
                          style: TextStyle(
                              fontSize: 12, color: Colors.blue.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 12),

          // Live SWebView viewport
          Container(
            height: 360,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: SWebView(
              key: ValueKey(
                '$currentUrl-$ignorePointerEvents-$darkMode-$autoDetectFrameRestrictions-$cacheProxyByHost-$_reloadToken',
              ),
              controller: _controller,
              config: _config,
              url: currentUrl,
              autoDetectFrameRestrictions: autoDetectFrameRestrictions,
              showDebugLogs: true,
              ignorePointerEvents: ignorePointerEvents,
              darkMode: darkMode,
              onProgress: (value) {
                if (!mounted) return;
                setState(() {
                  progress = value;
                  isLoading = value < 100;
                });
              },
              onPageStarted: (uri) {
                if (!mounted) return;
                setState(() {
                  isLoading = true;
                  lastSeenUrl = uri.toString();
                });
              },
              onPageFinished: (uri) {
                if (!mounted) return;
                setState(() {
                  progress = 100;
                  isLoading = false;
                  lastSeenUrl = uri.toString();
                });
              },
              onUrlChanged: (uri) {
                if (!mounted) return;
                setState(() => lastSeenUrl = uri.toString());
              },
              onNavigationRequest: _handleNavigationDecision,
              onJavaScriptMessage: (message) {
                if (!mounted) return;
                setState(() => lastJsMessage = message);
              },
              onError: (error) {
                if (mounted) {
                  setState(() {
                    lastError = error;
                    isLoading = false;
                  });
                }
              },
              onLoaded: () {
                if (mounted) {
                  setState(() {
                    lastError = null;
                    isLoading = false;
                  });
                }
              },
              onIframeBlocked: () {
                if (mounted) {
                  setState(() {
                    lastError =
                        'Site blocks iframe embedding. Try "Retry with Proxy" or "Open in New Tab".';
                  });
                }
              },
              onProxyIncompatibleDocument: () {
                if (mounted) {
                  setState(() {
                    lastError =
                        'Proxy document is incompatible with embedded rendering. Use "Open in New Tab".';
                    isLoading = false;
                  });
                }
              },
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Proxy retry/cache controls, navigation policy & rendering options',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

          // Proxy & cache controls
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Proxy Retry & Restriction Cache',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Current URL in proxy cache: $isCachedForProxy • Total cached hosts: ${proxyCacheEntries.length}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _retryCurrentWithProxy,
                        icon: const Icon(Icons.replay, size: 18),
                        label: const Text('Retry with Proxy'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _clearCurrentFromProxyCache,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Remove from Cache'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => SWebView.openInNewTab(
                          currentUrl,
                          addToProxyCacheForNextTime: false,
                        ),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: const Text('Open in New Tab'),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  SwitchListTile.adaptive(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('autoDetectFrameRestrictions'),
                    subtitle: const Text(
                      'Automatically detect X-Frame-Options / CSP restrictions',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: autoDetectFrameRestrictions,
                    onChanged: (v) =>
                        setState(() => autoDetectFrameRestrictions = v),
                  ),
                  SwitchListTile.adaptive(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('cacheProxyByHost'),
                    subtitle: const Text(
                      'Cache proxy decisions per host instead of full URL',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: cacheProxyByHost,
                    onChanged: (v) => setState(() => cacheProxyByHost = v),
                  ),
                  SwitchListTile.adaptive(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Block cross-host navigation'),
                    subtitle: const Text(
                      'Demonstrates onNavigationRequest callback decisions',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: blockCrossHostNavigation,
                    onChanged: (v) =>
                        setState(() => blockCrossHostNavigation = v),
                  ),
                  SwitchListTile.adaptive(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Disable pointer events'),
                    subtitle: const Text(
                      'When enabled, taps/scrolls are ignored by the webview',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: ignorePointerEvents,
                    onChanged: (v) => setState(() => ignorePointerEvents = v),
                  ),
                  SwitchListTile.adaptive(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dark Mode'),
                    subtitle: const Text(
                      'Applies dark theme rendering to the webview',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: darkMode,
                    onChanged: (v) => setState(() => darkMode = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
