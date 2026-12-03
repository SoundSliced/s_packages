import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SDisabledExampleScreen extends StatefulWidget {
  const SDisabledExampleScreen({super.key});

  @override
  State<SDisabledExampleScreen> createState() => _SDisabledExampleScreenState();
}

class _SDisabledExampleScreenState extends State<SDisabledExampleScreen> {
  bool _basicDisabled = false;
  int _basicClicks = 0;

  bool _advancedDisabled = true;
  double _disabledOpacity = 0.35;
  String _feedbackMessage = 'Tap either card below while disabled to compare.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SDisabled Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Toggle interaction & opacity on any child widget',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Disable Basic Button'),
                    value: _basicDisabled,
                    onChanged: (v) => setState(() => _basicDisabled = v),
                  ),
                  const SizedBox(height: 8),
                  SDisabled(
                    isDisabled: _basicDisabled,
                    child: FilledButton.icon(
                      onPressed: () => setState(() => _basicClicks++),
                      icon: const Icon(Icons.check),
                      label: Text('Click Me (Clicks: $_basicClicks)'),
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
                'Grayscale smooth fade, disabledSemanticLabel & onTappedWhenDisabled',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // Controls for advanced demos
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Advanced Widgets Disabled'),
                    subtitle: const Text(
                      'Toggle to watch smooth opacity + grayscale transition',
                    ),
                    value: _advancedDisabled,
                    onChanged: (v) => setState(() => _advancedDisabled = v),
                  ),
                  Text(
                    'opacityWhenDisabled: ${_disabledOpacity.toStringAsFixed(2)}',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _disabledOpacity,
                    min: 0.1,
                    max: 0.9,
                    divisions: 16,
                    onChanged: (v) => setState(() => _disabledOpacity = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Grayscale smooth opacity fade + disabledSemanticLabel
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grayscale + Semantic Label',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Uses applyGrayscale: true and disabledSemanticLabel for '
                    'screen-reader accessibility.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SDisabled(
                    isDisabled: _advancedDisabled,
                    applyGrayscale: true,
                    opacityWhenDisabled: _disabledOpacity,
                    disabledSemanticLabel:
                        'Premium export card is currently disabled',
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.indigo.shade600,
                            Colors.pink.shade500,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 28,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Vibrant Gradient Card',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Smoothly fades & desaturates when disabled',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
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
          const SizedBox(height: 12),

          // Comparison: onTappedWhenDisabled callback vs null
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'onTappedWhenDisabled: Callback vs Null',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Compare intercepting disabled taps with feedback vs '
                    'silently absorbing taps.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SDisabled(
                          isDisabled: _advancedDisabled,
                          opacityWhenDisabled: _disabledOpacity,
                          onTappedWhenDisabled: (offset) {
                            setState(() {
                              _feedbackMessage = 'Intercepted disabled tap at '
                                  '(${offset.dx.toStringAsFixed(0)}, ${offset.dy.toStringAsFixed(0)})';
                            });
                          },
                          child: InkWell(
                            onTap: () => setState(
                              () => _feedbackMessage = 'Left card active tap!',
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade600,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Column(
                                children: [
                                  Icon(Icons.feedback, color: Colors.white),
                                  SizedBox(height: 6),
                                  Text(
                                    'With Callback',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SDisabled(
                          isDisabled: _advancedDisabled,
                          opacityWhenDisabled: _disabledOpacity,
                          onTappedWhenDisabled: null,
                          child: InkWell(
                            onTap: () => setState(
                              () => _feedbackMessage = 'Right card active tap!',
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple.shade600,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.do_not_touch,
                                    color: Colors.white,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Callback = null',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _feedbackMessage,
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
