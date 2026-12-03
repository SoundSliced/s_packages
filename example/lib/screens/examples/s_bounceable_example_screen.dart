import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SBounceableExampleScreen extends StatefulWidget {
  const SBounceableExampleScreen({super.key});

  @override
  State<SBounceableExampleScreen> createState() =>
      _SBounceableExampleScreenState();
}

class _SBounceableExampleScreenState extends State<SBounceableExampleScreen> {
  int _basicTapCount = 0;

  double _scaleFactor = 0.88;
  bool _isBounceEnabled = true;
  int _tapCount = 0;
  int _doubleTapCount = 0;
  int _longPressCount = 0;
  String _lastEvent = 'No gesture yet';

  void _recordEvent(String event) {
    setState(() => _lastEvent = event);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SBounceable Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Simple tap-to-bounce feedback wrapper',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SBounceable(
                    enableHapticFeedback: true,
                    onTap: () => setState(() => _basicTapCount++),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.touch_app,
                            color: theme.colorScheme.onPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Basic Tap Bounce ($_basicTapCount)',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Double-tap, long-press, runtime toggle, custom scale & inactive state',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // Multi-gesture + runtime isBounceEnabled + custom scaleFactor
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Multi-Gesture & Runtime Controls',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Supports onTap, onDoubleTap, and onLongPress cleanly.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('isBounceEnabled'),
                    subtitle: Text(
                      _isBounceEnabled
                          ? 'Scale animation active on press'
                          : 'Callbacks still fire without bounce',
                    ),
                    value: _isBounceEnabled,
                    onChanged: (v) => setState(() => _isBounceEnabled = v),
                  ),
                  Text(
                    'Custom scaleFactor: ${_scaleFactor.toStringAsFixed(2)}',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _scaleFactor,
                    min: 0.6,
                    max: 0.98,
                    divisions: 38,
                    label: _scaleFactor.toStringAsFixed(2),
                    onChanged: (v) => setState(() => _scaleFactor = v),
                  ),
                  const SizedBox(height: 8),
                  SBounceable(
                    scaleFactor: _scaleFactor,
                    isBounceEnabled: _isBounceEnabled,
                    curve: Curves.easeOutBack,
                    enableHapticFeedback: true,
                    onTap: () {
                      setState(() => _tapCount++);
                      _recordEvent('Single Tap (#$_tapCount)');
                    },
                    onDoubleTap: () {
                      setState(() => _doubleTapCount++);
                      _recordEvent('Double Tap (#$_doubleTapCount)');
                    },
                    onLongPress: () {
                      setState(() => _longPressCount++);
                      _recordEvent('Long Press (#$_longPressCount)');
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Tap, Double-Tap, or Long-Press',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Last: $_lastEvent',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text('Taps: $_tapCount')),
                      Chip(label: Text('Double: $_doubleTapCount')),
                      Chip(label: Text('Long: $_longPressCount')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Active vs Inactive (null callbacks) comparison
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active vs Inactive (Null Callbacks)',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'When all callbacks are null, SBounceable does not scale '
                    'on pointer down.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SBounceable(
                          scaleFactor: 0.85,
                          onTap: () => _recordEvent('Active card tapped'),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.green.shade400),
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(height: 4),
                                Text(
                                  'Active\n(onTap set)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SBounceable(
                          scaleFactor: 0.85,
                          onTap: null,
                          onDoubleTap: null,
                          onLongPress: null,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.block, color: Colors.grey),
                                SizedBox(height: 4),
                                Text(
                                  'Inactive\n(null callbacks)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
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
