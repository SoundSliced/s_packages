import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SConnectivityExampleScreen extends StatefulWidget {
  const SConnectivityExampleScreen({super.key});

  @override
  State<SConnectivityExampleScreen> createState() =>
      _SConnectivityExampleScreenState();
}

class _SConnectivityExampleScreenState
    extends State<SConnectivityExampleScreen> {
  final List<String> _eventLog = [];
  bool _showNoInternetSnackbar = false;
  int _reinitCount = 0;
  int _listenerSignalCount = 0;
  bool _previewOfflineBadgeAlways = true;

  @override
  void initState() {
    super.initState();
    SConnectivity.listenable.addListener(_onListenableChanged);
    _initializeConnectivity(showSnackbar: _showNoInternetSnackbar);
  }

  void _onListenableChanged() {
    if (!mounted) return;
    setState(() {
      _listenerSignalCount++;
    });
  }

  Future<void> _initializeConnectivity({required bool showSnackbar}) async {
    await SConnectivity.initialiseInternetConnectivityListener(
      emitInitialStatus: true,
      showDebugLog: false,
      showNoInternetSnackbar: showSnackbar,
      onConnected: () => _logEvent('Connected'),
      onDisconnected: () => _logEvent('Disconnected'),
    );
    if (!mounted) return;
    setState(() {
      _reinitCount++;
      _logEvent(
        'Re-initialized #$_reinitCount (showNoInternetSnackbar=$showSnackbar)',
      );
    });
  }

  void _logEvent(String event) {
    if (!mounted) return;
    setState(() {
      _eventLog.insert(
        0,
        '${DateTime.now().toString().substring(11, 19)} • $event',
      );
      if (_eventLog.length > 10) _eventLog.removeLast();
    });
  }

  @override
  void dispose() {
    SConnectivity.listenable.removeListener(_onListenableChanged);
    SConnectivity.disposeInternetConnectivityListener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('s_connectivity Example'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(
              child: NoInternetWidget(
                size: 28,
                shouldAnimate: true,
                shouldShowWhenNoInternet: true,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'Live SConnectivity.listenable status & event log',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          // Live Status Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Live Connection Status',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<bool>(
                    valueListenable: SConnectivity.listenable,
                    builder: (context, isConnected, _) {
                      return Row(
                        children: [
                          Icon(
                            isConnected ? Icons.wifi : Icons.wifi_off,
                            color: isConnected ? Colors.green : Colors.red,
                            size: 44,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isConnected ? 'Online' : 'Offline',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isConnected ? Colors.green : Colors.red,
                                  ),
                                ),
                                Text(
                                  isConnected
                                      ? 'Internet connection available'
                                      : 'No internet connection detected',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      SConnectivity.emitCurrentStateNow();
                    },
                    icon: const Icon(Icons.sync, size: 18),
                    label: const Text('Emit Current State Now'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'NoInternetWidget preview & safe re-init preserving listeners',
            color: Colors.deepOrange,
          ),
          const SizedBox(height: 12),

          // NoInternetWidget Preview Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'NoInternetWidget Preview',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      NoInternetWidget(
                        size: 40,
                        backgroundColor: Colors.red,
                        iconColor: Colors.white,
                        icon: Icons.wifi_off_rounded,
                        shouldShowWhenNoInternet: !_previewOfflineBadgeAlways,
                        shouldAnimate: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title:
                        const Text('Force preview visible (even when online)'),
                    subtitle: const Text(
                      'Toggles shouldShowWhenNoInternet to inspect styling',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _previewOfflineBadgeAlways,
                    onChanged: (v) {
                      setState(() => _previewOfflineBadgeAlways = v);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Re-initialization & snackbar toggle preserving active listeners
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Re-Initialize Listener & Snackbar Overlay',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Re-init calls: $_reinitCount • Active listenable updates: $_listenerSignalCount',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepOrange.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('showNoInternetSnackbar'),
                    subtitle: const Text(
                      'Re-initializes SConnectivity while keeping SConnectivity.listenable listeners attached',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _showNoInternetSnackbar,
                    onChanged: (value) {
                      setState(() => _showNoInternetSnackbar = value);
                      _initializeConnectivity(showSnackbar: value);
                    },
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _initializeConnectivity(
                      showSnackbar: _showNoInternetSnackbar,
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Re-Initialize Connectivity Listener'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Event Log
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Event Log',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _eventLog.clear()),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  if (_eventLog.isEmpty)
                    const Text(
                      'Connectivity events will appear here.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  else
                    ..._eventLog.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          entry,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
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
