import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SGlowExampleScreen extends StatefulWidget {
  const SGlowExampleScreen({super.key});

  @override
  State<SGlowExampleScreen> createState() => _SGlowExampleScreenState();
}

class _SGlowExampleScreenState extends State<SGlowExampleScreen> {
  // Basic toggles
  bool _basicGlow1Enabled = true;
  bool _basicGlow2Enabled = true;

  // Advanced Glow1 controls
  bool _advGlow1Enabled = true;
  bool _advGlow1Repeat = true;
  String _selectedCurveName = 'easeInOut';

  // Advanced Glow2 controls
  bool _advGlow2Animate = true;
  bool _advGlow2Repeat = false;
  double _startInsetFactor = 0.15;
  int _startDelayMs = 400;

  final List<String> _completionLog = <String>[];

  static const Map<String, Curve> _curves = <String, Curve>{
    'easeInOut': Curves.easeInOut,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
    'linear': Curves.linear,
  };

  void _logCompletion(String source) {
    if (!mounted) return;
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    setState(() {
      _completionLog.insert(0, '[$ts] $source completed');
      if (_completionLog.length > 6) {
        _completionLog.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SGlow Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Glow1 breathing aura & Glow2 expanding ripple',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Glow1(
                            isEnabled: _basicGlow1Enabled,
                            color: theme.colorScheme.primary,
                            opacity: 0.5,
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.star,
                                color: theme.colorScheme.onPrimary,
                                size: 36,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text('Glow1'),
                        ],
                      ),
                      Column(
                        children: [
                          Glow2(
                            animate: _basicGlow2Enabled,
                            glowCount: 2,
                            glowColor: theme.colorScheme.secondary
                                .withValues(alpha: 0.45),
                            glowShape: BoxShape.circle,
                            duration: const Duration(milliseconds: 2200),
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.favorite,
                                color: theme.colorScheme.onSecondary,
                                size: 34,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text('Glow2'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enable Basic Glow1'),
                    value: _basicGlow1Enabled,
                    onChanged: (v) => setState(() => _basicGlow1Enabled = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enable Basic Glow2'),
                    value: _basicGlow2Enabled,
                    onChanged: (v) => setState(() => _basicGlow2Enabled = v),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Glow1 curve & repeat toggle, Glow2 startInsetFactor, startDelay & completion log',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // Advanced Glow1: custom animationCurve & repeatAnimation toggle
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Glow1: Custom Curve & Repeat Toggle',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Glow1(
                      isEnabled: _advGlow1Enabled,
                      repeatAnimation: _advGlow1Repeat,
                      animationCurve: _curves[_selectedCurveName]!,
                      animationDuration: const Duration(milliseconds: 1200),
                      opacity: 0.6,
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.tertiary,
                        ],
                      ),
                      onAnimationComplete: () => _logCompletion(
                        'Glow1 ($_selectedCurveName, repeat=$_advGlow1Repeat)',
                      ),
                      child: Container(
                        width: 140,
                        height: 60,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            _selectedCurveName,
                            style: TextStyle(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: _curves.keys.map((name) {
                      return ChoiceChip(
                        label: Text(name),
                        selected: _selectedCurveName == name,
                        onSelected: (_) =>
                            setState(() => _selectedCurveName = name),
                      );
                    }).toList(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('repeatAnimation'),
                    subtitle: const Text(
                      'Turn off to run a single cycle and log completion',
                    ),
                    value: _advGlow1Repeat,
                    onChanged: (v) => setState(() => _advGlow1Repeat = v),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonal(
                      onPressed: () {
                        setState(() => _advGlow1Enabled = false);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            setState(() => _advGlow1Enabled = true);
                          }
                        });
                      },
                      child: const Text('Replay Glow1'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Advanced Glow2: startInsetFactor slider, startDelay, non-repeating onAnimationComplete
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Glow2: startInsetFactor, startDelay & One-Shot',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Glow2(
                      animate: _advGlow2Animate,
                      repeat: _advGlow2Repeat,
                      glowCount: 3,
                      glowShape: BoxShape.rectangle,
                      glowBorderRadius: BorderRadius.circular(16),
                      glowColor: Colors.teal.withValues(alpha: 0.45),
                      startInsetFactor: _startInsetFactor,
                      startDelay: Duration(milliseconds: _startDelayMs),
                      duration: const Duration(milliseconds: 1600),
                      onAnimationComplete: () => _logCompletion(
                        'Glow2 (inset=${_startInsetFactor.toStringAsFixed(2)}, '
                        'delay=${_startDelayMs}ms)',
                      ),
                      child: Container(
                        width: 150,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.teal,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            'Ripple Target',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'startInsetFactor: ${_startInsetFactor.toStringAsFixed(2)}',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _startInsetFactor,
                    min: 0.0,
                    max: 0.8,
                    divisions: 16,
                    onChanged: (v) => setState(() => _startInsetFactor = v),
                  ),
                  Text(
                    'startDelay: ${_startDelayMs}ms',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _startDelayMs.toDouble(),
                    min: 0,
                    max: 1500,
                    divisions: 15,
                    onChanged: (v) => setState(() => _startDelayMs = v.round()),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Repeat Glow2'),
                    subtitle: const Text(
                      'Off = single non-repeating cycle (logs onAnimationComplete)',
                    ),
                    value: _advGlow2Repeat,
                    onChanged: (v) => setState(() => _advGlow2Repeat = v),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        setState(() => _advGlow2Animate = false);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            setState(() => _advGlow2Animate = true);
                          }
                        });
                      },
                      icon: const Icon(Icons.replay),
                      label: const Text('Trigger with Delay'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // onAnimationComplete log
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
                        'onAnimationComplete Log',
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
                      'Waiting for a glow cycle to complete...',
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
