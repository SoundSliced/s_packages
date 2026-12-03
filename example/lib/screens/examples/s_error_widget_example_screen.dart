import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SErrorWidgetExampleScreen extends StatefulWidget {
  const SErrorWidgetExampleScreen({super.key});

  @override
  State<SErrorWidgetExampleScreen> createState() =>
      _SErrorWidgetExampleScreenState();
}

class _SErrorWidgetExampleScreenState extends State<SErrorWidgetExampleScreen> {
  int _retryCount = 0;
  bool _useCustomTheme = false;

  void _onRetry() {
    setState(() => _retryCount++);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Retry attempt #$_retryCount triggered'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SErrorWidget Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _ErrorSectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Minimal error display with default warning icon, header, and exception text.',
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: const SErrorWidget(
              headerText: 'Something Went Wrong',
              exceptionText: 'Unable to load the requested resource.',
            ),
          ),
          const SizedBox(height: 24),
          const _ErrorSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Retry action, error code + expandable stack trace, copy button, custom styling, and unbounded ListView embedding.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '1. Retry Action + Error Code + Stack Trace',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(label: Text('Retries: $_retryCount')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SErrorWidget(
                      headerText: 'Server Error',
                      errorCode: 'ERR_503',
                      exceptionText:
                          'The upstream service is temporarily unavailable. Tap Retry to try again.',
                      stackTrace: '#0  ApiClient.fetch (api_client.dart:84)\n'
                          '#1  FeedRepository.load (feed_repo.dart:41)\n'
                          '#2  main (main.dart:12)',
                      showCopyButton: true,
                      onRetry: _onRetry,
                      retryText: 'Retry Request',
                      actions: [
                        TextButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Diagnostic report sent'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.bug_report_outlined,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Report Issue',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('2. Custom Icon & Color Palette'),
                    subtitle: const Text(
                      'Toggle between Error palette and Offline Primary palette',
                    ),
                    value: _useCustomTheme,
                    onChanged: (v) => setState(() => _useCustomTheme = v),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SErrorWidget(
                      icon: Icon(
                        _useCustomTheme
                            ? Icons.wifi_off_rounded
                            : Icons.cloud_off_rounded,
                        size: 52,
                        color: _useCustomTheme
                            ? colorScheme.onPrimary
                            : colorScheme.onError,
                      ),
                      headerText:
                          _useCustomTheme ? 'Offline Mode' : 'Connection Lost',
                      exceptionText: _useCustomTheme
                          ? 'You are currently offline. Changes will sync once reconnected.'
                          : 'Could not reach the server. Check your network connection.',
                      backgroundColor: _useCustomTheme
                          ? colorScheme.primary
                          : colorScheme.error,
                      headerTextStyle: TextStyle(
                        color: _useCustomTheme
                            ? colorScheme.onPrimary
                            : colorScheme.onError,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                      exceptionTextStyle: TextStyle(
                        color: _useCustomTheme
                            ? colorScheme.onPrimary
                            : colorScheme.onError,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '3. Unbounded ListView Safety Check',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            'Below, SErrorWidget is placed directly inside this scrollable ListView without a fixed-height parent to verify it never throws an unbounded-height layout error:',
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SErrorWidget(
              headerText: 'Embedded Safely in ListView',
              exceptionText:
                  'Renders cleanly with intrinsic height inside an unbounded vertical scroll view.',
              backgroundColor: Colors.indigo.shade700,
              headerTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              exceptionTextStyle: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
              onRetry: _onRetry,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.check_circle, color: colorScheme.primary),
              title: const Text('Scrollable item below SErrorWidget'),
              subtitle: const Text('Layout remains healthy with zero overflow'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorSectionHeader extends StatelessWidget {
  const _ErrorSectionHeader({required this.title, required this.subtitle});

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
