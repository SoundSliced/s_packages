import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SFutureButtonExampleScreen extends StatefulWidget {
  const SFutureButtonExampleScreen({super.key});

  @override
  State<SFutureButtonExampleScreen> createState() =>
      _SFutureButtonExampleScreenState();
}

class _SFutureButtonExampleScreenState
    extends State<SFutureButtonExampleScreen> {
  bool _showLifecycleButton = true;
  int _rapidTriggerCount = 0;
  double _resetSeconds = 1.2;
  final List<String> _log = <String>[];

  void _addLog(String message) {
    if (!mounted) return;
    setState(() {
      _log.insert(0, message);
      if (_log.length > 6) {
        _log.removeLast();
      }
    });
  }

  Future<bool?> _simulateSuccess() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    return true;
  }

  Future<bool?> _simulateException() async {
    await Future.delayed(const Duration(milliseconds: 900));
    throw Exception('Server returned 503');
  }

  Future<bool?> _simulateSilentReset() async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Returning null triggers internal controller.reset() silently.
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customResetDuration =
        Duration(milliseconds: (_resetSeconds * 1000).round());

    return Scaffold(
      appBar: AppBar(
        title: const Text('SFutureButton Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Async success & error states with automatic loading',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SFutureButton(
                    onTap: _simulateSuccess,
                    label: 'Async Success',
                    width: 220,
                    bgColor: Colors.blue.shade700,
                    onPostSuccess: () => _addLog('Basic success completed'),
                  ),
                  const SizedBox(height: 16),
                  SFutureButton(
                    onTap: _simulateException,
                    label: 'Async Error',
                    width: 220,
                    bgColor: Colors.red.shade700,
                    showErrorMessage: true,
                    onPostError: (err) => _addLog('Error: $err'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Square button, showErrorMessage, reset/dispose lifecycle & custom reset duration',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // Square button (width == height) + showErrorMessage: true
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Square Button (width == height)',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '56x56 square buttons with icon-only content and '
                    'showErrorMessage: true.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          SFutureButton(
                            width: 56,
                            height: 56,
                            borderRadius: 14,
                            bgColor: Colors.teal.shade600,
                            successColor: Colors.green.shade600,
                            icon: const Icon(
                              Icons.cloud_upload,
                              color: Colors.white,
                            ),
                            onTap: _simulateSuccess,
                            onPostSuccess: () =>
                                _addLog('Square upload succeeded'),
                          ),
                          const SizedBox(height: 6),
                          Text('Success', style: theme.textTheme.bodySmall),
                        ],
                      ),
                      Column(
                        children: [
                          SFutureButton(
                            width: 56,
                            height: 56,
                            borderRadius: 14,
                            bgColor: Colors.deepOrange.shade600,
                            showErrorMessage: true,
                            icon: const Icon(
                              Icons.bolt,
                              color: Colors.white,
                            ),
                            onTap: _simulateException,
                            onPostError: (e) => _addLog('Square error: $e'),
                          ),
                          const SizedBox(height: 6),
                          Text('Error + Msg', style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Rapid re-trigger, silent reset(), dispose() lifecycle & custom reset duration
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lifecycle: Rapid Re-Trigger, Reset & Dispose',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap rapidly while loading (deduplicated), return null to '
                    'trigger controller reset(), or unmount mid-flight to test '
                    'safe dispose().',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Custom reset duration: ${_resetSeconds.toStringAsFixed(1)}s',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _resetSeconds,
                    min: 0.4,
                    max: 3.0,
                    divisions: 13,
                    onChanged: (v) => setState(() => _resetSeconds = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mount Lifecycle Button'),
                    subtitle: const Text(
                      'Toggle off mid-request to exercise dispose()',
                    ),
                    value: _showLifecycleButton,
                    onChanged: (v) {
                      setState(() => _showLifecycleButton = v);
                      _addLog(v ? 'Mounted button' : 'Disposed button');
                    },
                  ),
                  const SizedBox(height: 8),
                  if (_showLifecycleButton)
                    Center(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          SFutureButton(
                            width: 155,
                            bgColor: Colors.indigo,
                            successDuration: customResetDuration,
                            errorDuration: customResetDuration,
                            label: 'Run (#$_rapidTriggerCount)',
                            onTap: () async {
                              setState(() => _rapidTriggerCount++);
                              _addLog(
                                'Started run #$_rapidTriggerCount',
                              );
                              return _simulateSuccess();
                            },
                            onPostSuccess: () => _addLog(
                              'Run #$_rapidTriggerCount done '
                              '(${_resetSeconds.toStringAsFixed(1)}s reset)',
                            ),
                          ),
                          SFutureButton(
                            width: 145,
                            bgColor: Colors.blueGrey.shade700,
                            label: 'Silent Reset',
                            onTap: () async {
                              _addLog('Silent reset (returns null)...');
                              final res = await _simulateSilentReset();
                              _addLog('Controller reset() completed');
                              return res;
                            },
                          ),
                        ],
                      ),
                    )
                  else
                    Center(
                      child: Text(
                        'Button unmounted — safe dispose verified.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Event Log
          Card(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Activity Log', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  if (_log.isEmpty)
                    Text(
                      'Tap any button above to observe lifecycle events.',
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    ..._log.map(
                      (e) => Text(
                        '• $e',
                        style: theme.textTheme.bodySmall,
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
