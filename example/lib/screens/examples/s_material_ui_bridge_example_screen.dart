// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SMaterialUiBridgeExampleScreen extends StatefulWidget {
  const SMaterialUiBridgeExampleScreen({super.key});

  @override
  State<SMaterialUiBridgeExampleScreen> createState() =>
      _SMaterialUiBridgeExampleScreenState();
}

class _SMaterialUiBridgeExampleScreenState
    extends State<SMaterialUiBridgeExampleScreen> {
  Color _seedColor = Colors.deepPurple;
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    final legacyTheme = legacy.ThemeData(
      colorScheme: legacy.ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: _dark ? Brightness.dark : Brightness.light,
      ),
      useMaterial3: true,
    );
    final mappedA = SMaterialUiBridge.mapLegacyTheme(legacyTheme);
    final mappedB = SMaterialUiBridge.mapLegacyTheme(legacyTheme);

    return Scaffold(
      appBar: AppBar(title: const Text('SMaterialUiBridge Example')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '1. Basic Legacy Theme → material_ui Bridge',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final color in [
                Colors.deepPurple,
                Colors.teal,
                Colors.orange,
                Colors.indigo,
              ])
                ChoiceChip(
                  label: Text(color == Colors.deepPurple
                      ? 'Purple'
                      : color == Colors.teal
                          ? 'Teal'
                          : color == Colors.orange
                              ? 'Orange'
                              : 'Indigo'),
                  selected: _seedColor == color,
                  onSelected: (_) => setState(() => _seedColor = color),
                ),
              FilterChip(
                label: const Text('Dark Mode'),
                selected: _dark,
                onSelected: (v) => setState(() => _dark = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '2. Advanced — Expando Theme Memoization Verification',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Memoized identical(mappedA, mappedB): ${identical(mappedA, mappedB)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text('Mapped brightness: ${mappedA.brightness.name}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _swatch('Primary', mappedA.colorScheme.primary),
                      const SizedBox(width: 8),
                      _swatch('Secondary', mappedA.colorScheme.secondary),
                      const SizedBox(width: 8),
                      _swatch('Surface', mappedA.colorScheme.surface),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _swatch(String label, Color color) {
    return Expanded(
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
          ),
        ),
      ),
    );
  }
}
