import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SOffstageExampleScreen extends StatefulWidget {
  const SOffstageExampleScreen({super.key});

  @override
  State<SOffstageExampleScreen> createState() => _SOffstageExampleScreenState();
}

class _SOffstageExampleScreenState extends State<SOffstageExampleScreen> {
  // Basic demo state
  bool _basicOffstage = false;
  bool _basicShowLoading = true;
  SOffstageTransition _transition = SOffstageTransition.fadeAndScale;
  int _counter = 0;

  // Advanced demo state
  bool _advancedOffstage = false;
  int _delayBeforeShowMs = 400;
  int _delayBeforeHideMs = 250;
  int _showLoadingAfterMs = 500;
  bool _isStressRunning = false;
  final List<Timer> _stressTimers = <Timer>[];
  final List<String> _eventLog = <String>[];

  @override
  void dispose() {
    for (final timer in _stressTimers) {
      timer.cancel();
    }
    _stressTimers.clear();
    super.dispose();
  }

  void _appendLog(String message) {
    if (!mounted) return;
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}.${(now.millisecond ~/ 10).toString().padLeft(2, '0')}';
    setState(() {
      _eventLog.insert(0, '[$ts] $message');
      if (_eventLog.length > 10) {
        _eventLog.removeRange(10, _eventLog.length);
      }
    });
  }

  void _runRapidToggleStress() {
    if (_isStressRunning) return;
    for (final timer in _stressTimers) {
      timer.cancel();
    }
    _stressTimers.clear();

    setState(() => _isStressRunning = true);
    _appendLog('Stress test started (6 rapid toggles @ 90ms)');

    for (var i = 0; i < 6; i++) {
      final timer = Timer(Duration(milliseconds: i * 90), () {
        if (!mounted) return;
        setState(() {
          _advancedOffstage = !_advancedOffstage;
          if (i == 5) {
            _isStressRunning = false;
          }
        });
        if (i == 5) {
          _appendLog(
            'Stress test finished -> target isOffstage=$_advancedOffstage',
          );
        }
      });
      _stressTimers.add(timer);
    }
  }

  String _getTransitionName(SOffstageTransition type) {
    switch (type) {
      case SOffstageTransition.fade:
        return 'Fade';
      case SOffstageTransition.scale:
        return 'Scale';
      case SOffstageTransition.fadeAndScale:
        return 'Fade & Scale';
      case SOffstageTransition.slide:
        return 'Slide';
      case SOffstageTransition.rotation:
        return 'Rotation';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SOffstage Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Toggle isOffstage with transition presets and optional loading spinner.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: SOffstageTransition.values.map((type) {
                      return ChoiceChip(
                        label: Text(_getTransitionName(type)),
                        selected: _transition == type,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _transition = type);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show loading indicator while offstage'),
                    value: _basicShowLoading,
                    onChanged: (v) => setState(() => _basicShowLoading = v),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 180,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: SOffstage(
                      isOffstage: _basicOffstage,
                      transition: _transition,
                      showLoadingIndicator: _basicShowLoading,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 36,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Content Loaded · Counter: $_counter',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FilledButton.tonal(
                              onPressed: () => setState(() => _counter++),
                              child: const Text('Increment'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            setState(() => _basicOffstage = !_basicOffstage),
                        icon: Icon(
                          _basicOffstage
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        label: Text(
                          _basicOffstage ? 'Show Content' : 'Hide Content',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() => _counter = 0),
                        child: const Text('Reset Counter'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'delayBeforeShow, delayBeforeHide, showLoadingAfter, rapid toggle stress test, and transition callback log.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('delayBeforeShow: ${_delayBeforeShowMs}ms'),
                  Slider(
                    value: _delayBeforeShowMs.toDouble(),
                    min: 0,
                    max: 1000,
                    divisions: 10,
                    label: '${_delayBeforeShowMs}ms',
                    onChanged: (v) =>
                        setState(() => _delayBeforeShowMs = v.round()),
                  ),
                  Text('delayBeforeHide: ${_delayBeforeHideMs}ms'),
                  Slider(
                    value: _delayBeforeHideMs.toDouble(),
                    min: 0,
                    max: 1000,
                    divisions: 10,
                    label: '${_delayBeforeHideMs}ms',
                    onChanged: (v) =>
                        setState(() => _delayBeforeHideMs = v.round()),
                  ),
                  Text('showLoadingAfter: ${_showLoadingAfterMs}ms'),
                  Slider(
                    value: _showLoadingAfterMs.toDouble(),
                    min: 0,
                    max: 1200,
                    divisions: 12,
                    label: '${_showLoadingAfterMs}ms',
                    onChanged: (v) =>
                        setState(() => _showLoadingAfterMs = v.round()),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 140,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: SOffstage(
                      isOffstage: _advancedOffstage,
                      transition: SOffstageTransition.fadeAndScale,
                      fadeDuration: const Duration(milliseconds: 300),
                      delayBeforeShow:
                          Duration(milliseconds: _delayBeforeShowMs),
                      delayBeforeHide:
                          Duration(milliseconds: _delayBeforeHideMs),
                      showLoadingAfter:
                          Duration(milliseconds: _showLoadingAfterMs),
                      showLoadingIndicator: true,
                      onChanged: (isOffstage) => _appendLog(
                        'onChanged -> ${isOffstage ? 'offstage (hidden)' : 'visible'}',
                      ),
                      onAnimationComplete: (isOffstage) => _appendLog(
                        'onAnimationComplete -> ${isOffstage ? 'hidden' : 'visible'}',
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bolt,
                              color: colorScheme.onTertiaryContainer,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Debounced & Delayed Content',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onTertiaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _isStressRunning
                            ? null
                            : () => setState(
                                  () => _advancedOffstage = !_advancedOffstage,
                                ),
                        icon: Icon(
                          _advancedOffstage
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        label: Text(
                          _advancedOffstage ? 'Show' : 'Hide',
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed:
                            _isStressRunning ? null : _runRapidToggleStress,
                        icon: const Icon(Icons.flash_on),
                        label: Text(
                          _isStressRunning
                              ? 'Stressing...'
                              : 'Rapid Toggle Stress',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: _eventLog.isEmpty
                            ? null
                            : () => setState(_eventLog.clear),
                        child: const Text('Clear Log'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transition Callback Log (${_eventLog.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (_eventLog.isEmpty)
                          Text(
                            'Toggle or run stress test to see onChanged & onAnimationComplete events.',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          )
                        else
                          ..._eventLog.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Text(
                                entry,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                      ],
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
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
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
