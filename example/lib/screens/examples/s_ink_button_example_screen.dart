import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SInkButtonExampleScreen extends StatefulWidget {
  const SInkButtonExampleScreen({super.key});

  @override
  State<SInkButtonExampleScreen> createState() =>
      _SInkButtonExampleScreenState();
}

class _SInkButtonExampleScreenState extends State<SInkButtonExampleScreen> {
  int _basicTapCount = 0;
  int _doubleTapCount = 0;
  int _longPressCount = 0;
  bool _isActive = true;
  double _scaleFactor = 0.94;
  Color _splashColor = Colors.purple;
  String _lastAction = 'None';

  void _record(String message) {
    setState(() => _lastAction = message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SInkButton Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Material-style ink splash radiating from tap point',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SInkButton(
                    color: theme.colorScheme.primary,
                    hoverColor:
                        theme.colorScheme.primary.withValues(alpha: 0.12),
                    splashDuration: const Duration(milliseconds: 400),
                    hoverAndSplashBorderRadius: BorderRadius.circular(10),
                    onTap: (pos) {
                      setState(() => _basicTapCount++);
                      _record(
                        'Basic tap #$_basicTapCount at '
                        '(${pos.dx.toStringAsFixed(0)}, ${pos.dy.toStringAsFixed(0)})',
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          'Tap for Ink Splash ($_basicTapCount)',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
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
                'Double-tap, long-press, runtime isActive reset & custom splash',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // Double-tap & Long-press (verifying no stuck-pressed state)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Double-Tap & Long-Press',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Double-tap repeatedly to verify clean scale release '
                    '(no stuck-pressed state), or press and hold.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SInkButton(
                        color: Colors.red,
                        scaleFactor: 0.92,
                        isCircleButton: true,
                        enableHapticFeedback: true,
                        hapticFeedbackType: HapticFeedbackType.mediumImpact,
                        onTap: (_) => _record('Circle single tap'),
                        onDoubleTap: (_) {
                          setState(() => _doubleTapCount++);
                          _record('Circle double-tap #$_doubleTapCount');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite,
                            color: theme.colorScheme.onSecondary,
                            size: 28,
                          ),
                        ),
                      ),
                      SInkButton(
                        color: Colors.green,
                        scaleFactor: 0.94,
                        hoverAndSplashBorderRadius: BorderRadius.circular(12),
                        onTap: (_) => _record('Long-press card tapped'),
                        onLongPressStart: (_) {
                          setState(() => _longPressCount++);
                          _record('Long press started (#$_longPressCount)');
                        },
                        onLongPressEnd: (_) => _record('Long press ended'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.touch_app, color: Colors.green),
                              SizedBox(width: 8),
                              Text(
                                'Press & Hold',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Runtime isActive toggle + custom splash colors & scale factor
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Runtime isActive & Custom Splash / Scale',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Toggling isActive to false cleanly resets hover & press state.',
                    style: theme.textTheme.bodySmall,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('isActive'),
                    subtitle: Text(
                      _isActive
                          ? 'Interactive'
                          : 'Disabled (hover/press reset)',
                    ),
                    value: _isActive,
                    onChanged: (v) {
                      setState(() => _isActive = v);
                      _record('isActive -> $v');
                    },
                  ),
                  Text(
                    'Scale Factor: ${_scaleFactor.toStringAsFixed(2)}',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _scaleFactor,
                    min: 0.85,
                    max: 1.0,
                    divisions: 15,
                    onChanged: (v) => setState(() => _scaleFactor = v),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final entry in <String, Color>{
                        'Purple': Colors.purple,
                        'Teal': Colors.teal,
                        'Orange': Colors.deepOrange,
                      }.entries)
                        ChoiceChip(
                          label: Text(entry.key),
                          selected: _splashColor == entry.value,
                          onSelected: (_) =>
                              setState(() => _splashColor = entry.value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SInkButton(
                    isActive: _isActive,
                    color: _splashColor,
                    hoverColor: _splashColor.withValues(alpha: 0.15),
                    scaleFactor: _scaleFactor,
                    hoverAndSplashBorderRadius: BorderRadius.circular(12),
                    tooltipMessage: 'Custom splash button',
                    onTap: (_) => _record('Custom splash button tapped'),
                    onDoubleTap: (_) =>
                        _record('Custom splash button double-tapped'),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: _isActive
                            ? _splashColor.withValues(alpha: 0.18)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isActive ? _splashColor : Colors.grey,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _isActive ? 'Test Custom Splash' : 'Button Inactive',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _isActive ? _splashColor : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Status card
          Card(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Last Action: $_lastAction'),
                  const SizedBox(height: 4),
                  Text(
                    'Basic taps: $_basicTapCount | Double taps: $_doubleTapCount | Long presses: $_longPressCount',
                    style: theme.textTheme.bodySmall,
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
