import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SMaintenanceButtonExampleScreen extends StatefulWidget {
  const SMaintenanceButtonExampleScreen({super.key});

  @override
  State<SMaintenanceButtonExampleScreen> createState() =>
      _SMaintenanceButtonExampleScreenState();
}

class _SMaintenanceButtonExampleScreenState
    extends State<SMaintenanceButtonExampleScreen> {
  bool _basicMaintenance = false;
  bool _liveMaintenance = false;
  int _toggleCount = 0;

  void _toggleBasic() {
    setState(() {
      _basicMaintenance = !_basicMaintenance;
      _toggleCount++;
    });
  }

  void _toggleLive() {
    setState(() {
      _liveMaintenance = !_liveMaintenance;
      _toggleCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SMaintenanceButton Example'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SMaintenanceButton(
              isOnMaintenance: _basicMaintenance,
              onTap: _toggleBasic,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Basic Uses',
            subtitle: 'Debug/profile-only maintenance toggle (also in AppBar)',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Tap the button below or in the AppBar to toggle maintenance mode.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Transform.scale(
                    scale: 2.4,
                    child: SMaintenanceButton(
                      isOnMaintenance: _basicMaintenance,
                      onTap: _toggleBasic,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Chip(
                    avatar: Icon(
                      _basicMaintenance
                          ? Icons.warning_amber
                          : Icons.check_circle,
                      color: _basicMaintenance ? Colors.red : Colors.green,
                      size: 18,
                    ),
                    label: Text(
                      _basicMaintenance ? 'MAINTENANCE ON' : 'NORMAL MODE',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'Smooth live Glow2 state switching, confirmation dialog & custom colors',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),

          // Live isOnMaintenance state switching without Glow2 teardown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live isOnMaintenance Switching',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Toggle externally to observe smooth Glow2 transitions '
                    'without widget teardown, or tap the button for confirmation.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('isOnMaintenance'),
                    subtitle: Text(
                      _liveMaintenance
                          ? 'Active — pulsing Glow2 ripple'
                          : 'Inactive — calm idle state',
                    ),
                    value: _liveMaintenance,
                    onChanged: (v) => setState(() {
                      _liveMaintenance = v;
                      _toggleCount++;
                    }),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Transform.scale(
                      scale: 2.5,
                      child: SMaintenanceButton(
                        isOnMaintenance: _liveMaintenance,
                        activeColor: theme.colorScheme.error,
                        nonActiveColor: theme.colorScheme.primary,
                        icon: const Icon(Icons.engineering, size: 18),
                        showConfirmation: true,
                        confirmationMessage:
                            'Toggle live maintenance state now?',
                        onTap: _toggleLive,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Total state changes: $_toggleCount',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Custom active/inactive color pairs
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom Active / Inactive Colors',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'All variants stay in sync with the live switch above.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ColorVariant(
                        label: 'Amber / Slate',
                        child: SMaintenanceButton(
                          isOnMaintenance: _liveMaintenance,
                          activeColor: Colors.amber.shade800,
                          nonActiveColor: Colors.blueGrey,
                          onTap: _toggleLive,
                        ),
                      ),
                      _ColorVariant(
                        label: 'Purple / Teal',
                        child: SMaintenanceButton(
                          isOnMaintenance: _liveMaintenance,
                          activeColor: Colors.purple,
                          nonActiveColor: Colors.teal,
                          onTap: _toggleLive,
                        ),
                      ),
                      _ColorVariant(
                        label: 'Pink / Indigo',
                        child: SMaintenanceButton(
                          isOnMaintenance: _liveMaintenance,
                          activeColor: Colors.pink,
                          nonActiveColor: Colors.indigo,
                          onTap: _toggleLive,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorVariant extends StatelessWidget {
  final String label;
  final Widget child;

  const _ColorVariant({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Transform.scale(scale: 1.8, child: child),
        const SizedBox(height: 16),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
