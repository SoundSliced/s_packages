import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SGridviewExampleScreen extends StatefulWidget {
  const SGridviewExampleScreen({super.key});

  @override
  State<SGridviewExampleScreen> createState() => _SGridviewExampleScreenState();
}

class _SGridviewExampleScreenState extends State<SGridviewExampleScreen> {
  // Basic grid state
  int _basicCrossAxisCount = 3;
  Axis _basicDirection = Axis.vertical;
  bool _basicShowIndicators = true;
  bool _basicShowEmpty = false;

  // Advanced grid state
  final IndexedScrollController _advancedController = IndexedScrollController();
  int _advancedItemCount = 36;
  int _advancedAutoScrollIndex = 18;
  int _advancedMountKey = 0;

  @override
  void dispose() {
    _advancedController.dispose();
    super.dispose();
  }

  List<Widget> _buildTiles(BuildContext context, int count, {int? highlight}) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return List.generate(count, (i) {
      final isHighlighted = highlight == i;
      return Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          color: Colors.primaries[i % Colors.primaries.length],
          borderRadius: BorderRadius.circular(8),
          border:
              isHighlighted ? Border.all(color: Colors.black, width: 3) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          '#${i + 1}',
          style: TextStyle(
            color: onPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final basicTiles = _buildTiles(context, 24);
    final advancedTiles = _buildTiles(
      context,
      _advancedItemCount,
      highlight: _advancedAutoScrollIndex,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('SGridView Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _GridSectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Responsive grid with configurable columns/rows, vertical or horizontal axis, scroll indicators, and empty state.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonal(
                        onPressed: () => setState(() {
                          _basicCrossAxisCount = (_basicCrossAxisCount % 4) + 1;
                        }),
                        child: Text(
                          '${_basicDirection == Axis.vertical ? 'Cols' : 'Rows'}: $_basicCrossAxisCount',
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () => setState(() {
                          _basicDirection = _basicDirection == Axis.vertical
                              ? Axis.horizontal
                              : Axis.vertical;
                        }),
                        child: Text(
                          _basicDirection == Axis.vertical
                              ? 'Axis: Vertical'
                              : 'Axis: Horizontal',
                        ),
                      ),
                      FilterChip(
                        label: const Text('Indicators'),
                        selected: _basicShowIndicators,
                        onSelected: (v) =>
                            setState(() => _basicShowIndicators = v),
                      ),
                      FilterChip(
                        label: const Text('Empty'),
                        selected: _basicShowEmpty,
                        onSelected: (v) => setState(() => _basicShowEmpty = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 210,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SGridView(
                      crossAxisItemCount: _basicCrossAxisCount,
                      mainAxisDirection: _basicDirection,
                      itemPadding: const EdgeInsets.all(4),
                      showScrollIndicators: _basicShowIndicators,
                      indicatorColor: Colors.amber,
                      emptyStateWidget: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.inbox, size: 40, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('No items to display'),
                          ],
                        ),
                      ),
                      children: _basicShowEmpty ? const [] : basicTiles,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _GridSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Initial autoScrollToIndex on mount, runtime autoScrollToIndex jump buttons, and dynamic item count updates.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Target autoScrollToIndex: $_advancedAutoScrollIndex (Tile #${_advancedAutoScrollIndex + 1}) · Total items: $_advancedItemCount',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        onPressed: _advancedItemCount == 0
                            ? null
                            : () =>
                                setState(() => _advancedAutoScrollIndex = 0),
                        child: const Text('Jump #1'),
                      ),
                      FilledButton(
                        onPressed: _advancedItemCount == 0
                            ? null
                            : () => setState(
                                  () => _advancedAutoScrollIndex =
                                      (_advancedItemCount ~/ 2)
                                          .clamp(0, _advancedItemCount - 1),
                                ),
                        child: const Text('Jump Mid'),
                      ),
                      FilledButton(
                        onPressed: _advancedItemCount == 0
                            ? null
                            : () => setState(
                                  () => _advancedAutoScrollIndex =
                                      _advancedItemCount - 1,
                                ),
                        child: const Text('Jump Last'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _advancedMountKey++;
                          _advancedAutoScrollIndex =
                              (_advancedItemCount > 18) ? 18 : 0;
                        }),
                        icon: const Icon(Icons.restart_alt, size: 16),
                        label: const Text('Remount @ #19'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            setState(() => _advancedItemCount += 6),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('+6 Items'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _advancedItemCount > 0
                            ? () => setState(() {
                                  _advancedItemCount =
                                      (_advancedItemCount - 6).clamp(0, 120);
                                  if (_advancedItemCount > 0 &&
                                      _advancedAutoScrollIndex >=
                                          _advancedItemCount) {
                                    _advancedAutoScrollIndex =
                                        _advancedItemCount - 1;
                                  }
                                })
                            : null,
                        icon: const Icon(Icons.remove, size: 16),
                        label: const Text('-6 Items'),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _advancedItemCount = 36;
                          _advancedAutoScrollIndex = 18;
                        }),
                        child: const Text('Reset 36'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 240,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SGridView(
                      key: ValueKey('advanced_grid_$_advancedMountKey'),
                      controller: _advancedController,
                      crossAxisItemCount: 3,
                      itemPadding: const EdgeInsets.all(4),
                      autoScrollToIndex: _advancedItemCount > 0
                          ? _advancedAutoScrollIndex
                          : null,
                      showScrollIndicators: true,
                      indicatorColor: colorScheme.primary,
                      emptyStateWidget: const Center(
                        child: Text('Grid is empty — tap "+6 Items"'),
                      ),
                      children: advancedTiles,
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

class _GridSectionHeader extends StatelessWidget {
  const _GridSectionHeader({required this.title, required this.subtitle});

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
