import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class BubbleLabelExampleScreen extends StatefulWidget {
  const BubbleLabelExampleScreen({super.key});

  @override
  State<BubbleLabelExampleScreen> createState() =>
      _BubbleLabelExampleScreenState();
}

class _BubbleLabelExampleScreenState extends State<BubbleLabelExampleScreen> {
  final GlobalKey _liveBubbleAnchorKey = GlobalKey();
  final GlobalKey _hoverAnchorKey = GlobalKey();

  Timer? _hoverTimer;
  int _hoverDelayMs = 400;
  double _overlayOpacity = 0.25;
  double _borderWidth = 2.0;
  int _updateCount = 0;
  String _lastEvent = 'None';

  static const List<Color> _cycleColors = [
    Colors.indigo,
    Colors.teal,
    Colors.deepOrange,
    Colors.purple,
  ];

  @override
  void dispose() {
    _hoverTimer?.cancel();
    if (BubbleLabel.isActive) {
      BubbleLabel.dismiss(animate: false);
    }
    super.dispose();
  }

  void _setEvent(String message) {
    if (!mounted) return;
    setState(() => _lastEvent = message);
  }

  void _scheduleHoverBubble(BuildContext anchorContext) {
    _hoverTimer?.cancel();
    _setEvent('Hovering... waiting ${_hoverDelayMs}ms');
    _hoverTimer = Timer(Duration(milliseconds: _hoverDelayMs), () {
      if (!mounted) return;
      BubbleLabel.show(
        context: anchorContext,
        anchorKey: _hoverAnchorKey,
        animate: true,
        bubbleContent: BubbleLabelContent(
          bubbleColor: Colors.teal.shade700,
          borderColor: Colors.tealAccent,
          borderWidth: 1.5,
          backgroundOverlayLayerOpacity: 0.0,
          verticalPadding: 10,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              'Shown after ${_hoverDelayMs}ms hover!',
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ),
      );
      _setEvent('Hover bubble shown (${_hoverDelayMs}ms delay)');
    });
  }

  void _cancelHoverBubble() {
    _hoverTimer?.cancel();
    _hoverTimer = null;
    if (BubbleLabel.isActive) {
      BubbleLabel.dismiss(animate: true);
      _setEvent('Hover bubble dismissed');
    }
  }

