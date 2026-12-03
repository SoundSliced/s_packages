import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

enum _RateLimitMode { none, debounce, throttle }

class SignalsWatchExampleScreen extends StatefulWidget {
  const SignalsWatchExampleScreen({super.key});

  @override
  State<SignalsWatchExampleScreen> createState() =>
      _SignalsWatchExampleScreenState();
}

class _SignalsWatchExampleScreenState extends State<SignalsWatchExampleScreen> {
  // Basic signals
  final counter = SignalsWatch.signal<int>(0);
  late final doubled = SignalsWatch.computed<int>(() => counter.value * 2);

  // Advanced: signal-source swap
  final signalA = SignalsWatch.signal<String>('Alpha #1');
  final signalB = SignalsWatch.signal<String>('Beta #1');
  bool _useSignalB = false;
  int _swapTickA = 1;
  int _swapTickB = 1;

  // Advanced: live debounce/throttle switching
  final rapidCounter = SignalsWatch.signal<int>(0);
  _RateLimitMode _rateMode = _RateLimitMode.debounce;

  // Advanced: onAfterBuild log
  final List<String> _afterBuildLog = [];

  // Advanced: nullable Signal.reset()
  final nullableNote = SignalsWatch.signal<String?>(null);

  @override
  void initState() {
    super.initState();
    SignalsWatch.initializeSignalsObserver();
  }

  void _appendAfterBuildLog(String entry) {
    if (!mounted) return;
    final ts = DateTime.now().toString().substring(11, 19);
    setState(() {
      _afterBuildLog.insert(0, '$ts • $entry');
      if (_afterBuildLog.length > 6) {
        _afterBuildLog.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeSwappedSignal = _useSignalB ? signalB : signalA;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SignalsWatch Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'Reactive SignalsWatch counter & computed derived signal',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          // Basic reactive counter + computed
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Counter & Computed Signal',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  counter.observe(
                    (value) => Text(
                      'Count: $value',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  doubled.observe(
                    (value) => Text(
                      'Computed doubled: $value',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => counter.value++,
                        child: const Text('Increment'),
                      ),
                      ElevatedButton(
                        onPressed: () => counter.value--,
                        child: const Text('Decrement'),
                      ),
                      OutlinedButton(
                        onPressed: () => counter.reset(),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Signal-source swap, live debounce/throttle, onAfterBuild & nullable reset()',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

          // 1. Signal-source swap
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Live Signal-Source Swap',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Same SignalsWatch.fromSignal instance switched between Signal A and Signal B',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SignalsWatch.fromSignal(
                      activeSwappedSignal,
                      onAfterBuild: (String value) {
                        _appendAfterBuildLog('Swapped watch built: "$value"');
                      },
                      builder: (value) => Text(
                        'Observed (${_useSignalB ? 'B' : 'A'}): $value',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () =>
                            setState(() => _useSignalB = !_useSignalB),
                        icon: const Icon(Icons.swap_horiz, size: 18),
                        label: Text(
                          _useSignalB ? 'Switch to A' : 'Switch to B',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          _swapTickA++;
                          signalA.value = 'Alpha #$_swapTickA';
                        },
                        child: const Text('Update A'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          _swapTickB++;
                          signalB.value = 'Beta #$_swapTickB';
                        },
                        child: const Text('Update B'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. Debounce / Throttle live switching
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Debounce / Throttle Live Switching',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<_RateLimitMode>(
                    segments: const [
                      ButtonSegment(
                        value: _RateLimitMode.none,
                        label: Text('None'),
                      ),
                      ButtonSegment(
                        value: _RateLimitMode.debounce,
                        label: Text('Debounce'),
                      ),
                      ButtonSegment(
                        value: _RateLimitMode.throttle,
                        label: Text('Throttle'),
                      ),
                    ],
                    selected: {_rateMode},
                    onSelectionChanged: (s) {
                      setState(() => _rateMode = s.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  SignalsWatch.fromSignal(
                    rapidCounter,
                    debounce: _rateMode == _RateLimitMode.debounce
                        ? const Duration(milliseconds: 400)
                        : null,
                    throttle: _rateMode == _RateLimitMode.throttle
                        ? const Duration(milliseconds: 600)
                        : null,
                    builder: (value) => Text(
                      'Delivered value (${_rateMode.name}): $value',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => rapidCounter.value++,
                          icon: const Icon(Icons.bolt, size: 18),
                          label: const Text('Rapid Tap +1'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => rapidCounter.reset(),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 3. Nullable Signal.reset()
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Nullable Signal.reset()',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  SignalsWatch.fromSignal(
                    nullableNote,
                    builder: (note) => Text(
                      note == null ? 'Value: null (initial)' : 'Value: "$note"',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        color: note == null
                            ? Colors.grey.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: () => nullableNote.value =
                            'Hello at ${DateTime.now().second}s',
                        child: const Text('Set Non-Null Value'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => nullableNote.reset(),
                        icon: const Icon(Icons.restore, size: 18),
                        label: const Text('Call .reset() -> null'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 4. onAfterBuild log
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
                        'onAfterBuild Log',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _afterBuildLog.clear()),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  if (_afterBuildLog.isEmpty)
                    const Text(
                      'Post-frame build callbacks will appear here.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  else
                    ..._afterBuildLog.map(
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
