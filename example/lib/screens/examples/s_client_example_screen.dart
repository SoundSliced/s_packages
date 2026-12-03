import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SClientExampleScreen extends StatefulWidget {
  const SClientExampleScreen({super.key});

  @override
  State<SClientExampleScreen> createState() => _SClientExampleScreenState();
}

class _SClientExampleScreenState extends State<SClientExampleScreen> {
  String _responseText = 'No request made yet';
  bool _isLoading = false;
  ClientType _selectedBackend = ClientType.http;

  // Advanced interceptor demos
  late final CacheInterceptor _cacheInterceptor = CacheInterceptor(
    maxEntries: 3,
    defaultMaxAge: const Duration(minutes: 5),
  );
  String _cacheDemoOutput =
      'Tap buttons to test query-param normalization & eviction';
  String _authPreviewOutput =
      'Tap to generate Basic auth header via AuthInterceptor';
  String _loggingRedactionOutput = 'Tap to test short-token safe redaction';
  String _cancelStatus = 'Idle';
  bool _cancelableInFlight = false;

  @override
  void initState() {
    super.initState();
    _reconfigureClient();
  }

  void _reconfigureClient() {
    SClient.configure(
      ClientConfig(
        clientType: _selectedBackend,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        interceptors: [_cacheInterceptor],
      ),
    );
  }

