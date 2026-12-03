import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SBannerExampleScreen extends StatefulWidget {
  const SBannerExampleScreen({super.key});

  @override
  State<SBannerExampleScreen> createState() => _SBannerExampleScreenState();
}

class _SBannerExampleScreenState extends State<SBannerExampleScreen> {
  bool _isActive = true;
  bool _animateVisibility = true;
  bool _clipToChild = true;
  double _elevation = 6.0;
  SBannerPosition _position = SBannerPosition.topRight;
  Color _bannerColor = Colors.red;

  static const List<({String label, SBannerPosition pos})> _positions = [
    (label: 'Top Right', pos: SBannerPosition.topRight),
    (label: 'Top Left', pos: SBannerPosition.topLeft),
    (label: 'Bottom Right', pos: SBannerPosition.bottomRight),
    (label: 'Bottom Left', pos: SBannerPosition.bottomLeft),
  ];

  static const List<({String name, Color color})> _colorChoices = [
    (name: 'Red', color: Colors.red),
    (name: 'Indigo', color: Colors.indigo),
    (name: 'Teal', color: Colors.teal),
    (name: 'Amber', color: Colors.deepOrange),
  ];

  void _showTappedSnackBar(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label banner tapped!'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SBanner Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===================== BASIC USES =====================
          const _SectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Corner ribbon banner with tap callback and position selector',
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SBanner(
                    bannerPosition: _position,
                    isActive: true,
                    bannerColor: Colors.red,
                    onTap: () => _showTappedSnackBar('Basic NEW'),
                    bannerContent: const Text(
                      'NEW',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    child: Container(
                      width: 220,
                      height: 110,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Product Card\n(Tap the ribbon)',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: _positions.map((item) {
                      return ChoiceChip(
                        label: Text(item.label),
                        selected: _position == item.pos,
                        onSelected: (_) => setState(() => _position = item.pos),
                      );
                    }).toList(),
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
                'Animated visibility toggle, circular/arc banner, custom colors, gradient & elevation',
          ),
          const SizedBox(height: 12),

          // Controls Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('isActive'),
                    subtitle: Text(
                      _isActive ? 'Banner visible' : 'Banner hidden',
                    ),
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('animateVisibility'),
                    subtitle: const Text(
                      'Smoothly fade in/out when isActive changes',
                    ),
                    value: _animateVisibility,
                    onChanged: (v) => setState(() => _animateVisibility = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('clipBannerToChild'),
                    value: _clipToChild,
                    onChanged: (v) => setState(() => _clipToChild = v),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Elevation: ${_elevation.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Slider(
                    value: _elevation,
                    min: 0,
                    max: 16,
                    divisions: 16,
                    onChanged: (v) => setState(() => _elevation = v),
                  ),
                  const Text(
                    'Banner Color',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: _colorChoices.map((choice) {
                      return ChoiceChip(
                        label: Text(choice.name),
                        selected: _bannerColor == choice.color,
                        onSelected: (_) =>
                            setState(() => _bannerColor = choice.color),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 1. Animated Visibility + Custom Color & Elevation
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    '1. Animated Visibility + Custom Color & Elevation',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 14),
                  SBanner(
                    bannerPosition: _position,
                    isActive: _isActive,
                    animateVisibility: _animateVisibility,
                    animationDuration: const Duration(milliseconds: 350),
                    clipBannerToChild: _clipToChild,
                    bannerColor: _bannerColor,
                    elevation: _elevation,
                    onTap: () => _showTappedSnackBar('Animated Custom'),
                    bannerContent: const Text(
                      'PRO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    child: Container(
                      width: 220,
                      height: 110,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.blue.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Text('Toggle isActive above'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Gradient Ribbon Banner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    '2. Gradient Banner with Icon',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 14),
                  SBanner(
                    bannerPosition: _position,
                    isActive: _isActive,
                    animateVisibility: _animateVisibility,
                    elevation: _elevation,
                    clipBannerToChild: _clipToChild,
                    gradient: const LinearGradient(
                      colors: [Colors.purple, Colors.deepPurpleAccent],
                    ),
                    bannerContent: Icon(
                      Icons.star,
                      color: Colors.amber.shade200,
                      size: 18,
                    ),
                    child: Container(
                      width: 220,
                      height: 110,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.purple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Featured Gradient Item'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Circular / Arc Banner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    '3. Circular / Arc Banner (isChildCircular: true)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 14),
                  SBanner(
                    bannerPosition: _position,
                    isActive: _isActive,
                    animateVisibility: _animateVisibility,
                    isChildCircular: true,
                    elevation: _elevation,
                    bannerColor: Colors.orange.shade700,
                    onTap: () => _showTappedSnackBar('Circular HOT'),
                    bannerContent: const Text(
                      'HOT',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                    child: Container(
                      width: 140,
                      height: 140,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person,
                        size: 64,
                        color: colorScheme.onSecondaryContainer,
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
