import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class TickerFreeCircularProgressIndicatorExampleScreen extends StatefulWidget {
  const TickerFreeCircularProgressIndicatorExampleScreen({super.key});

  @override
  State<TickerFreeCircularProgressIndicatorExampleScreen> createState() =>
      _TickerFreeCircularProgressIndicatorExampleScreenState();
}

class _TickerFreeCircularProgressIndicatorExampleScreenState
    extends State<TickerFreeCircularProgressIndicatorExampleScreen> {
  // Basic demo state
  double _progress = 0.35;
  bool _isSimulating = false;
  Timer? _simulationTimer;

  // Advanced demo state
  bool _tickerEnabled = true;
  int _delayRunId = 0;
  int _delaySeconds = 2;
  double _customStrokeWidth = 6.0;
  double _customSize = 48.0;
  StrokeCap _customStrokeCap = StrokeCap.round;

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  void _startSimulatedProgress() {
    _simulationTimer?.cancel();
    setState(() {
      _isSimulating = true;
      _progress = 0.0;
    });
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 120), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _progress = (_progress + 0.1).clamp(0.0, 1.0);
        if (_progress >= 1.0) {
          _isSimulating = false;
          t.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TickerFree Progress Indicator'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _TickerSectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Hot-restart safe indeterminate and determinate spinners without TickerProviderStateMixin.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Indeterminate Spinners',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TickerFreeCircularProgressIndicator(
                        color: Colors.blue,
                        strokeWidth: 3.0,
                        size: 24,
                      ),
                      TickerFreeCircularProgressIndicator(
                        color: Colors.indigo,
                        strokeWidth: 4.0,
                      ),
                      TickerFreeCircularProgressIndicator(
                        color: Colors.teal,
                        strokeWidth: 5.5,
                        size: 52,
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      const Text(
                        'Determinate Progress',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        '${(_progress * 100).round()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TickerFreeCircularProgressIndicator(
                      value: _progress,
                      color: Colors.green,
                      backgroundColor: Colors.green.withValues(alpha: 0.2),
                      strokeWidth: 6.0,
                      size: 48,
                    ),
                  ),
                  Slider(
                    value: _progress,
                    onChanged: _isSimulating
                        ? null
                        : (v) => setState(() => _progress = v),
                  ),
                  FilledButton.icon(
                    onPressed: _isSimulating ? null : _startSimulatedProgress,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      _isSimulating ? 'Simulating...' : 'Simulate 0% → 100%',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _TickerSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'defaultWidgetAfterDelay (smooth switch + timer stop), TickerMode pause/resume, and custom stroke/colors/sizes.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '1. defaultWidgetAfterDelay (Timer Stops After Switch)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Spins for ${_delaySeconds}s then smoothly switches to the fallback widget and cancels its animation timer.',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: TickerFreeCircularProgressIndicator(
                      key: ValueKey('delay_run_$_delayRunId'),
                      color: colorScheme.primary,
                      size: 38,
                      delay: Duration(seconds: _delaySeconds),
                      defaultWidgetAfterDelay: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: colorScheme.tertiary,
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Switched after delay (timer stopped)',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('1s'),
                        selected: _delaySeconds == 1,
                        onSelected: (_) => setState(() {
                          _delaySeconds = 1;
                          _delayRunId++;
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('2s'),
                        selected: _delaySeconds == 2,
                        onSelected: (_) => setState(() {
                          _delaySeconds = 2;
                          _delayRunId++;
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('4s'),
                        selected: _delaySeconds == 4,
                        onSelected: (_) => setState(() {
                          _delaySeconds = 4;
                          _delayRunId++;
                        }),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => setState(() => _delayRunId++),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Restart Delay'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('2. TickerMode(enabled: ...)'),
                    subtitle: Text(
                      _tickerEnabled
                          ? 'Active: spinner animates normally'
                          : 'Paused: animation timer stops cleanly',
                    ),
                    value: _tickerEnabled,
                    onChanged: (v) => setState(() => _tickerEnabled = v),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TickerMode(
                      enabled: _tickerEnabled,
                      child: TickerFreeCircularProgressIndicator(
                        color: _tickerEnabled
                            ? colorScheme.primary
                            : colorScheme.outline,
                        strokeWidth: 5,
                        size: 44,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '3. Custom Stroke, Colors & Sizes',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TickerFreeCircularProgressIndicator(
                      color: Colors.deepPurple,
                      backgroundColor: Colors.deepPurple.withValues(alpha: 0.2),
                      strokeWidth: _customStrokeWidth,
                      strokeCap: _customStrokeCap,
                      size: _customSize,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                      'Stroke width: ${_customStrokeWidth.toStringAsFixed(1)}'),
                  Slider(
                    value: _customStrokeWidth,
                    min: 2,
                    max: 12,
                    divisions: 10,
                    onChanged: (v) => setState(() => _customStrokeWidth = v),
                  ),
                  Text('Size: ${_customSize.round()}px'),
                  Slider(
                    value: _customSize,
                    min: 24,
                    max: 80,
                    divisions: 14,
                    onChanged: (v) => setState(() => _customSize = v),
                  ),
                  Wrap(
                    spacing: 8,
                    children: StrokeCap.values.map((cap) {
                      return ChoiceChip(
                        label: Text(cap.name),
                        selected: _customStrokeCap == cap,
                        onSelected: (_) =>
                            setState(() => _customStrokeCap = cap),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TickerSectionHeader extends StatelessWidget {
  const _TickerSectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
