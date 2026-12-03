import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SContextMenuExampleScreen extends StatefulWidget {
  const SContextMenuExampleScreen({super.key});

  @override
  State<SContextMenuExampleScreen> createState() =>
      _SContextMenuExampleScreenState();
}

class _SContextMenuExampleScreenState extends State<SContextMenuExampleScreen> {
  String _lastAction = 'None';
  bool _hasOpenMenus = false;
  bool _showArrow = true;
  bool _useBlur = true;
  bool _isPinned = false;
  int _liveCounter = 0;

  @override
  void dispose() {
    SContextMenu.closeAllOpenMenus();
    super.dispose();
  }

  void _refreshOpenStatus() {
    if (!mounted) return;
    setState(() {
      _hasOpenMenus = SContextMenu.hasAnyOpenMenus;
    });
  }

  void _updateAction(String action) {
    if (!mounted) return;
    setState(() {
      _lastAction = action;
      _hasOpenMenus = SContextMenu.hasAnyOpenMenus;
    });
  }

  void _openPopOverlayWithContextMenu() {
    PopOverlay.addPop(
      PopOverlayContent(
        id: 'context_menu_pop_overlay',
        shouldDismissOnBackgroundTap: true,
        dismissBarrierColor: Colors.black.withValues(alpha: 0.4),
        widget: Material(
          color: Colors.transparent,
          child: Container(
            width: 280,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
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
                  'PopOverlay + SContextMenu',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                SContextMenu(
                  showArrow: true,
                  onOpened: _refreshOpenStatus,
                  onDismissed: _refreshOpenStatus,
                  buttons: [
                    SContextMenuItem(
                      label: 'Inspect PopOverlay',
                      icon: Icons.layers,
                      onPressed: () => _updateAction('PopOverlay -> Inspect'),
                    ),
                    SContextMenuItem(
                      label: 'Close PopOverlay',
                      icon: Icons.close,
                      destructive: true,
                      onPressed: () {
                        _updateAction('PopOverlay -> Closed');
                        PopOverlay.removePop('context_menu_pop_overlay');
                      },
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.indigo),
                    ),
                    child: const Text(
                      'Right-click / long-press inside PopOverlay',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () =>
                      PopOverlay.removePop('context_menu_pop_overlay'),
                  child: const Text('Close Overlay'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openModalWithContextMenu() {
    Modal.show(
      modalType: ModalType.dialog,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: () => Container(
        width: 300,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Modal + SContextMenu',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            SContextMenu(
              showArrow: true,
              onOpened: _refreshOpenStatus,
              onDismissed: _refreshOpenStatus,
              buttons: [
                SContextMenuItem(
                  label: 'Copy Modal ID',
                  icon: Icons.copy,
                  onPressed: () => _updateAction('Modal -> Copy ID'),
                ),
                SContextMenuItem(
                  label: 'Dismiss Modal',
                  icon: Icons.exit_to_app,
                  destructive: true,
                  onPressed: () {
                    _updateAction('Modal -> Dismissed');
                    Modal.dismissDialog();
                  },
                ),
              ],
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.teal),
                ),
                child: const Text(
                  'Right-click / long-press inside Modal',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => Modal.dismissDialog(),
              child: const Text('Close Modal'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SContextMenu Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live Status Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _hasOpenMenus
                  ? Colors.green.withValues(alpha: 0.12)
                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    _hasOpenMenus ? Colors.green : colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _hasOpenMenus ? Icons.menu_open : Icons.menu,
                      color:
                          _hasOpenMenus ? Colors.green.shade700 : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'SContextMenu.hasAnyOpenMenus: $_hasOpenMenus',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (_hasOpenMenus)
                      TextButton(
                        onPressed: () {
                          SContextMenu.closeAllOpenMenus();
                          _refreshOpenStatus();
                        },
                        child: const Text('Close All'),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Last Action: $_lastAction',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Desktop: Right-click • Mobile: Long-press • Keyboard: ↑↓ / Enter / Esc',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ===================== BASIC USES =====================
          const _SectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Standard context menu with shortcuts, disabled & destructive actions',
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: SContextMenu(
                  onOpened: _refreshOpenStatus,
                  onDismissed: _refreshOpenStatus,
                  buttons: [
                    SContextMenuItem(
                      label: 'Edit',
                      icon: Icons.edit,
                      shortcutHint: '⌘E',
                      onPressed: () => _updateAction('Edit'),
                    ),
                    SContextMenuItem(
                      label: 'Copy',
                      icon: Icons.copy,
                      shortcutHint: '⌘C',
                      onPressed: () => _updateAction('Copy'),
                    ),
                    SContextMenuItem(
                      label: 'Paste',
                      icon: Icons.paste,
                      shortcutHint: '⌘V',
                      disabled: true,
                      onPressed: () => _updateAction('Paste'),
                    ),
                    SContextMenuItem(
                      label: 'Delete',
                      icon: Icons.delete,
                      destructive: true,
                      onPressed: () => _updateAction('Delete'),
                    ),
                  ],
                  onButtonPressed: (label) => _updateAction(label),
                  child: Container(
                    width: 240,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue),
                    ),
                    child: const Text(
                      'Basic Context Menu\n(Right-click or long-press)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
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
                'Blur vs crisp theme, showArrow, live button updates while open, and PopOverlay/Modal mixing',
          ),
          const SizedBox(height: 12),

          // 1. Custom Theme (panelBlurSigma: 0 vs blurred) + showArrow
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '1. Custom Theme (Blur vs Crisp) & showArrow',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('panelBlurSigma: 18 (Blurred)'),
                    subtitle: Text(
                      _useBlur
                          ? 'Frosted glass panel (sigma 18)'
                          : 'Crisp solid panel (panelBlurSigma: 0)',
                    ),
                    value: _useBlur,
                    onChanged: (v) => setState(() => _useBlur = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('showArrow'),
                    subtitle: const Text('Toggle curved pointer arrow'),
                    value: _showArrow,
                    onChanged: (v) => setState(() => _showArrow = v),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: SContextMenu(
                      showArrow: _showArrow,
                      onOpened: _refreshOpenStatus,
                      onDismissed: _refreshOpenStatus,
                      theme: SContextMenuTheme(
                        panelBlurSigma: _useBlur ? 18 : 0,
                        panelBackgroundColor: _useBlur
                            ? Colors.purple.shade50.withValues(alpha: 0.85)
                            : Colors.purple.shade50,
                        panelBorderColor: Colors.purple.shade300,
                        panelBorderRadius: 16,
                        iconColor: Colors.purple.shade700,
                        arrowShape: ArrowShape.curved,
                      ),
                      buttons: [
                        SContextMenuItem(
                          label: 'Share',
                          icon: Icons.share,
                          onPressed: () => _updateAction('Share'),
                        ),
                        SContextMenuItem(
                          label: 'Bookmark',
                          icon: Icons.bookmark_add,
                          onPressed: () => _updateAction('Bookmark'),
                        ),
                        SContextMenuItem(
                          label: 'Download',
                          icon: Icons.download,
                          onPressed: () => _updateAction('Download'),
                        ),
                      ],
                      child: Container(
                        width: 240,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.purple),
                        ),
                        child: Text(
                          'Themed Target\nBlur: ${_useBlur ? "18" : "0"} • Arrow: $_showArrow',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Dynamic Button Updates While Open
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '2. Dynamic Button Updates While Open',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Items with keepMenuOpen: true mutate labels/icons live while the menu stays open.',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: SContextMenu(
                      showArrow: true,
                      onOpened: _refreshOpenStatus,
                      onDismissed: _refreshOpenStatus,
                      buttons: [
                        SContextMenuItem(
                          id: 'pin_toggle',
                          label: _isPinned ? 'Unpin Item' : 'Pin Item',
                          icon: _isPinned
                              ? Icons.push_pin
                              : Icons.push_pin_outlined,
                          keepMenuOpen: true,
                          onPressed: () {
                            setState(() {
                              _isPinned = !_isPinned;
                              _lastAction =
                                  _isPinned ? 'Pinned (kept open)' : 'Unpinned';
                            });
                          },
                        ),
                        SContextMenuItem(
                          id: 'increment',
                          label: 'Increment Counter ($_liveCounter)',
                          icon: Icons.add_circle_outline,
                          keepMenuOpen: true,
                          onPressed: () {
                            setState(() {
                              _liveCounter++;
                              _lastAction = 'Counter -> $_liveCounter';
                            });
                          },
                        ),
                        SContextMenuItem(
                          id: 'done',
                          label: 'Done & Close',
                          icon: Icons.check,
                          onPressed: () => _updateAction('Done & Close'),
                        ),
                      ],
                      child: Container(
                        width: 240,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Text(
                          'Dynamic Menu Target\nPinned: $_isPinned • Count: $_liveCounter',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Mixing with PopOverlay & Modal
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '3. Mixing with PopOverlay & Modal',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'SContextMenu automatically interleaves above PopOverlay and Modal layers.',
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
                        icon: const Icon(Icons.layers),
                        onPressed: _openPopOverlayWithContextMenu,
                        label: const Text('Open in PopOverlay'),
                      ),
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.open_in_new),
                        onPressed: _openModalWithContextMenu,
                        label: const Text('Open in Modal'),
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
