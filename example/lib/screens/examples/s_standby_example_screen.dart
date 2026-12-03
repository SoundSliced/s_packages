import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SStandbyExampleScreen extends StatefulWidget {
  const SStandbyExampleScreen({super.key});

  @override
  State<SStandbyExampleScreen> createState() => _SStandbyExampleScreenState();
}

class _SStandbyExampleScreenState extends State<SStandbyExampleScreen> {
  bool _isBusy = false;
  String _lastResult = 'No operations yet';
  int _autoDismissMs = 1200;
  final List<String> _eventLog = <String>[];

  void _log(String entry) {
    if (!mounted) return;
    setState(() {
      _eventLog.insert(0, entry);
      if (_eventLog.length > 10) {
        _eventLog.removeRange(10, _eventLog.length);
      }
    });
  }

  void _handleDismiss(
    String label, {
    bool? wasSuccessful,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!mounted) return;

    final String message;
    if (wasSuccessful == true) {
      message = '$label: Success';
    } else if (wasSuccessful == false) {
      message = '$label: Error (${error.toString()})';
    } else {
      message = '$label: Cancelled before completion';
    }

    setState(() {
      _isBusy = false;
      _lastResult = message;
    });
    _log(message);
  }

  void _runBasicSuccess() {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    SStandby.show<void>(
      future: Future<void>.delayed(const Duration(seconds: 2)),
      id: 'basic_success',
      title: 'Loading data... (tap outside to cancel)',
      isDismissible: true,
      onCancel: () => _log('basic_success: onCancel fired'),
      onDismissed: ({wasSuccessful, error, stackTrace}) => _handleDismiss(
        'Basic Success',
        wasSuccessful: wasSuccessful,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  void _runBasicError() {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    SStandby.show<void>(
      future: Future<void>.delayed(
        const Duration(seconds: 2),
        () => throw Exception('Network timeout'),
      ),
      id: 'basic_error',
      title: 'Fetching...',
      isDismissible: true,
      onDismissed: ({wasSuccessful, error, stackTrace}) => _handleDismiss(
        'Basic Error',
        wasSuccessful: wasSuccessful,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  void _runLockedWithErrorBuilder() {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    SStandby.show<void>(
      future: Future<void>.delayed(
        const Duration(seconds: 2),
        () => throw StateError('Payment gateway rejected request'),
      ),
      id: 'locked_error_demo',
      title: 'Locked barrier (cannot dismiss while loading)...',
      isDismissible: false,
      errorBuilder: (context, error, stackTrace) {
        final scheme = Theme.of(context).colorScheme;
        return Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.errorContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.error, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, color: scheme.error, size: 32),
              const SizedBox(height: 8),
              Text(
                'Locked Operation Failed',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: scheme.onErrorContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$error',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onErrorContainer,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => SStandby.dismiss('locked_error_demo'),
                child: const Text('Acknowledge & Close'),
              ),
            ],
          ),
        );
      },
      onDismissed: ({wasSuccessful, error, stackTrace}) => _handleDismiss(
        'Locked Error',
        wasSuccessful: wasSuccessful,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  void _runSuccessAutoDismiss() {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    SStandby.show<void>(
      future: Future<void>.delayed(const Duration(milliseconds: 1400)),
      id: 'success_auto_dismiss',
      title: 'Saving changes...',
      isDismissible: true,
      successAutoDismissAfter: Duration(milliseconds: _autoDismissMs),
      successBuilder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.tertiary, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: scheme.tertiary, size: 28),
              const SizedBox(width: 10),
              Text(
                'Saved! Closing in ${_autoDismissMs}ms',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
      onDismissed: ({wasSuccessful, error, stackTrace}) => _handleDismiss(
        'Auto-Dismiss Success',
        wasSuccessful: wasSuccessful,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  void _runRapidReshowSameId() {
    const sharedId = 'rapid_reuse_id';
    setState(() => _isBusy = true);
    _log('Rapid re-show: launching call #1 with id="$sharedId"');

    SStandby.show<void>(
      future: Future<void>.delayed(const Duration(seconds: 3)),
      id: sharedId,
      title: 'Attempt #1 (will be superseded)...',
      isDismissible: false,
      onDismissed: ({wasSuccessful, error, stackTrace}) => _log(
        'Call #1 dismissed (wasSuccessful=$wasSuccessful)',
      ),
    );

    Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _log('Rapid re-show: launching call #2 with SAME id="$sharedId"');
      SStandby.show<void>(
        future: Future<void>.delayed(const Duration(milliseconds: 1200)),
        id: sharedId,
        title: 'Attempt #2 (active replacement)...',
        isDismissible: false,
        successAutoDismissAfter: const Duration(milliseconds: 700),
        successBuilder: (context) => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Attempt #2 Completed Cleanly!',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        onDismissed: ({wasSuccessful, error, stackTrace}) => _handleDismiss(
          'Rapid Re-show #2',
          wasSuccessful: wasSuccessful,
          error: error,
          stackTrace: stackTrace,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SStandby Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _StandbySectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Dismissible waiting overlays that wrap a Future and report success, error, or cancellation.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    onPressed: _isBusy ? null : _runBasicSuccess,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Run Basic Success (2s, Dismissible)'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _isBusy ? null : _runBasicError,
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                    ),
                    icon: const Icon(Icons.error_outline),
                    label: const Text('Run Basic Error (2s)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _StandbySectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Locked non-dismissible barrier with custom errorBuilder, successAutoDismissAfter, and rapid same-id replacement.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _isBusy ? null : _runLockedWithErrorBuilder,
                    icon: const Icon(Icons.lock),
                    label: const Text('isDismissible: false + errorBuilder'),
                  ),
                  const SizedBox(height: 12),
                  Text('successAutoDismissAfter: ${_autoDismissMs}ms'),
                  Slider(
                    value: _autoDismissMs.toDouble(),
                    min: 400,
                    max: 3000,
                    divisions: 13,
                    label: '${_autoDismissMs}ms',
                    onChanged: (v) =>
                        setState(() => _autoDismissMs = v.round()),
                  ),
                  FilledButton.icon(
                    onPressed: _isBusy ? null : _runSuccessAutoDismiss,
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.tertiary,
                      foregroundColor: colorScheme.onTertiary,
                    ),
                    icon: const Icon(Icons.timer_outlined),
                    label: const Text('Success + Auto Dismiss'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _isBusy ? null : _runRapidReshowSameId,
                    icon: const Icon(Icons.replay_circle_filled_outlined),
                    label: const Text('Rapid Re-show with Same ID'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _isBusy ? Icons.hourglass_top : Icons.check_circle,
                      size: 18,
                      color: _isBusy ? Colors.orange : Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isBusy ? 'Busy...' : 'Ready',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    if (_eventLog.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(_eventLog.clear),
                        child: const Text('Clear'),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Last result: $_lastResult'),
                if (_eventLog.isNotEmpty) ...[
                  const Divider(height: 16),
                  ..._eventLog.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '• $e',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StandbySectionHeader extends StatelessWidget {
  const _StandbySectionHeader({required this.title, required this.subtitle});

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
