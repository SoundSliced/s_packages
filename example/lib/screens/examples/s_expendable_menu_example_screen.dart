import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SExpendableMenuExampleScreen extends StatefulWidget {
  const SExpendableMenuExampleScreen({super.key});

  @override
  State<SExpendableMenuExampleScreen> createState() =>
      _SExpendableMenuExampleScreenState();
}

class _SExpendableMenuExampleScreenState
    extends State<SExpendableMenuExampleScreen> {
  String _lastTapped = 'None';
  bool _basicExpanded = false;
  bool _advancedExpanded = false;
  bool _verticalExpanded = false;

  bool _useCustomColors = false;
  ExpandDirection _horizontalDirection = ExpandDirection.left;
  ExpandDirection _verticalDirection = ExpandDirection.down;

  String _selectedCurveName = 'easeOutCubic';
  int _durationMs = 400;

  static const Map<String, Curve> _curves = {
    'easeOutCubic': Curves.easeOutCubic,
    'easeOutBack': Curves.easeOutBack,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  Curve get _currentCurve => _curves[_selectedCurveName] ?? Curves.easeOutCubic;

  List<SExpandableItem> _buildItems(String source) => [
        SExpandableItem(
          icon: Icons.home,
          tooltip: 'Home',
          onTap: (_) => setState(() => _lastTapped = '$source -> Home'),
        ),
        SExpandableItem(
          icon: Icons.search,
          tooltip: 'Search',
          onTap: (_) => setState(() => _lastTapped = '$source -> Search'),
        ),
        SExpandableItem(
          icon: Icons.favorite,
          tooltip: 'Favorite',
          onTap: (_) => setState(() => _lastTapped = '$source -> Favorite'),
        ),
        SExpandableItem(
          icon: Icons.settings,
          tooltip: 'Settings (Disabled)',
          disabled: true,
          onTap: (_) => setState(() => _lastTapped = '$source -> Settings'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = _useCustomColors
        ? Colors.teal.shade700
        : colorScheme.secondaryContainer;
    final iconColor =
        _useCustomColors ? Colors.white : colorScheme.onSecondaryContainer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SExpandableMenu Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live State Summary
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Last Tapped: $_lastTapped',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _StatusPill(label: 'Basic', expanded: _basicExpanded),
                    _StatusPill(
                      label: 'Horizontal',
                      expanded: _advancedExpanded,
                    ),
                    _StatusPill(label: 'Vertical', expanded: _verticalExpanded),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ===================== BASIC USES =====================
          const _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Default pill expandable menu with live toggle state',
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                height: 110,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SExpandableMenu(
                    items: _buildItems('Basic'),
                    width: 56,
                    height: 56,
                    expandDirection: ExpandDirection.auto,
                    onExpansionChanged: (expanded) {
                      setState(() => _basicExpanded = expanded);
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ===================== ADVANCED USES =====================
          const _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Custom animationCurve & animationDuration switcher, horizontal & vertical items, custom colors',
          ),
          const SizedBox(height: 12),

          // Controls Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Animation Curve',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _curves.keys.map((name) {
                      return ChoiceChip(
                        label: Text(name),
                        selected: _selectedCurveName == name,
                        onSelected: (_) =>
                            setState(() => _selectedCurveName = name),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Animation Duration',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [200, 400, 800].map((ms) {
                      return ChoiceChip(
                        label: Text('${ms}ms'),
                        selected: _durationMs == ms,
                        onSelected: (_) => setState(() => _durationMs = ms),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Custom Teal Colors'),
                    subtitle: const Text(
                      'Applies custom backgroundColor, iconColor & itemContainerColor',
                    ),
                    value: _useCustomColors,
                    onChanged: (v) => setState(() => _useCustomColors = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Horizontal Expandable Menu
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '1. Horizontal Expansion (Left / Right / Auto)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ExpandDirection>(
                    segments: const [
                      ButtonSegment(
                        value: ExpandDirection.left,
                        label: Text('Left'),
                        icon: Icon(Icons.keyboard_arrow_left),
                      ),
                      ButtonSegment(
                        value: ExpandDirection.right,
                        label: Text('Right'),
                        icon: Icon(Icons.keyboard_arrow_right),
                      ),
                      ButtonSegment(
                        value: ExpandDirection.auto,
                        label: Text('Auto'),
                        icon: Icon(Icons.auto_fix_high),
                      ),
                    ],
                    selected: {_horizontalDirection},
                    onSelectionChanged: (s) =>
                        setState(() => _horizontalDirection = s.first),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 110,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Align(
                      alignment: _horizontalDirection == ExpandDirection.right
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: SExpandableMenu(
                        items: _buildItems('Horizontal'),
                        width: 56,
                        height: 56,
                        backgroundColor: backgroundColor,
                        iconColor: iconColor,
                        itemContainerColor: _useCustomColors
                            ? Colors.teal.shade900.withValues(alpha: 0.45)
                            : null,
                        animationCurve: _currentCurve,
                        animationDuration: Duration(milliseconds: _durationMs),
                        expandDirection: _horizontalDirection,
                        onExpansionChanged: (expanded) {
                          setState(() => _advancedExpanded = expanded);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Vertical Expandable Menu
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '2. Vertical Expansion (Up / Down)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ExpandDirection>(
                    segments: const [
                      ButtonSegment(
                        value: ExpandDirection.down,
                        label: Text('Down'),
                        icon: Icon(Icons.keyboard_arrow_down),
                      ),
                      ButtonSegment(
                        value: ExpandDirection.up,
                        label: Text('Up'),
                        icon: Icon(Icons.keyboard_arrow_up),
                      ),
                    ],
                    selected: {_verticalDirection},
                    onSelectionChanged: (s) =>
                        setState(() => _verticalDirection = s.first),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 320,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Align(
                      alignment: _verticalDirection == ExpandDirection.down
                          ? Alignment.topCenter
                          : Alignment.bottomCenter,
                      child: SExpandableMenu(
                        items: _buildItems('Vertical'),
                        width: 56,
                        height: 56,
                        backgroundColor: backgroundColor,
                        iconColor: iconColor,
                        itemContainerColor: _useCustomColors
                            ? Colors.teal.shade900.withValues(alpha: 0.45)
                            : null,
                        animationCurve: _currentCurve,
                        animationDuration: Duration(milliseconds: _durationMs),
                        expandDirection: _verticalDirection,
                        onExpansionChanged: (expanded) {
                          setState(() => _verticalExpanded = expanded);
                        },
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
}

class _StatusPill extends StatelessWidget {
  final String label;
  final bool expanded;

  const _StatusPill({required this.label, required this.expanded});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: expanded
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.grey.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: expanded ? Colors.green : Colors.grey.shade400,
        ),
      ),
      child: Text(
        '$label: ${expanded ? "Expanded" : "Collapsed"}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: expanded ? Colors.green.shade800 : Colors.grey.shade700,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
