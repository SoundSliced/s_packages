import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class IndexscrollListviewBuilderExampleScreen extends StatefulWidget {
  const IndexscrollListviewBuilderExampleScreen({super.key});

  @override
  State<IndexscrollListviewBuilderExampleScreen> createState() =>
      _IndexscrollListviewBuilderExampleScreenState();
}

class _IndexscrollListviewBuilderExampleScreenState
    extends State<IndexscrollListviewBuilderExampleScreen> {
  // Basic section state
  int _basicItemCount = 30;
  int? _basicScrollToIndex;
  int? _basicLastReached;

  // Advanced section state
  late final IndexedScrollController _controllerA;
  late final IndexedScrollController _controllerB;
  bool _useControllerA = true;
  late List<_DemoRow> _advancedItems;
  int _nextId = 100;
  int? _advancedLastReached;
  int _resetGeneration = 1;

  IndexedScrollController get _activeController =>
      _useControllerA ? _controllerA : _controllerB;

  @override
  void initState() {
    super.initState();
    _controllerA = IndexedScrollController();
    _controllerB = IndexedScrollController();
    _advancedItems = List.generate(
      24,
      (i) => _DemoRow(id: i + 1, label: 'Item #${i + 1}'),
    );
  }

  @override
  void dispose() {
    _controllerA.dispose();
    _controllerB.dispose();
    super.dispose();
  }

  void _prependItem() {
    setState(() {
      _nextId++;
      _advancedItems = [
        _DemoRow(id: _nextId, label: 'New Top #$_nextId'),
        ..._advancedItems,
      ];
    });
  }

  void _appendItem() {
    setState(() {
      _nextId++;
      _advancedItems = [
        ..._advancedItems,
        _DemoRow(id: _nextId, label: 'Appended #$_nextId'),
      ];
    });
  }

  void _removeFirstThree() {
    if (_advancedItems.isEmpty) return;
    setState(() {
      final drop = _advancedItems.length < 3 ? _advancedItems.length : 3;
      _advancedItems = _advancedItems.sublist(drop);
    });
  }

  void _rapidStructuralReset() {
    setState(() {
      _resetGeneration++;
      final count = (_resetGeneration % 2 == 0) ? 18 : 30;
      _advancedItems = List.generate(
        count,
        (i) {
          _nextId++;
          return _DemoRow(
            id: _nextId,
            label: 'Gen $_resetGeneration · Row ${i + 1}',
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('IndexScrollListViewBuilder'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _IndexScrollHeader(
            title: 'Basic Uses',
            subtitle:
                'Declarative indexToScrollTo jumping with onScrolledTo confirmation.',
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
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.tonal(
                        onPressed: () =>
                            setState(() => _basicScrollToIndex = 0),
                        child: const Text('Top (0)'),
                      ),
                      FilledButton.tonal(
                        onPressed: () => setState(
                          () => _basicScrollToIndex = _basicItemCount ~/ 2,
                        ),
                        child: Text('Mid (${_basicItemCount ~/ 2})'),
                      ),
                      FilledButton.tonal(
                        onPressed: () => setState(
                          () => _basicScrollToIndex = _basicItemCount - 1,
                        ),
                        child: Text('End (${_basicItemCount - 1})'),
                      ),
                      Chip(
                        label: Text(
                          'Reached: ${_basicLastReached ?? '-'}',
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _basicItemCount.toDouble(),
                    min: 10,
                    max: 60,
                    divisions: 10,
                    label: '$_basicItemCount items',
                    onChanged: (v) =>
                        setState(() => _basicItemCount = v.round()),
                  ),
                  Container(
                    height: 210,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IndexScrollListViewBuilder(
                      itemCount: _basicItemCount,
                      indexToScrollTo: _basicScrollToIndex,
                      showScrollbar: true,
                      onScrolledTo: (index) {
                        if (!mounted) return;
                        setState(() {
                          _basicLastReached = index;
                          if (_basicScrollToIndex != null) {
                            _basicScrollToIndex = null;
                          }
                        });
                      },
                      itemBuilder: (context, index) {
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: colorScheme.primary,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                          ),
                          title: Text('Basic Item ${index + 1}'),
                          trailing: Text('idx $index'),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _IndexScrollHeader(
            title: 'Advanced Uses',
            subtitle:
                'Programmatic scrollToIndex, diff-animated add/remove with itemKeyBuilder, rapid structural reset, and runtime controller swap.',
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
                      FilledButton(
                        onPressed: () {
                          if (_advancedItems.isEmpty) return;
                          _activeController.scrollToIndex(
                            0,
                            itemCount: _advancedItems.length,
                          );
                        },
                        child: const Text('scrollTo(0)'),
                      ),
                      FilledButton(
                        onPressed: () {
                          if (_advancedItems.isEmpty) return;
                          final target = _advancedItems.length ~/ 2;
                          _activeController.scrollToIndex(
                            target,
                            alignmentOverride: 0.4,
                            itemCount: _advancedItems.length,
                          );
                        },
                        child: const Text('scrollTo(mid)'),
                      ),
                      FilledButton(
                        onPressed: () {
                          if (_advancedItems.isEmpty) return;
                          _activeController.scrollToIndex(
                            _advancedItems.length - 1,
                            itemCount: _advancedItems.length,
                          );
                        },
                        child: const Text('scrollTo(last)'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: _prependItem,
                        icon: const Icon(Icons.vertical_align_top, size: 16),
                        label: const Text('Prepend'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _appendItem,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Append'),
                      ),
                      OutlinedButton.icon(
                        onPressed:
                            _advancedItems.isEmpty ? null : _removeFirstThree,
                        icon: const Icon(Icons.remove_circle_outline, size: 16),
                        label: const Text('Remove 3'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _rapidStructuralReset,
                        icon: const Icon(Icons.shuffle, size: 16),
                        label: const Text('Rapid Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      'External Controller: ${_useControllerA ? 'Controller A' : 'Controller B'}',
                    ),
                    subtitle: Text(
                      'Items: ${_advancedItems.length} · Last reached: ${_advancedLastReached ?? '-'}',
                    ),
                    value: _useControllerA,
                    onChanged: (v) => setState(() => _useControllerA = v),
                  ),
                  Container(
                    height: 240,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IndexScrollListViewBuilder(
                      controller: _activeController,
                      itemCount: _advancedItems.length,
                      enableRowAnimations: true,
                      staggerRowRemovals: true,
                      itemKeyBuilder: (index) =>
                          ValueKey(_advancedItems[index].id),
                      showScrollbar: true,
                      onScrolledTo: (index) {
                        if (!mounted) return;
                        setState(() => _advancedLastReached = index);
                      },
                      itemBuilder: (context, index) {
                        final row = _advancedItems[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 14,
                              backgroundColor: colorScheme.secondaryContainer,
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                            title: Text(row.label),
                            subtitle: Text('Key id: ${row.id}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                setState(() {
                                  _advancedItems = List<_DemoRow>.from(
                                    _advancedItems,
                                  )..removeAt(index);
                                });
                              },
                            ),
                          ),
                        );
                      },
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

class _DemoRow {
  const _DemoRow({required this.id, required this.label});

  final int id;
  final String label;
}

class _IndexScrollHeader extends StatelessWidget {
  const _IndexScrollHeader({required this.title, required this.subtitle});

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
