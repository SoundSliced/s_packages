import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class KeystrokeListenerExampleScreen extends StatefulWidget {
  const KeystrokeListenerExampleScreen({super.key});

  @override
  State<KeystrokeListenerExampleScreen> createState() =>
      _KeystrokeListenerExampleScreenState();
}

class _KeystrokeListenerExampleScreenState
    extends State<KeystrokeListenerExampleScreen> {
  final RoleFocusNode _externalFocusNode =
      RoleFocusNode('keystroke_example_external');
  final FocusNode _inputFocusNode = FocusNode();

  final List<String> _eventLog = [];
  bool _enableVisualDebug = false;
  String _lastKey = 'None';
  double _zoomLevel = 1.0;
  int _rebuildCounter = 0;

  @override
  void initState() {
    super.initState();
    _externalFocusNode.addListener(_onFocusChanged);
    _inputFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _externalFocusNode.removeListener(_onFocusChanged);
    _inputFocusNode.removeListener(_onFocusChanged);
    _externalFocusNode.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _logEvent(String event) {
    if (!mounted) return;
    setState(() {
      _lastKey = event;
      _eventLog.insert(0, event);
      if (_eventLog.length > 20) {
        _eventLog.removeLast();
      }
    });
  }

  void _zoomIn() {
    setState(() {
      _zoomLevel = (_zoomLevel + 0.15).clamp(0.5, 2.0);
    });
    _logEvent('ZoomInIntent -> ${(_zoomLevel * 100).round()}%');
  }

  void _zoomOut() {
    setState(() {
      _zoomLevel = (_zoomLevel - 0.15).clamp(0.5, 2.0);
    });
    _logEvent('ZoomOutIntent -> ${(_zoomLevel * 100).round()}%');
  }

  void _resetZoom() {
    setState(() {
      _zoomLevel = 1.0;
    });
    _logEvent('ResetZoomIntent -> 100%');
  }

  void _clearLog() {
    setState(() {
      _eventLog.clear();
      _lastKey = 'None';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KeystrokeListener Example'),
      ),
      body: KeystrokeListener(
        focusNode: _externalFocusNode,
        enableVisualDebug: _enableVisualDebug,
        shouldSuppressAutoRefocus: () => _inputFocusNode.hasFocus,
        actionHandlers: {
          NavigateUpIntent: () => _logEvent('Arrow Up (NavigateUpIntent)'),
          NavigateDownIntent: () =>
              _logEvent('Arrow Down (NavigateDownIntent)'),
          NavigateLeftIntent: () =>
              _logEvent('Arrow Left (NavigateLeftIntent)'),
          NavigateRightIntent: () =>
              _logEvent('Arrow Right (NavigateRightIntent)'),
          SubmitIntent: () => _logEvent('Enter (SubmitIntent)'),
          EscapeIntent: () => _logEvent('Escape (EscapeIntent)'),
          SaveIntent: () => _logEvent('Ctrl/Cmd+S (SaveIntent)'),
          CopyIntent: () => _logEvent('Ctrl/Cmd+C (CopyIntent)'),
          PasteIntent: () => _logEvent('Ctrl/Cmd+V (PasteIntent)'),
          SelectAllIntent: () => _logEvent('Ctrl/Cmd+A (SelectAllIntent)'),
          ZoomInIntent: _zoomIn,
          ZoomOutIntent: _zoomOut,
          ResetZoomIntent: _resetZoom,
        },
        onKeyEvent: (event) {
          final isCtrl = HardwareKeyboard.instance.isControlPressed;
          final isMeta = HardwareKeyboard.instance.isMetaPressed;
          final isShift = HardwareKeyboard.instance.isShiftPressed;

          final mods = StringBuffer();
          if (isCtrl) mods.write('Ctrl+');
          if (isMeta) mods.write('Cmd+');
          if (isShift) mods.write('Shift+');

          final label = event.logicalKey.keyLabel;
          _logEvent('KeyDown: $mods${label.isEmpty ? "Key" : label}');
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Live Last Key Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.primaryContainer),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Last Captured Event',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _lastKey,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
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
                  'Arrow navigation, Enter (SubmitIntent), Escape (EscapeIntent) & visual debug',
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: _enableVisualDebug,
                      onChanged: (v) => setState(() => _enableVisualDebug = v),
                      title: const Text('Enable Visual Debug'),
                      subtitle:
                          const Text('Shows SnackBar when keys are pressed'),
                    ),
                    const Divider(),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ShortcutChip('↑ ↓ ← →', 'Navigate'),
                        _ShortcutChip('Enter', 'SubmitIntent'),
                        _ShortcutChip('Escape', 'EscapeIntent'),
                        _ShortcutChip('⌘/Ctrl + S', 'SaveIntent'),
                        _ShortcutChip('⌘/Ctrl + C/V', 'Copy/Paste'),
                      ],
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
                  'Zoom intents (ZoomIn/ZoomOut/ResetZoom), external FocusNode preservation & live log',
            ),
            const SizedBox(height: 12),

            // 1. Zoom Shortcuts
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '1. Zoom Shortcuts (⌘/Ctrl + / - / 0)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Transform.scale(
                        scale: _zoomLevel,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.indigo,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Zoom ${(_zoomLevel * 100).round()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.zoom_out, size: 18),
                          onPressed: _zoomOut,
                          label: const Text('Zoom Out'),
                        ),
                        OutlinedButton(
                          onPressed: _resetZoom,
                          child: const Text('Reset 100%'),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.zoom_in, size: 18),
                          onPressed: _zoomIn,
                          label: const Text('Zoom In'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. External FocusNode Preservation + shouldSuppressAutoRefocus
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '2. External FocusNode Preservation',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Role: ${_externalFocusNode.role} • hasFocus: ${_externalFocusNode.hasFocus} • Rebuilds: $_rebuildCounter',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonal(
                          onPressed: () {
                            _externalFocusNode.requestFocus();
                            _logEvent('Requested external FocusNode');
                          },
                          child: const Text('Focus Listener'),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            setState(() => _rebuildCounter++);
                            _logEvent(
                              'Parent rebuilt (#$_rebuildCounter) — FocusNode preserved',
                            );
                          },
                          child: const Text('Trigger Rebuild'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      focusNode: _inputFocusNode,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText:
                            'Descendant TextField (suppresses auto-refocus)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Live Keystroke Log
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '3. Live Keystroke Log (${_eventLog.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _eventLog.isEmpty ? null : _clearLog,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Clear'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: _eventLog.isEmpty
                          ? const Center(
                              child: Text(
                                'Press keys or tap buttons above to log events',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(10),
                              itemCount: _eventLog.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Text(
                                    '${index + 1}. ${_eventLog[index]}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontFamily: 'monospace',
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  final String keys;
  final String action;

  const _ShortcutChip(this.keys, this.action);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.35)),
      ),
      child: Text(
        '$keys → $action',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
