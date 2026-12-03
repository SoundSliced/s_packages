import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SWidgetsExampleScreen extends StatefulWidget {
  const SWidgetsExampleScreen({super.key});

  @override
  State<SWidgetsExampleScreen> createState() => _SWidgetsExampleScreenState();
}

class _SWidgetsExampleScreenState extends State<SWidgetsExampleScreen> {
  // SBlur state
  bool _staticBlurEnabled = true;
  double _staticBlurSigma = 6.0;

  // SAnimatedBlur state (starts unblurred: isBlurred: false)
  bool _isAnimatedBlurred = false;
  int _blurDurationMs = 350;

  // MeasureChildSizeWidget state
  double _boxWidth = 220;
  double _boxHeight = 76;
  Size _measuredSize = Size.zero;

  final TextEditingController _textController = TextEditingController();
  String _lastKeyboardAction = 'None';

  @override
  void dispose() {
    KeyboardOverlay.removeOverlay();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('s_widgets Example'),
      ),
      body: DismissKeyboard(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ===================== BASIC USES =====================
            const _SectionHeader(
              title: 'Basic Uses',
              subtitle:
                  'SIconButton, SDivider, SBlur, SLoadingIndicator & STextButton',
            ),
            const SizedBox(height: 12),

            // 1. SIconButton + STextButton + SLoadingIndicator
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'SIconButton, STextButton & SLoadingIndicator',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SIconButton(
                          iconData: Icons.home,
                          label: 'Home',
                          color: Colors.blue,
                          onTap: (_) =>
                              context.showSnackBar(message: 'Home tapped!'),
                        ),
                        SIconButton(
                          iconData: Icons.favorite,
                          label: 'Favorite',
                          color: Colors.red,
                          onTap: (_) =>
                              context.showSnackBar(message: 'Favorite tapped!'),
                        ),
                        SIconButton(
                          iconData: Icons.settings,
                          label: 'Settings',
                          color: Colors.green,
                          onTap: (_) =>
                              context.showSnackBar(message: 'Settings tapped!'),
                        ),
                        const SizedBox(
                          height: 36,
                          width: 36,
                          child: SLoadingIndicator(
                            indicatorType: Indicator.circleStrokeSpin,
                            colors: [Colors.blue, Colors.cyan],
                            scale: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    STextButton(
                      buttonTitle: 'STextButton',
                      backgroundColor: Colors.blue,
                      onTap: (_) =>
                          context.showSnackBar(message: 'STextButton tapped!'),
                      height: 44,
                      width: 170,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2. SDivider
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SDivider (Horizontal & Vertical)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 12),
                    SDivider(
                      lineThickness: 3,
                      lineColor: Colors.indigo,
                    ),
                    SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text('Left'),
                          SDivider(
                            isVertical: true,
                            lineThickness: 2,
                            lineLength: 28,
                            lineColor: Colors.teal,
                          ),
                          Text('Center'),
                          SDivider(
                            isVertical: true,
                            lineThickness: 2,
                            lineLength: 28,
                            lineColor: Colors.orange,
                          ),
                          Text('Right'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 3. Static SBlur
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'SBlur (Static Blur)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('isEnabled'),
                      value: _staticBlurEnabled,
                      onChanged: (v) => setState(() => _staticBlurEnabled = v),
                    ),
                    Text(
                      'Sigma: ${_staticBlurSigma.toStringAsFixed(1)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Slider(
                      value: _staticBlurSigma,
                      min: 0,
                      max: 15,
                      divisions: 15,
                      onChanged: (v) => setState(() => _staticBlurSigma = v),
                    ),
                    Center(
                      child: SBlur(
                        isEnabled: _staticBlurEnabled,
                        blurAmountOnX: _staticBlurSigma,
                        blurAmountOnY: _staticBlurSigma,
                        child: Container(
                          width: 240,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.indigo, Colors.cyan],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Static SBlur Target',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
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
                  'SAnimatedBlur (smooth toggle from isBlurred: false), MeasureChildSizeWidget & KeyboardOverlay/InputDoneView',
            ),
            const SizedBox(height: 12),

            // 1. SAnimatedBlur
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '1. SAnimatedBlur (Initial isBlurred: false)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FilledButton.icon(
                          icon: Icon(
                            _isAnimatedBlurred
                                ? Icons.visibility
                                : Icons.blur_on,
                          ),
                          onPressed: () {
                            setState(
                              () => _isAnimatedBlurred = !_isAnimatedBlurred,
                            );
                          },
                          label: Text(
                            _isAnimatedBlurred
                                ? 'Unblur Smoothly'
                                : 'Blur Smoothly',
                          ),
                        ),
                        ...[200, 350, 700].map(
                          (ms) => ChoiceChip(
                            label: Text('${ms}ms'),
                            selected: _blurDurationMs == ms,
                            onSelected: (_) =>
                                setState(() => _blurDurationMs = ms),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: SAnimatedBlur(
                        isBlurred: _isAnimatedBlurred,
                        duration: Duration(milliseconds: _blurDurationMs),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 260,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.deepPurple.shade600,
                                Colors.pink.shade400,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_outline,
                                  color: Colors.white, size: 28),
                              SizedBox(height: 6),
                              Text(
                                'Sensitive Preview Content',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Toggles blur smoothly from clear state',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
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
            const SizedBox(height: 16),

            // 2. MeasureChildSizeWidget
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '2. MeasureChildSizeWidget',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Measured Size: ${_measuredSize.width.toStringAsFixed(0)} × ${_measuredSize.height.toStringAsFixed(0)} px',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    Slider(
                      value: _boxWidth,
                      min: 140,
                      max: 290,
                      label: 'Width ${_boxWidth.round()}',
                      onChanged: (v) => setState(() => _boxWidth = v),
                    ),
                    Slider(
                      value: _boxHeight,
                      min: 50,
                      max: 140,
                      label: 'Height ${_boxHeight.round()}',
                      onChanged: (v) => setState(() => _boxHeight = v),
                    ),
                    Center(
                      child: MeasureChildSizeWidget(
                        onChange: (size) {
                          if (!mounted) return;
                          setState(() => _measuredSize = size);
                        },
                        child: Container(
                          width: _boxWidth,
                          height: _boxHeight,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.teal.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.teal),
                          ),
                          child: Text(
                            'Resizable Child\n(${_boxWidth.round()} × ${_boxHeight.round()})',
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

            // 3. KeyboardOverlay & InputDoneView
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '3. KeyboardOverlay & InputDoneView',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Last keyboard action: $_lastKeyboardAction',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _textController,
                      onTap: () {
                        KeyboardOverlay.showDoneButtonOverlay(
                          context: context,
                          onTap: () {
                            if (!mounted) return;
                            setState(
                              () => _lastKeyboardAction =
                                  'KeyboardOverlay Done tapped',
                            );
                            context.showSnackBar(
                              message: 'KeyboardOverlay Done tapped!',
                            );
                          },
                        );
                      },
                      decoration: InputDecoration(
                        hintText: 'Tap to show KeyboardOverlay Done bar',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Inline InputDoneView preview:',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: InputDoneView(
                        onTap: () {
                          setState(
                            () => _lastKeyboardAction =
                                'Inline InputDoneView tapped',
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
