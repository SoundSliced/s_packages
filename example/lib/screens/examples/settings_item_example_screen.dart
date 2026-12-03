import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SettingsItemExampleScreen extends StatefulWidget {
  const SettingsItemExampleScreen({super.key});

  @override
  State<SettingsItemExampleScreen> createState() =>
      _SettingsItemExampleScreenState();
}

class _SettingsItemExampleScreenState extends State<SettingsItemExampleScreen> {
  // Basic state + callback verification counters
  bool _darkModeEnabled = false;
  int _darkModeOnChangeCount = 0;
  int _notificationsOnChangeCount = 0;
  int _aboutTapCount = 0;

  // Advanced expandable state
  bool _accountExpanded = false;
  int _expandedToggleCallbackCount = 0;
  final List<String> _dynamicRows = <String>[
    'Edit Profile',
    'Change Email',
    'Security & 2FA',
  ];

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addDynamicRow() {
    setState(() {
      _dynamicRows.add('Extra Option #${_dynamicRows.length + 1}');
    });
  }

  void _removeDynamicRow() {
    if (_dynamicRows.length <= 1) return;
    setState(() {
      _dynamicRows.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SettingsItem Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SettingsSectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Tap and switch items (controlled & uncontrolled) with live onChange counters verifying each tap fires exactly once.',
          ),
          const SizedBox(height: 12),
          SettingsItem(
            parameters: ExpandableParameters(
              prefixIcon: Icons.notifications,
              title: 'Notifications (Uncontrolled)',
              subtitle: 'Internal state via initialState: true',
              description: 'onChange calls: $_notificationsOnChangeCount',
              isSwitch: true,
              trailing: const Icon(Icons.info_outline, size: 18),
            ),
            initialState: true,
            onChange: (value) {
              setState(() => _notificationsOnChangeCount++);
            },
          ),
          const SizedBox(height: 12),
          SettingsItem(
            parameters: ExpandableParameters(
              prefixIcon: Icons.dark_mode,
              title: 'Dark Mode (Controlled)',
              subtitle: _darkModeEnabled ? 'Enabled' : 'Disabled',
              description:
                  'Single onChange callback count: $_darkModeOnChangeCount',
              isSwitch: true,
            ),
            isActive: _darkModeEnabled,
            onChange: (value) {
              setState(() {
                _darkModeEnabled = value;
                _darkModeOnChangeCount++;
              });
            },
          ),
          const SizedBox(height: 12),
          SettingsItem(
            parameters: ExpandableParameters(
              prefixIcon: Icons.info_outline,
              title: 'About App (Tap Item)',
              subtitle: 'Non-expandable button mode (isExpandeable: false)',
              description: 'Tap count: $_aboutTapCount',
              isExpandeable: false,
            ),
            onChange: (_) {
              setState(() => _aboutTapCount++);
              _showMessage('About tapped (#$_aboutTapCount)');
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Callback Verification (1 tap = +1 count)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'Notifications onChange: $_notificationsOnChangeCount  ·  Dark Mode onChange: $_darkModeOnChangeCount  ·  About taps: $_aboutTapCount',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SettingsSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'ExpandableParameters with onExpandedSectionToggle callback and dynamically changing expanded content height.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.tonalIcon(
                onPressed: _addDynamicRow,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Row'),
              ),
              OutlinedButton.icon(
                onPressed: _dynamicRows.length > 1 ? _removeDynamicRow : null,
                icon: const Icon(Icons.remove, size: 18),
                label: const Text('Remove Row'),
              ),
              Chip(
                label: Text(
                  'Rows: ${_dynamicRows.length} · Toggles: $_expandedToggleCallbackCount',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SettingsItem(
            parameters: ExpandableParameters(
              prefixIcon: Icons.account_circle,
              title: 'Account Settings',
              subtitle: '${_dynamicRows.length} dynamic items inside',
              description:
                  'Tap header to expand; add/remove rows above to verify dynamic height recalculation.',
              isExpandeable: true,
              trailing: Text(
                _accountExpanded ? 'Open' : 'Closed',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
              onExpandedSectionToggle: () {
                setState(() => _expandedToggleCallbackCount++);
              },
              expandedWidget: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < _dynamicRows.length; i++)
                    InkWell(
                      onTap: () => _showMessage('${_dynamicRows[i]} tapped'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 6,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.tune,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _dynamicRows[i],
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            isActive: _accountExpanded,
            onChange: (value) {
              setState(() => _accountExpanded = value);
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader({required this.title, required this.subtitle});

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
