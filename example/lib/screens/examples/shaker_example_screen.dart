import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class ShakerExampleScreen extends StatefulWidget {
  const ShakerExampleScreen({super.key});

  @override
  State<ShakerExampleScreen> createState() => _ShakerExampleScreenState();
}

class _ShakerExampleScreenState extends State<ShakerExampleScreen> {
  // Basic boolean-driven shake
  bool _basicShaking = false;

  // Advanced controller-driven shake
  final ShakeController _shakeController = ShakeController();
  double _hz = 6.0;
  int _durationMs = 1200;
  final List<String> _completionLog = <String>[];

  @override
  void initState() {
    super.initState();
    _shakeController.addListener(_onControllerUpdate);
  }

  @override
  void dispose() {
    _shakeController.removeListener(_onControllerUpdate);
    _shakeController.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  void _log(String message) {
    if (!mounted) return;
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    setState(() {
      _completionLog.insert(0, '[$ts] $message');
      if (_completionLog.length > 6) {
        _completionLog.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isControllerShaking = _shakeController.isShaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shaker Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Boolean-triggered shake animation via isShaking',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Shaker(
                    isShaking: _basicShaking,
                    duration: const Duration(milliseconds: 900),
                    onComplete: () {
                      if (mounted) {
                        setState(() => _basicShaking = false);
                      }
                      _log('Basic shake onComplete fired');
                    },
                    child: const Icon(
                      Icons.notifications_active,
                      size: 64,
                      color: Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _basicShaking
                        ? null
                        : () => setState(() => _basicShaking = true),
                    icon: const Icon(Icons.vibration),
                    label: Text(_basicShaking ? 'Shaking...' : 'Trigger Shake'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'ShakeController start/stop, zero-ticker idle state, custom Hz/duration & onComplete log',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'ShakeController & Custom Params',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        avatar: Icon(
                          isControllerShaking
                              ? Icons.motion_photos_on
                              : Icons.bedtime,
                          size: 16,
                        ),
                        label: Text(
                          isControllerShaking ? 'Active' : 'Idle (0 ticker)',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'When idle, Shaker returns the raw child directly with '
                    'zero ticker overhead.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Shaker(
                      controller: _shakeController,
                      hz: _hz,
                      duration: Duration(milliseconds: _durationMs),
                      rotation: -0.05,
                      offset: const Offset(0.35, 0.25),
                      curve: Curves.easeInOut,
                      onComplete: () => _log(
                        'Controller shake complete (${_hz.toStringAsFixed(0)}Hz, ${_durationMs}ms)',
                      ),
                      child: Container(
                        width: 140,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.teal.shade600,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.gamepad, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'TARGET',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () {
                          _shakeController.shake();
                          _log('controller.shake() called');
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: isControllerShaking
                            ? () {
                                _shakeController.stop();
                                _log(
                                    'controller.stop() called (returned to idle)');
                              }
                            : null,
                        icon: const Icon(Icons.stop),
                        label: const Text('Stop'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Frequency (hz): ${_hz.toStringAsFixed(0)} Hz',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _hz,
                    min: 1,
                    max: 14,
                    divisions: 13,
                    onChanged: (v) => setState(() => _hz = v),
                  ),
                  Text(
                    'Duration: ${_durationMs}ms',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _durationMs.toDouble(),
                    min: 300,
                    max: 3000,
                    divisions: 27,
                    onChanged: (v) => setState(() => _durationMs = v.round()),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // onComplete callback log
          Card(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'onComplete Callback Log',
                        style: theme.textTheme.titleMedium,
                      ),
                      if (_completionLog.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(_completionLog.clear),
                          child: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (_completionLog.isEmpty)
                    Text(
                      'Trigger a shake to observe onComplete callbacks.',
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    ..._completionLog.map(
                      (e) => Text(
                        e,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
