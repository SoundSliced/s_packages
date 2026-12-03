import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SLiquidPullToRefreshExampleScreen extends StatefulWidget {
  const SLiquidPullToRefreshExampleScreen({super.key});

  @override
  State<SLiquidPullToRefreshExampleScreen> createState() =>
      _SLiquidPullToRefreshExampleScreenState();
}

class _SLiquidPullToRefreshExampleScreenState
    extends State<SLiquidPullToRefreshExampleScreen> {
  final GlobalKey<SLiquidPullToRefreshState> _basicRefreshKey =
      GlobalKey<SLiquidPullToRefreshState>();
  final GlobalKey<SLiquidPullToRefreshState> _advancedRefreshKey =
      GlobalKey<SLiquidPullToRefreshState>();

  // Basic state
  final List<String> _basicItems =
      List.generate(8, (i) => 'Feed Entry #${i + 1}');
  int _basicRefreshCount = 0;
  double _basicDragProgress = 0.0;

  // Advanced state
  int _advancedRefreshCount = 0;
  double _advancedDragProgress = 0.0;
  String _lastModeLabel = 'Idle';
  int _springDurationMs = 900;
  double _borderWidth = 3.0;
  double _cardBorderRadius = 16.0;
  double _animSpeedFactor = 1.2;
  bool _fastCancelMode = false;
  int _paletteIndex = 0;

  static const List<({String name, Color color, Color bg})> _palettes = [
    (name: 'Indigo', color: Colors.indigo, bg: Colors.white),
    (name: 'Teal', color: Colors.teal, bg: Colors.white),
    (name: 'Deep Orange', color: Colors.deepOrange, bg: Colors.white),
  ];

  Future<void> _handleBasicRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _basicRefreshCount++;
      _basicItems.insert(0, 'Refreshed Item #$_basicRefreshCount');
    });
  }

  Future<void> _handleAdvancedRefresh() async {
    if (_fastCancelMode) {
      setState(() => _lastModeLabel = 'Fast completion / quick dismiss');
      await Future<void>.delayed(const Duration(milliseconds: 180));
    } else {
      setState(() => _lastModeLabel = 'Refreshing (simulated success)...');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    }
    if (!mounted) return;
    setState(() {
      _advancedRefreshCount++;
      _lastModeLabel = _fastCancelMode
          ? 'Done (fast dismiss #$_advancedRefreshCount)'
          : 'Done (success animation #$_advancedRefreshCount)';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = _palettes[_paletteIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SLiquidPullToRefresh'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _LiquidSectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Standard liquid pull-to-refresh with drag progress reporting and live refresh counter.',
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
                      Chip(label: Text('Refreshes: $_basicRefreshCount')),
                      Chip(
                        label: Text(
                          'Drag: ${(_basicDragProgress * 100).round()}%',
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () => _basicRefreshKey.currentState?.show(),
                        child: const Text('Trigger Refresh'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 220,
                      decoration: BoxDecoration(
                        border: Border.all(color: colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SLiquidPullToRefresh(
                        key: _basicRefreshKey,
                        onRefresh: _handleBasicRefresh,
                        triggerDistance: 0.3,
                        onDragProgress: (progress) {
                          if (!mounted) return;
                          setState(() => _basicDragProgress = progress);
                        },
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(10),
                          itemCount: _basicItems.length,
                          itemBuilder: (context, index) {
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 14,
                                  child: Text('${index + 1}'),
                                ),
                                title: Text(_basicItems[index]),
                                subtitle: const Text('Pull down to refresh'),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _LiquidSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Custom colors, spring duration, border width & container radius, simulated success (done) vs fast dismiss, and live counter.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(_palettes.length, (i) {
                      return ChoiceChip(
                        label: Text(_palettes[i].name),
                        selected: _paletteIndex == i,
                        onSelected: (_) => setState(() => _paletteIndex = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text('Spring duration: ${_springDurationMs}ms'),
                  Slider(
                    value: _springDurationMs.toDouble(),
                    min: 400,
                    max: 1600,
                    divisions: 12,
                    onChanged: (v) =>
                        setState(() => _springDurationMs = v.round()),
                  ),
                  Text(
                    'Ring borderWidth: ${_borderWidth.toStringAsFixed(1)} · Radius: ${_cardBorderRadius.round()}px',
                  ),
                  Slider(
                    value: _borderWidth,
                    min: 1.5,
                    max: 6.0,
                    divisions: 9,
                    onChanged: (v) => setState(() => _borderWidth = v),
                  ),
                  Slider(
                    value: _cardBorderRadius,
                    min: 4,
                    max: 28,
                    divisions: 12,
                    onChanged: (v) => setState(() => _cardBorderRadius = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('Fast dismiss mode (180ms vs 1.4s done)'),
                    subtitle: Text(
                      'Status: $_lastModeLabel · Count: $_advancedRefreshCount · Drag: ${(_advancedDragProgress * 100).round()}%',
                    ),
                    value: _fastCancelMode,
                    onChanged: (v) => setState(() => _fastCancelMode = v),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () {
                          setState(() => _fastCancelMode = false);
                          _advancedRefreshKey.currentState?.show();
                        },
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Simulate Success (done)'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _fastCancelMode = true;
                            _animSpeedFactor = 2.0;
                          });
                          _advancedRefreshKey.currentState?.show();
                        },
                        icon: const Icon(Icons.fast_forward, size: 18),
                        label: const Text('Fast Dismiss'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tip: Drag down partially (<30%) and release inside the box below to also observe the cancel dismissal animation.',
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(_cardBorderRadius),
                    child: Container(
                      height: 230,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: palette.color.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(_cardBorderRadius),
                      ),
                      child: SLiquidPullToRefresh(
                        key: _advancedRefreshKey,
                        onRefresh: _handleAdvancedRefresh,
                        color: palette.color,
                        backgroundColor: palette.bg,
                        height: 110,
                        springAnimationDurationInMilliseconds:
                            _springDurationMs,
                        borderWidth: _borderWidth,
                        animSpeedFactor: _animSpeedFactor,
                        showChildOpacityTransition: true,
                        triggerDistance: 0.3,
                        onDragProgress: (progress) {
                          if (!mounted) return;
                          setState(() => _advancedDragProgress = progress);
                        },
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(10),
                          itemCount: 6,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: palette.color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  _cardBorderRadius * 0.6,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.water_drop, color: palette.color),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Custom Card ${index + 1} · Refreshes: $_advancedRefreshCount',
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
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

class _LiquidSectionHeader extends StatelessWidget {
  const _LiquidSectionHeader({required this.title, required this.subtitle});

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
