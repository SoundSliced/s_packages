import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SToggleExampleScreen extends StatefulWidget {
  const SToggleExampleScreen({super.key});

  @override
  State<SToggleExampleScreen> createState() => _SToggleExampleScreenState();
}

class _SToggleExampleScreenState extends State<SToggleExampleScreen> {
  // Basic states
  bool _basicControlled = false;
  bool _uncontrolledLastReported = false;

  // Advanced states
  bool _dragToggle = false;
  double _dragSensitivity = 0.85;
  double _dragSmoothing = 0.1;

  bool _midAnimValue = false;
  bool _styledCompact = true;
  bool _styledLarge = false;

  final List<String> _eventLog = <String>[];

  void _log(String message) {
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    setState(() {
      _eventLog.insert(0, '[$ts] $message');
      if (_eventLog.length > 8) {
        _eventLog.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SToggle Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Controlled & uncontrolled SToggle switches',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          // 1. Controlled SToggle
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Controlled Toggle',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'State owned by parent: ${_basicControlled ? "ON" : "OFF"}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  SToggle(
                    value: _basicControlled,
                    onChange: (value) {
                      setState(() => _basicControlled = value);
                      _log('Controlled -> ${value ? "ON" : "OFF"}');
                    },
                    onColor: theme.colorScheme.primary,
                    offColor: theme.colorScheme.outline,
                    borderColor: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. Uncontrolled SToggle (internal state, parent only listens)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Uncontrolled Toggle',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Initial value = false; last callback: '
                          '${_uncontrolledLastReported ? "ON" : "OFF"}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  SToggle(
                    onColor: Colors.teal,
                    offColor: Colors.blueGrey,
                    onChange: (value) {
                      setState(() => _uncontrolledLastReported = value);
                      _log('Uncontrolled -> ${value ? "ON" : "OFF"}');
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Drag-to-toggle, mid-animation flips, custom sizes & styling',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // 3. Drag-to-toggle with sensitivity & smoothing
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Drag-to-Toggle Physics',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Drag horizontally across the toggle to scrub between states.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: SToggle(
                      value: _dragToggle,
                      size: 96,
                      onColor: Colors.indigo,
                      offColor: Colors.grey.shade700,
                      dragSensitivity: _dragSensitivity,
                      dragSmoothing: _dragSmoothing,
                      backgroundOpacity: 0.2,
                      borderWidth: 1.5,
                      littleShadowBlurSigma: 8,
                      onChange: (value) {
                        setState(() => _dragToggle = value);
                        _log('Drag toggle -> ${value ? "ON" : "OFF"}');
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Drag Sensitivity: ${_dragSensitivity.toStringAsFixed(2)}',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _dragSensitivity,
                    min: 0.2,
                    max: 1.0,
                    divisions: 16,
                    onChanged: (v) => setState(() => _dragSensitivity = v),
                  ),
                  Text(
                    'Drag Smoothing: ${_dragSmoothing.toStringAsFixed(2)}',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _dragSmoothing,
                    min: 0.0,
                    max: 0.9,
                    divisions: 18,
                    onChanged: (v) => setState(() => _dragSmoothing = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 4. Programmatic value toggle mid-animation
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Programmatic Toggle Mid-Animation',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Uses a slow 1200ms duration. Tap the button rapidly to '
                    'flip `value` programmatically while animating.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SToggle(
                        value: _midAnimValue,
                        size: 84,
                        animationDuration: const Duration(milliseconds: 1200),
                        onColor: Colors.deepPurple,
                        offColor: Colors.orange.shade700,
                        onChange: (value) {
                          setState(() => _midAnimValue = value);
                          _log('Mid-anim user -> ${value ? "ON" : "OFF"}');
                        },
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          setState(() => _midAnimValue = !_midAnimValue);
                          _log(
                            'Programmatic flip -> ${_midAnimValue ? "ON" : "OFF"}',
                          );
                        },
                        icon: const Icon(Icons.sync),
                        label: const Text('Flip Value'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 5. Custom sizes, colors & contextual icons
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom Sizes, Colors & Contextual Icons',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _styledCompact ? Icons.dark_mode : Icons.light_mode,
                            color: _styledCompact
                                ? Colors.amber.shade700
                                : Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _styledCompact
                                ? 'Dark Theme (48px)'
                                : 'Light (48px)',
                          ),
                        ],
                      ),
                      SToggle(
                        value: _styledCompact,
                        size: 48,
                        onColor: Colors.indigo.shade700,
                        offColor: Colors.amber.shade700,
                        littleBorderWidth: 1.5,
                        littleBorderColor: Colors.white,
                        onChange: (v) {
                          setState(() => _styledCompact = v);
                          _log('Theme toggle -> ${v ? "Dark" : "Light"}');
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _styledLarge
                                ? Icons.notifications_active
                                : Icons.notifications_off_outlined,
                            color: _styledLarge ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _styledLarge ? 'Alerts ON (92px)' : 'Alerts OFF',
                          ),
                        ],
                      ),
                      SToggle(
                        value: _styledLarge,
                        size: 92,
                        onColor: Colors.green.shade600,
                        offColor: Colors.red.shade600,
                        borderWidth: 2,
                        borderColor: _styledLarge
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                        onChange: (v) {
                          setState(() => _styledLarge = v);
                          _log('Alerts -> ${v ? "ON" : "OFF"}');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 6. Live State Log
          Card(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Live State Log',
                        style: theme.textTheme.titleMedium,
                      ),
                      if (_eventLog.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(_eventLog.clear),
                          child: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_eventLog.isEmpty)
                    Text(
                      'Interact with any toggle above to record events.',
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    ..._eventLog.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          entry,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                          ),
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
