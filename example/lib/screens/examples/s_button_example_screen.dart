import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SButtonExampleScreen extends StatefulWidget {
  const SButtonExampleScreen({super.key});

  @override
  State<SButtonExampleScreen> createState() => _SButtonExampleScreenState();
}

class _SButtonExampleScreenState extends State<SButtonExampleScreen> {
  int _tapCount = 0;
  bool _isLoading = false;
  bool _isActive = true;
  bool _ignoreChildOnTap = false;
  bool _isSelected = false;
  String _lastEvent = 'None';

  void _log(String msg) {
    if (!mounted) return;
    setState(() => _lastEvent = msg);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SButton Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live Status Banner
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
                  'Tap Count: $_tapCount',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Last Event: $_lastEvent',
                  style: TextStyle(
                    fontSize: 13,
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
            subtitle: 'Standard SButton, async loading state & circular button',
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SButton(
                    onTap: (_) {
                      setState(() => _tapCount++);
                      _log('Basic SButton tapped (#$_tapCount)');
                    },
                    onDoubleTap: (_) => _log('Basic SButton double-tapped'),
                    shouldBounce: true,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 240,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Basic SButton (Tap / Double-Tap)',
                        style: TextStyle(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SButton(
                        isLoading: _isLoading,
                        shouldBounce: true,
                        borderRadius: BorderRadius.circular(10),
                        onTap: (_) async {
                          setState(() => _isLoading = true);
                          _log('Loading started...');
                          await Future.delayed(
                            const Duration(milliseconds: 1400),
                          );
                          if (!mounted) return;
                          setState(() => _isLoading = false);
                          _log('Loading completed');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.secondary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Async Loading',
                            style: TextStyle(
                              color: colorScheme.onSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SButton(
                        isCircleButton: true,
                        shouldBounce: true,
                        onTap: (_) {
                          setState(() => _tapCount++);
                          _log('Circular SButton tapped');
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.green,
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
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
                'isActive & ignoreChildWidgetOnTap, selectedColor fade, bounce vs non-bounce & hover BubbleLabel',
          ),
          const SizedBox(height: 12),

          // 1. Active/Inactive & ignoreChildWidgetOnTap
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '1. isActive & ignoreChildWidgetOnTap',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('isActive'),
                    subtitle: Text(
                      _isActive
                          ? 'Active — responds to onTap'
                          : 'Inactive — dimmed & calls onTappedWhenDisabled',
                    ),
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('ignoreChildWidgetOnTap'),
                    subtitle: Text(
                      _ignoreChildOnTap
                          ? 'Inner button taps are blocked; outer SButton handles tap'
                          : 'Inner button can be tapped independently',
                    ),
                    value: _ignoreChildOnTap,
                    onChanged: (v) => setState(() => _ignoreChildOnTap = v),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: SButton(
                      isActive: _isActive,
                      opacityWhenDisabled: 0.4,
                      ignoreChildWidgetOnTap: _ignoreChildOnTap,
                      borderRadius: BorderRadius.circular(12),
                      onTap: (_) => _log('Outer SButton tapped'),
                      onTappedWhenDisabled: (_) =>
                          _log('onTappedWhenDisabled fired!'),
                      child: Container(
                        width: 260,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.indigo),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Outer SButton',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.indigo,
                              ),
                            ),
                            FilledButton.tonal(
                              onPressed: () =>
                                  _log('Inner child button tapped'),
                              child: const Text('Inner'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Selected State Fade
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '2. Selected State Fade (selectedColor)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: SButton(
                      selectedColor: _isSelected
                          ? Colors.amber.withValues(alpha: 0.35)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      onTap: (_) {
                        setState(() => _isSelected = !_isSelected);
                        _log(
                          _isSelected
                              ? 'Selected overlay ON'
                              : 'Selected overlay OFF',
                        );
                      },
                      child: Container(
                        width: 240,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade700,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _isSelected
                              ? 'Selected (Tap to Clear)'
                              : 'Unselected (Tap to Select)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Bounce vs Non-Bounce
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '3. Bounce vs Non-Bounce',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SButton(
                        shouldBounce: true,
                        bounceScale: 0.90,
                        borderRadius: BorderRadius.circular(10),
                        onTap: (_) => _log('Bouncy button tapped (scale 0.90)'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Bounce: ON',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SButton(
                        shouldBounce: false,
                        borderRadius: BorderRadius.circular(10),
                        onTap: (_) => _log('Non-bounce button tapped'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Bounce: OFF',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Hover BubbleLabel Integration
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '4. Hover & Long-Press BubbleLabel Integration',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Hover for 300ms (desktop) or long-press (touch) to reveal the integrated BubbleLabel.',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: SButton(
                      shouldBounce: true,
                      borderRadius: BorderRadius.circular(12),
                      onTap: (_) => _log('BubbleLabel SButton tapped'),
                      bubbleLabelContent: BubbleLabelContent(
                        bubbleColor: Colors.indigo.shade800,
                        borderColor: Colors.indigoAccent,
                        backgroundOverlayLayerOpacity: 0.0,
                        showOnHoverAfter: const Duration(milliseconds: 300),
                        shouldActivateOnLongPressOnAllPlatforms: true,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Text(
                            'Integrated SButton BubbleLabel!',
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.indigo,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.info_outline,
                                color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Hover / Long-Press Me',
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