  void _showLiveUpdatableBubble(BuildContext context) {
    _updateCount = 0;
    BubbleLabel.show(
      context: context,
      anchorKey: _liveBubbleAnchorKey,
      animate: true,
      bubbleContent: BubbleLabelContent(
        bubbleColor: _cycleColors.first,
        borderColor: Colors.amber,
        borderWidth: _borderWidth,
        borderRadius: 14,
        backgroundOverlayLayerOpacity: _overlayOpacity,
        dismissOnBackgroundTap: false,
        verticalPadding: 12,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            'Live Bubble #0 — tap "Update Content" below',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
    _setEvent('Opened live-updatable bubble');
  }

  void _updateActiveBubble() {
    if (!BubbleLabel.isActive) {
      _setEvent('No active bubble to update');
      return;
    }
    _updateCount++;
    final nextColor = _cycleColors[_updateCount % _cycleColors.length];
    final updated = BubbleLabel.updateContent(
      bubbleColor: nextColor,
      backgroundOverlayLayerOpacity: _overlayOpacity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          'Updated in place (#$_updateCount) • opacity ${_overlayOpacity.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
    _setEvent(
      updated
          ? 'updateContent applied (#$_updateCount)'
          : 'updateContent returned false',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BubbleLabel Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live Status Banner
          OnBuilder(
            listenTo: BubbleLabel.controller,
            builder: () {
              final active = BubbleLabel.isActive;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: active
                      ? Colors.green.withValues(alpha: 0.12)
                      : colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? Colors.green : colorScheme.outlineVariant,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      active ? Icons.bubble_chart : Icons.bubble_chart_outlined,
                      color: active ? Colors.green.shade700 : Colors.grey,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BubbleLabel.isActive: $active',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: active
                                  ? Colors.green.shade800
                                  : colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Last event: $_lastEvent',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // ===================== BASIC USES =====================
          const _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Tap-anchored bubbles with overlays and offsets',
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Builder(
                    builder: (btnContext) {
                      return FilledButton.icon(
                        icon: const Icon(Icons.chat_bubble_outline),
                        onPressed: () {
                          BubbleLabel.show(
                            context: btnContext,
                            animate: true,
                            bubbleContent: BubbleLabelContent(
                              bubbleColor: Colors.blue,
                              backgroundOverlayLayerOpacity: 0.25,
                              dismissOnBackgroundTap: true,
                              animationDuration:
                                  const Duration(milliseconds: 300),
                              showCurve: Curves.easeOutBack,
                              dismissCurve: Curves.easeIn,
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Text(
                                  'Basic anchored bubble (tap outside to dismiss)',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          );
                          _setEvent('Shown basic blue bubble');
                        },
                        label: const Text('Show Anchored Blue Bubble'),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Builder(
                    builder: (btnContext) {
                      return FilledButton.tonalIcon(
                        icon: const Icon(Icons.layers_clear),
                        onPressed: () {
                          BubbleLabel.show(
                            context: btnContext,
                            animate: true,
                            bubbleContent: BubbleLabelContent(
                              bubbleColor: Colors.green.shade700,
                              backgroundOverlayLayerOpacity: 0.0,
                              dismissOnBackgroundTap: true,
                              verticalPadding: 14,
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Text(
                                  'No background dimming overlay',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          );
                          _setEvent('Shown green bubble (no overlay)');
                        },
                        label: const Text('Green Bubble (No Overlay)'),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Builder(
                    builder: (btnContext) {
                      return OutlinedButton.icon(
                        icon: const Icon(Icons.swap_horiz),
                        onPressed: () {
                          BubbleLabel.show(
                            context: btnContext,
                            animate: true,
                            bubbleContent: BubbleLabelContent(
                              bubbleColor: Colors.purple,
                              backgroundOverlayLayerOpacity: 0.4,
                              horizontalOffset: 40,
                              dismissOnBackgroundTap: true,
                              onTapOutside: (_) {
                                _setEvent('Tapped outside purple bubble');
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Text(
                                  'Offset +40px horizontally',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          );
                          _setEvent('Shown horizontally offset purple bubble');
                        },
                        label: const Text('Offset Bubble (+40px)'),
                      );
                    },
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
                'Hover delay, live updateContent, animated/instant dismiss, custom border & opacity',
          ),
          const SizedBox(height: 12),

          // 1. Live updateContent + Border & Opacity Controls
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '1. Live updateContent, Custom Border & Opacity',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Background overlay opacity: ${_overlayOpacity.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Slider(
                    value: _overlayOpacity,
                    min: 0.0,
                    max: 0.75,
                    divisions: 15,
                    onChanged: (v) => setState(() => _overlayOpacity = v),
                  ),
                  Text(
                    'Border width: ${_borderWidth.toStringAsFixed(1)} px',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Slider(
                    value: _borderWidth,
                    min: 1.0,
                    max: 4.0,
                    divisions: 6,
                    onChanged: (v) => setState(() => _borderWidth = v),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      key: _liveBubbleAnchorKey,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Live Bubble Anchor Target',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton(
                        onPressed: () => _showLiveUpdatableBubble(context),
                        child: const Text('Show Bordered Bubble'),
                      ),
                      FilledButton.tonal(
                        onPressed: _updateActiveBubble,
                        child: const Text('updateContent()'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          BubbleLabel.dismiss(animate: true);
                          _setEvent('dismiss(animate: true)');
                        },
                        child: const Text('Dismiss (Animated)'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          BubbleLabel.dismiss(animate: false);
                          _setEvent('dismiss(animate: false)');
                        },
                        child: const Text('Dismiss (Instant)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Hover Delay
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '2. Hover Delay (MouseRegion + BubbleLabel.show)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [150, 400, 800].map((ms) {
                      return ChoiceChip(
                        label: Text('${ms}ms'),
                        selected: _hoverDelayMs == ms,
                        onSelected: (_) => setState(() => _hoverDelayMs = ms),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Builder(
                      builder: (anchorContext) {
                        return MouseRegion(
                          onEnter: (_) => _scheduleHoverBubble(anchorContext),
                          onExit: (_) => _cancelHoverBubble(),
                          child: Container(
                            key: _hoverAnchorKey,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.teal),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.mouse, color: Colors.teal),
                                SizedBox(width: 8),
                                Text(
                                  'Hover over me',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.teal,
                                  ),
                                ),
                              ],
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
