import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SDropdownExampleScreen extends StatefulWidget {
  const SDropdownExampleScreen({super.key});

  @override
  State<SDropdownExampleScreen> createState() => _SDropdownExampleScreenState();
}

class _SDropdownExampleScreenState extends State<SDropdownExampleScreen> {
  static const String _initialFruit = 'Banana';

  final List<String> _basicFruits = const [
    'Apple',
    'Banana',
    'Cherry',
    'Durian',
    'Elderberry',
    'Fig',
    'Grape',
  ];

  final List<String> _dynamicItems = [
    'Apple',
    'Apricot',
    'Banana',
    'Blueberry',
    'Cherry',
    'Cranberry',
    'Dragonfruit',
    'Elderberry',
    'Fig',
    'Grape',
    'Kiwi',
    'Mango',
  ];

  String? _basicSelected = _initialFruit;
  String? _advancedSelected = 'Banana';
  String? _overlaySelected = 'Cherry';
  String _searchQuery = '';
  bool _restoreInitialOnClear = false;
  bool _useAccentStyle = false;
  int _addedCounter = 1;

  final TextEditingController _searchController = TextEditingController();
  final SDropdownController _controller = SDropdownController();

  List<String> get _filteredItems {
    if (_searchQuery.trim().isEmpty) return _dynamicItems;
    final q = _searchQuery.toLowerCase();
    return _dynamicItems.where((e) => e.toLowerCase().contains(q)).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openInModal() {
    Modal.show(
      modalType: ModalType.dialog,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: () => StatefulBuilder(
        builder: (modalContext, setModalState) {
          return Container(
            width: 310,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(modalContext).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'SDropdown Inside Modal',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 14),
                SDropdown(
                  items: _basicFruits,
                  selectedItem: _overlaySelected,
                  hintText: 'Choose inside Modal',
                  width: 260,
                  height: 48,
                  overlayWidth: 260,
                  overlayHeight: 180,
                  onChanged: (val) {
                    setModalState(() => _overlaySelected = val);
                    setState(() => _overlaySelected = val);
                  },
                ),
                const SizedBox(height: 12),
                Text('Selected: ${_overlaySelected ?? "None"}'),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Modal.dismissDialog(),
                  child: const Text('Close Modal'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openInPopOverlay() {
    PopOverlay.addPop(
      PopOverlayContent(
        id: 'dropdown_pop_overlay',
        shouldDismissOnBackgroundTap: true,
        dismissBarrierColor: Colors.black.withValues(alpha: 0.4),
        widget: Material(
          color: Colors.transparent,
          child: StatefulBuilder(
            builder: (popContext, setPopState) {
              return Container(
                width: 310,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(popContext).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'SDropdown Inside PopOverlay',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SDropdown(
                      items: _basicFruits,
                      selectedItem: _overlaySelected,
                      hintText: 'Choose inside PopOverlay',
                      width: 260,
                      height: 48,
                      overlayWidth: 260,
                      overlayHeight: 180,
                      onChanged: (val) {
                        setPopState(() => _overlaySelected = val);
                        setState(() => _overlaySelected = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    Text('Selected: ${_overlaySelected ?? "None"}'),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () =>
                          PopOverlay.removePop('dropdown_pop_overlay'),
                      child: const Text('Close PopOverlay'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseDecoration = SDropdownDecoration.defaultFor(context);
    final customDecoration = _useAccentStyle
        ? baseDecoration.copyWith(
            closedFillColor: colorScheme.primaryContainer,
            expandedFillColor: colorScheme.surface,
            closedBorder: Border.all(color: colorScheme.primary, width: 1.5),
            expandedBorder: Border.all(color: colorScheme.primary, width: 2),
            closedBorderRadius: BorderRadius.circular(14),
            expandedBorderRadius: BorderRadius.circular(14),
            headerStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colorScheme.onPrimaryContainer,
            ),
          )
        : baseDecoration.copyWith(
            closedBorderRadius: BorderRadius.circular(10),
            expandedBorderRadius: BorderRadius.circular(10),
          );

    final filtered = _filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SDropdown Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===================== BASIC USES =====================
          const _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Single-select dropdown with default theme-aware styling',
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SDropdown(
                    items: _basicFruits,
                    selectedItem: _basicSelected,
                    hintText: 'Select a fruit',
                    width: 280,
                    height: 50,
                    onChanged: (value) {
                      setState(() => _basicSelected = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Selected: ${_basicSelected ?? "None"}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ===================== ADVANCED USES =====================
          const _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Search/filter, clear button, SDropdownDecoration.copyWith, dynamic items & Modal/PopOverlay',
          ),
          const SizedBox(height: 12),

          // 1. Search/filter + Clear button + Decoration.copyWith + Dynamic items
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '1. Search/Filter, Clear Button, Decoration.copyWith & Dynamic Items',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Filter dropdown items...',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('Accent Decoration (via copyWith)'),
                    value: _useAccentStyle,
                    onChanged: (v) => setState(() => _useAccentStyle = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('Clear Restores Initial ("Banana")'),
                    value: _restoreInitialOnClear,
                    onChanged: (v) =>
                        setState(() => _restoreInitialOnClear = v),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: SDropdown(
                      items: filtered.isEmpty ? const ['No matches'] : filtered,
                      selectedItem: filtered.contains(_advancedSelected)
                          ? _advancedSelected
                          : null,
                      initialItem: _initialFruit,
                      hintText: 'Filtered (${filtered.length} items)',
                      showClearButton: true,
                      clearButtonRestoresInitialSelection:
                          _restoreInitialOnClear,
                      excludeSelected: false,
                      controller: _controller,
                      decoration: customDecoration,
                      width: 280,
                      height: 50,
                      overlayWidth: 280,
                      overlayHeight: 200,
                      onChanged: (value) {
                        if (value == 'No matches') return;
                        setState(() => _advancedSelected = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Current value: ${_advancedSelected ?? "Cleared (hint)"}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.tonal(
                        onPressed: () {
                          setState(() {
                            _dynamicItems.insert(
                              0,
                              'Custom Fruit #${_addedCounter++}',
                            );
                          });
                        },
                        child: const Text('+ Add Item'),
                      ),
                      FilledButton.tonal(
                        onPressed: _dynamicItems.length > 2
                            ? () {
                                setState(() {
                                  final removed = _dynamicItems.removeLast();
                                  if (_advancedSelected == removed) {
                                    _advancedSelected = null;
                                  }
                                });
                              }
                            : null,
                        child: const Text('- Remove Last'),
                      ),
                      OutlinedButton(
                        onPressed: () => _controller.open(),
                        child: const Text('Open'),
                      ),
                      OutlinedButton(
                        onPressed: () => _controller.selectNext(),
                        child: const Text('Select Next'),
                      ),
                      OutlinedButton(
                        onPressed: () => _controller.clearSelection(
                          restoreInitialSelection: false,
                        ),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Opening inside Modal / PopOverlay
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '2. Opening Inside Modal & PopOverlay',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Verifies overlay interleaving and shared TapRegion scope when SDropdown opens inside a Modal or PopOverlay.',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        icon: const Icon(Icons.open_in_new),
                        onPressed: _openInModal,
                        label: const Text('Open in Modal'),
                      ),
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.layers),
                        onPressed: _openInPopOverlay,
                        label: const Text('Open in PopOverlay'),
                      ),
                    ],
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
