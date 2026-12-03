import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SSyncScrollControllerExampleScreen extends StatefulWidget {
  const SSyncScrollControllerExampleScreen({super.key});

  @override
  State<SSyncScrollControllerExampleScreen> createState() =>
      _SSyncScrollControllerExampleScreenState();
}

class _SSyncScrollControllerExampleScreenState
    extends State<SSyncScrollControllerExampleScreen> {
  late final SyncScrollControllerGroup _group;
  late final ScrollController _headerController;
  late final ScrollController _row1Controller;
  late final ScrollController _row2Controller;
  double _currentOffset = 0;

  @override
  void initState() {
    super.initState();
    _group = SyncScrollControllerGroup();
    _headerController = _group.addAndGet();
    _row1Controller = _group.addAndGet();
    _row2Controller = _group.addAndGet();
    _group.addOffsetChangedListener(_onOffsetChanged);
  }

  void _onOffsetChanged() {
    if (!mounted) return;
    setState(() => _currentOffset = _group.offset);
  }

  @override
  void dispose() {
    _group.removeOffsetChangedListener(_onOffsetChanged);
    _headerController.dispose();
    _row1Controller.dispose();
    _row2Controller.dispose();
    super.dispose();
  }

  Widget _buildStrip(String label, ScrollController controller, Color tint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        SizedBox(
          height: 54,
          child: ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            itemCount: 24,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) => Container(
              width: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Col ${index + 1}'),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SSyncScrollController Example')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'Synced Offset: ${_currentOffset.toStringAsFixed(1)} px'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => _group.animateTo(
                          0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),
                        child: const Text('Start'),
                      ),
                      FilledButton.tonal(
                        onPressed: () => _group.animateTo(
                          600,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOut,
                        ),
                        child: const Text('Jump 600px'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '1. Basic Synchronized Horizontal Strips',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildStrip(
              'Header Strip', _headerController, scheme.primaryContainer),
          const SizedBox(height: 12),
          _buildStrip('Body Row 1', _row1Controller, scheme.secondaryContainer),
          const SizedBox(height: 12),
          _buildStrip('Body Row 2', _row2Controller, scheme.tertiaryContainer),
        ],
      ),
    );
  }
}
