import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SSwitcherExampleScreen extends StatefulWidget {
  const SSwitcherExampleScreen({super.key});

  @override
  State<SSwitcherExampleScreen> createState() => _SSwitcherExampleScreenState();
}

class _SSwitcherExampleScreenState extends State<SSwitcherExampleScreen> {
  int _basicCount = 5;
  int _zoomPercent = 100;
  int _priorityIndex = 1;
  static const List<String> _priorities = ['Low', 'Normal', 'High', 'Urgent'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SSwitcher Example')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '1. Basic Use',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SSwitcher(
            title: 'Quantity',
            titleTooltip: 'Adjust item count (0–10)',
            value: '$_basicCount',
            suffixText: 'items',
            enableDecrement: _basicCount > 0,
            enableIncrement: _basicCount < 10,
            onDecrement: () => setState(() => _basicCount--),
            onIncrement: () => setState(() => _basicCount++),
          ),
          const SizedBox(height: 24),
          const Text(
            '2. Advanced — Custom Min Width, Icons & Styling',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SSwitcher(
            title: 'Zoom',
            value: '$_zoomPercent%',
            valueMinWidth: 64,
            decrementIcon: Icons.zoom_out,
            incrementIcon: Icons.zoom_in,
            iconColor: scheme.primary,
            enableDecrement: _zoomPercent > 50,
            enableIncrement: _zoomPercent < 200,
            onDecrement: () => setState(() => _zoomPercent -= 10),
            onIncrement: () => setState(() => _zoomPercent += 10),
            containerDecoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
            ),
            customSuffix: TextButton(
              onPressed: () => setState(() => _zoomPercent = 100),
              child: const Text('Reset'),
            ),
          ),
          const SizedBox(height: 16),
          SSwitcher(
            customPrefix: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.flag_outlined, size: 18),
                SizedBox(width: 6),
                Text('Priority', style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            value: _priorities[_priorityIndex],
            valueMinWidth: 80,
            decrementIcon: Icons.chevron_left,
            incrementIcon: Icons.chevron_right,
            enableDecrement: _priorityIndex > 0,
            enableIncrement: _priorityIndex < _priorities.length - 1,
            onDecrement: () => setState(() => _priorityIndex--),
            onIncrement: () => setState(() => _priorityIndex++),
          ),
        ],
      ),
    );
  }
}