  Future<void> _makeGetRequest() async {
    setState(() {
      _isLoading = true;
      _responseText = 'Loading...';
    });

    final (response, error) = await SClient.instance.get(
      url: 'https://jsonplaceholder.typicode.com/posts/1',
      clientType: _selectedBackend,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (error != null) {
        _responseText = 'Error: ${error.message}\n'
            'Type: ${error.type}\n'
            'Timeout: ${error.isTimeout}, Connection: ${error.isConnectionError}';
      } else if (response != null) {
        final preview = response.body.length > 200
            ? '${response.body.substring(0, 200)}...'
            : response.body;
        _responseText = 'GET Success (${response.statusCode})'
            '${response.isFromCache ? ' [CACHE HIT]' : ' [NETWORK]'}\n'
            'Backend: ${_selectedBackend.name}\n\n$preview';
      }
    });
  }

  Future<void> _makePostRequest() async {
    setState(() {
      _isLoading = true;
      _responseText = 'Posting...';
    });

    final (response, error) = await SClient.instance.post(
      url: 'https://jsonplaceholder.typicode.com/posts',
      body: {
        'title': 'Test Post',
        'body': 'This is a test from s_client',
        'userId': 1,
      },
      clientType: _selectedBackend,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (error != null) {
        _responseText = 'Error: ${error.message}';
      } else if (response != null) {
        _responseText = 'POST Success (${response.statusCode})\n'
            'Backend: ${_selectedBackend.name}\n\n${response.body}';
      }
    });
  }

  Future<void> _runCacheNormalizationAndEvictionDemo() async {
    _cacheInterceptor.clearCache();

    // 1. Seed entry with query params {b: 2, a: 1}
    final req1 = ClientRequest(
      method: 'GET',
      url: 'https://api.example.com/items',
      queryParameters: const {'b': '2', 'a': '1'},
    );
    await _cacheInterceptor.onRequest(req1);
    await _cacheInterceptor.onResponse(
      req1,
      ClientResponse(
        statusCode: 200,
        body: '{"ok":true,"order":"a=1&b=2"}',
        bodyBytes: const [],
        headers: const {},
        requestUrl: req1.url,
        method: 'GET',
      ),
    );

    // 2. Request same params in reversed order {a: 1, b: 2} -> normalized cache hit!
    final req2 = ClientRequest(
      method: 'GET',
      url: 'https://api.example.com/items',
      queryParameters: const {'a': '1', 'b': '2'},
    );
    await _cacheInterceptor.onRequest(req2);
    final hitResp = await _cacheInterceptor.onResponse(
      req2,
      ClientResponse(
        statusCode: 200,
        body: 'fallback',
        bodyBytes: const [],
        headers: const {},
        requestUrl: req2.url,
        method: 'GET',
      ),
    );

    // 3. Fill past maxEntries (3) to trigger O(1) oldest eviction
    for (var i = 1; i <= 4; i++) {
      final r = ClientRequest(
        method: 'GET',
        url: 'https://api.example.com/item/$i',
      );
      await _cacheInterceptor.onRequest(r);
      await _cacheInterceptor.onResponse(
        r,
        ClientResponse(
          statusCode: 200,
          body: '{"id":$i}',
          bodyBytes: const [],
          headers: const {},
          requestUrl: r.url,
          method: 'GET',
        ),
      );
    }

    if (!mounted) return;
    setState(() {
      _cacheDemoOutput = '1) Query {b:2, a:1} cached\n'
          '2) Query {a:1, b:2} isFromCache=${hitResp.isFromCache}\n'
          '3) Inserted 4 more entries (maxEntries=3) -> cacheSize=${_cacheInterceptor.cacheSize}';
    });
  }

  Future<void> _runAuthPreviewDemo() async {
    final interceptor = AuthInterceptor(
      authType: AuthType.basic,
      username: 'pilot',
      password: 'secret-password',
    );
    final updated = await interceptor.onRequest(
      ClientRequest(method: 'GET', url: 'https://api.example.com/profile'),
    );
    if (!mounted) return;
    setState(() {
      _authPreviewOutput =
          'Authorization: ${updated?.headers['Authorization'] ?? '(none)'}';
    });
  }

  Future<void> _runLoggingRedactionDemo() async {
    final capturedLogs = <String>[];
    final logger = LoggingInterceptor(
      logRequest: true,
      logRequestHeaders: true,
      logRequestBody: false,
      logger: capturedLogs.add,
    );

    // Short Authorization token (< 10 chars) must redact safely without RangeError
    await logger.onRequest(
      ClientRequest(
        method: 'GET',
        url: 'https://api.example.com/secure',
        headers: const {'Authorization': 'tok_12'},
      ),
    );

    if (!mounted) return;
    setState(() {
      _loggingRedactionOutput = capturedLogs.isEmpty
          ? 'No log captured'
          : capturedLogs.join('\n').trim();
    });
  }

  Future<void> _startCancelableRequest() async {
    setState(() {
      _cancelableInFlight = true;
      _cancelStatus = 'Request in flight (cancelKey: "demo_cancel")...';
    });

    final (response, error) = await SClient.instance.get(
      url: 'https://httpbin.org/delay/5',
      clientType: ClientType.dio,
      cancelKey: 'demo_cancel',
    );

    if (!mounted) return;
    setState(() {
      _cancelableInFlight = false;
      if (error != null) {
        _cancelStatus = 'Ended with ${error.type.name}: ${error.message}';
      } else if (response != null) {
        _cancelStatus = 'Completed (${response.statusCode})';
      }
    });
  }

  void _cancelInFlightRequest() {
    SClient.instance.cancel('demo_cancel', reason: 'Canceled by user');
    setState(() {
      _cancelStatus = 'Cancel signal sent for cancelKey "demo_cancel"';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('s_client Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'Switch HTTP/Dio backends & run safe GET/POST requests',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<ClientType>(
                    segments: const [
                      ButtonSegment(
                        value: ClientType.http,
                        label: Text('HTTP'),
                        icon: Icon(Icons.http),
                      ),
                      ButtonSegment(
                        value: ClientType.dio,
                        label: Text('Dio'),
                        icon: Icon(Icons.rocket_launch),
                      ),
                    ],
                    selected: {_selectedBackend},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _selectedBackend = selection.first;
                        _reconfigureClient();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _makeGetRequest,
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('GET'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _makePostRequest,
                          icon: const Icon(Icons.upload, size: 18),
                          label: const Text('POST'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    constraints: const BoxConstraints(minHeight: 110),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : Text(
                            _responseText,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'CacheInterceptor, AuthInterceptor, LoggingInterceptor & cancelKey',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

          // CacheInterceptor card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'CacheInterceptor (Query Normalization & Eviction)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _cacheDemoOutput,
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _runCacheNormalizationAndEvictionDemo,
                          icon: const Icon(Icons.cached, size: 18),
                          label: const Text('Run Cache Demo'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          _cacheInterceptor.clearCache();
                          setState(() {
                            _cacheDemoOutput =
                                'Cache cleared (cacheSize=${_cacheInterceptor.cacheSize})';
                          });
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // AuthInterceptor card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'AuthInterceptor (Basic Auth Header Preview)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _authPreviewOutput,
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _runAuthPreviewDemo,
                    icon: const Icon(Icons.lock_outline, size: 18),
                    label: const Text('Generate Basic Header'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // LoggingInterceptor card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'LoggingInterceptor (Short-Token Safe Redaction)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _loggingRedactionOutput,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _runLoggingRedactionDemo,
                    icon: const Icon(Icons.visibility_off, size: 18),
                    label: const Text('Log Short Token ("tok_12")'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // cancelKey cancellation card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Request Cancellation (cancelKey)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _cancelStatus,
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _cancelableInFlight
                              ? null
                              : _startCancelableRequest,
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text('Start 5s GET'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _cancelableInFlight
                              ? _cancelInFlightRequest
                              : null,
                          icon: const Icon(Icons.cancel, size: 18),
                          label: const Text('Cancel'),
                        ),
                      ),
                    ],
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
