import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SAnimatedTabsExampleScreen extends StatefulWidget {
  const SAnimatedTabsExampleScreen({super.key});

  @override
  State<SAnimatedTabsExampleScreen> createState() =>
      _SAnimatedTabsExampleScreenState();
}

class _SAnimatedTabsExampleScreenState
    extends State<SAnimatedTabsExampleScreen> {
  int _basicIndex = 0;

  int _outlineIndex = 0;
  final List<String> _dynamicTabs = <String>['Alpha', 'Beta', 'Gamma'];
  int _dynamicIndex = 2;
  int _nextTabNumber = 4;

  double _tabPadding = 8.0;
  int _paddedIndex = 0;

  void _addTab() {
    if (_dynamicTabs.length >= 5) return;
    setState(() {
      _dynamicTabs.add('Tab $_nextTabNumber');
      _nextTabNumber++;
    });
  }

  void _removeLastTab() {
    if (_dynamicTabs.length <= 1) return;
    setState(() {
      _dynamicTabs.removeLast();
      if (_dynamicIndex >= _dynamicTabs.length) {
        _dynamicIndex = _dynamicTabs.length - 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const basicTitles = ['Home', 'Profile', 'Settings'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAnimatedTabs Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Animated tab bar with icons and badges',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SAnimatedTabs(
                    tabTitles: basicTitles,
                    tabIcons: const [
                      Icons.home,
                      Icons.person,
                      Icons.settings,
                    ],
                    tabBadges: const ['3', null, '!'],
                    onTabSelected: (index) =>
                        setState(() => _basicIndex = index),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Selected: ${basicTitles[_basicIndex]} (index $_basicIndex)',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Custom activeTextStyle, TabColorScheme.outline, dynamic add/remove & custom padding',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // Custom activeTextStyle & TabColorScheme.outline + custom colors
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TabColorScheme.outline & Custom activeTextStyle',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Overrides activeTextStyle with custom color/weight while '
                    'using TabColorScheme.outline.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SAnimatedTabs(
                    tabTitles: const ['Overview', 'Metrics', 'Logs'],
                    colorScheme: TabColorScheme.outline,
                    animationStyle: TabAnimationStyle.bouncy,
                    activeTextStyle: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                    inactiveTextStyle: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                    height: 46,
                    borderRadius: 12,
                    onTabSelected: (i) => setState(() => _outlineIndex = i),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Active index: $_outlineIndex',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Dynamic add/remove tabs (verifying index clamping)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dynamic Add / Remove Tabs (Index Clamping)',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select the last tab and tap Remove to verify safe '
                    'selected-index clamping in didUpdateWidget.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SAnimatedTabs(
                    tabTitles: _dynamicTabs,
                    initialIndex: _dynamicIndex,
                    backgroundColor: Colors.teal.shade50,
                    activeColor: Colors.teal.shade600,
                    activeTextStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    onTabSelected: (i) => setState(() => _dynamicIndex = i),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tabs: ${_dynamicTabs.length} | Active: $_dynamicIndex',
                        style: theme.textTheme.bodySmall,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton.icon(
                            onPressed:
                                _dynamicTabs.length > 1 ? _removeLastTab : null,
                            icon: const Icon(Icons.remove, size: 16),
                            label: const Text('Remove'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonalIcon(
                            onPressed: _dynamicTabs.length < 5 ? _addTab : null,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Custom padding alignment
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom Padding Alignment',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Indicator stays aligned with tab labels across custom '
                    'EdgeInsets padding values.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Padding: ${_tabPadding.toStringAsFixed(0)}px',
                    style: theme.textTheme.labelMedium,
                  ),
                  Slider(
                    value: _tabPadding,
                    min: 2,
                    max: 14,
                    divisions: 6,
                    onChanged: (v) => setState(() => _tabPadding = v),
                  ),
                  SAnimatedTabs(
                    tabTitles: const ['Day', 'Week', 'Month'],
                    padding: EdgeInsets.all(_tabPadding),
                    height: 52,
                    borderRadius: 14,
                    backgroundColor: Colors.deepPurple.shade50,
                    activeColor: Colors.deepPurple,
                    animationStyle: TabAnimationStyle.snappy,
                    onTabSelected: (i) => setState(() => _paddedIndex = i),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selected period: ${const [
                      'Day',
                      'Week',
                      'Month'
                    ][_paddedIndex]}',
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
