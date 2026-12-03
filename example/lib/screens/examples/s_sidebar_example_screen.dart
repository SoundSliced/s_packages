import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SSidebarExampleScreen extends StatefulWidget {
  const SSidebarExampleScreen({super.key});

  @override
  State<SSidebarExampleScreen> createState() => _SSidebarExampleScreenState();
}

class _SSidebarExampleScreenState extends State<SSidebarExampleScreen> {
  int _selectedIndex = 1; // Start at Dashboard (index 1 after header)
  bool _isMinimized = false;
  int _parentRebuildCount = 0;
  String _floatingActionLog = 'None';

  // Live configuration options
  SideBarIndicatorStyle _indicatorStyle = SideBarIndicatorStyle.pill;
  SideBarMinimizeButtonStyle _minimizeButtonStyle =
      SideBarMinimizeButtonStyle.bottomRow;
  bool _showShadow = true;
  bool _hoverAnimation = true;
  bool _useCustomDecorations = false;

  @override
  void dispose() {
    if (SideBarController.isSideBarActive()) {
      SideBarController.deactivateSideBar();
    }
    super.dispose();
  }

  String _getCurrentPageTitle(int index) {
    if (index >= 0 && index < _sidebarItems.length) {
      return _sidebarItems[index].title;
    }
    return 'Dashboard';
  }

  List<SSideBarItem> get _sidebarItems => [
        SSideBarItem.header(title: 'Main Menu'),
        SSideBarItem(
          iconSelected: Icons.dashboard,
          iconUnselected: Icons.dashboard_outlined,
          title: 'Dashboard',
          tooltip: 'Dashboard Overview',
          badgeText: '3',
          badgeColor: Colors.green.shade400,
        ),
        SSideBarItem(
          iconSelected: Icons.analytics,
          iconUnselected: Icons.analytics_outlined,
          title: 'Analytics',
          tooltip: 'Reports and Metrics',
        ),
        SSideBarItem(
          iconSelected: Icons.message,
          iconUnselected: Icons.message_outlined,
          title: 'Messages',
          tooltip: 'Inbox',
          badgeText: '12',
          badgeColor: Colors.redAccent,
        ),
        SSideBarItem.divider(),
        SSideBarItem.header(title: 'Settings & System'),
        SSideBarItem(
          iconSelected: Icons.settings,
          iconUnselected: Icons.settings_outlined,
          title: 'Settings',
          tooltip: 'App Customization',
        ),
      ];

  Widget _buildExampleHeader() {
    return _isMinimized
        ? const SizedBox.shrink()
        : Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.flash_on, color: Colors.blue, size: 16),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'PRO PLAN ACTIVE',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          );
  }

  Widget _buildExampleFooter() {
    if (_isMinimized) {
      return Center(
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Colors.purple.shade400, Colors.blue.shade600],
            ),
          ),
          child: const Center(
            child: Text(
              'AR',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.purple.shade400, Colors.blue.shade600],
              ),
            ),
            child: const Center(
              child: Text(
                'AR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Alex Rivera',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'alex@company.com',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white60,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _activateFloatingSideBar(Offset position) {
    SideBarController.activateSideBar(
      sSideBar: SSideBar(
        sidebarItems: [
          SSideBarItem.header(title: 'Quick Options'),
          SSideBarItem(
            iconSelected: Icons.star_rounded,
            title: 'Favorites',
          ),
          SSideBarItem(
            iconSelected: Icons.help_center_rounded,
            title: 'Help & Support',
          ),
        ],
        onTapForAllTabButtons: (index) {
          if (!mounted) return;
          setState(() {
            _floatingActionLog = 'Popup item tapped: index $index';
          });
        },
        sideBarColor: const Color(0xFF13131A),
        selectedIconBackgroundColor: const Color(0xFF252538),
        selectedIconColor: Colors.purple.shade400,
        unselectedIconColor: const Color(0xFF7E7E9A),
        selectedTextColor: Colors.white,
        unSelectedTextColor: const Color(0xFF7E7E9A),
        indicatorStyle: SideBarIndicatorStyle.pill,
        sideBarHeight: 260,
      ),
      offset: Offset(
        (position.dx - 40).clamp(12.0, 200.0),
        (position.dy - 140).clamp(60.0, 320.0),
      ),
      useGlobalPosition: true,
      animateFromOffset: position,
      curve: Curves.easeOutBack,
      animationDuration: const Duration(milliseconds: 450),
      popFrameColor: Colors.blue.shade900,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompactScreen = MediaQuery.sizeOf(context).width < 600;

    final Decoration? customSelectedDeco = _useCustomDecorations
        ? BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade700, Colors.purple.shade700],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.shade500.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          )
        : null;

    final Decoration? customUnselectedDeco = _useCustomDecorations
        ? BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SSideBar Modern Showcase'),
      ),
      body: Row(
        children: [
          // Sidebar Container
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: SSideBar(
              sidebarItems: _sidebarItems,
              onTapForAllTabButtons: (index) {
                setState(() => _selectedIndex = index);
              },
              preSelectedItemIndex: 1,
              isMinimized: isCompactScreen ? true : false,
              minimizeButtonOnTap: (minimized) {
                setState(() => _isMinimized = minimized);
              },
              settingsDivider: false,
              sideBarColor: const Color(0xFF13131A),
              selectedIconBackgroundColor: const Color(0xFF252538),
              selectedIconColor: Colors.blue.shade400,
              unselectedIconColor: const Color(0xFF7E7E9A),
              selectedTextColor: Colors.white,
              unSelectedTextColor: const Color(0xFF7E7E9A),
              hoverColor: Colors.white.withValues(alpha: 0.05),
              splashColor: Colors.white.withValues(alpha: 0.1),
              borderRadius: 20,
              sideBarWidth: isCompactScreen ? 190 : 240,
              sideBarSmallWidth: 74,
              header: _buildExampleHeader(),
              footer: _buildExampleFooter(),
              indicatorStyle: _indicatorStyle,
              minimizeButtonStyle: _minimizeButtonStyle,
              showShadow: _showShadow,
              hoverAnimation: _hoverAnimation,
              selectedItemDecoration: customSelectedDeco,
              unselectedItemDecoration: customUnselectedDeco,
              logo: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade500,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    if (!_isMinimized && !isCompactScreen) ...[
                      const SizedBox(width: 10),
                      const Flexible(
                        child: Text(
                          'SoundSliced',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Right Configuration Panel (Scrollable ListView)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ===================== BASIC USES =====================
                const _SectionHeader(
                  title: 'Basic Uses',
                  subtitle:
                      'Interactive navigation, badges, headers, dividers & live selection',
                ),
                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer
                        .withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.primaryContainer,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Active Page: ${_getCurrentPageTitle(_selectedIndex)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Selected index: $_selectedIndex • Minimized: $_isMinimized',
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ===================== ADVANCED USES =====================
                const _SectionHeader(
                  title: 'Advanced Uses',
                  subtitle:
                      'Parent rebuild state preservation, styling controls & SideBarController floating overlay',
                ),
                const SizedBox(height: 10),

                // 1. Parent Rebuild Preservation Demo
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '1. Parent Rebuild State Preservation',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select another tab or toggle minimize on the sidebar, then trigger parent rebuilds. User selection and minimized state stay preserved.',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilledButton.tonalIcon(
                              icon: const Icon(Icons.refresh),
                              onPressed: () {
                                setState(() => _parentRebuildCount++);
                              },
                              label: const Text('Trigger Parent Rebuild'),
                            ),
                            Text(
                              'Rebuilds: $_parentRebuildCount',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 2. SideBarController (activateSideBar / deactivateSideBar / isSideBarActive)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: OnBuilder(
                      listenTo: SideBarController.getController(),
                      builder: () {
                        final isActive = SideBarController.isSideBarActive();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '2. SideBarController Floating Overlay',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  isActive
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  size: 18,
                                  color: isActive ? Colors.green : Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'SideBarController.isSideBarActive(): $isActive',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Last floating action: $_floatingActionLog',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                SButton(
                                  onTap: _activateFloatingSideBar,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.open_in_new_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'activateSideBar()',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: isActive
                                      ? () =>
                                          SideBarController.deactivateSideBar()
                                      : null,
                                  label: const Text('deactivateSideBar()'),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Dynamic Styling Controls
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildConfigCard(
                      title: 'Indicator Style',
                      child: DropdownButton<SideBarIndicatorStyle>(
                        value: _indicatorStyle,
                        isExpanded: true,
                        underline: const SizedBox(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _indicatorStyle = val);
                          }
                        },
                        items: SideBarIndicatorStyle.values.map((style) {
                          return DropdownMenuItem(
                            value: style,
                            child: Text(style.name),
                          );
                        }).toList(),
                      ),
                    ),
                    _buildConfigCard(
                      title: 'Minimize Button Style',
                      child: DropdownButton<SideBarMinimizeButtonStyle>(
                        value: _minimizeButtonStyle,
                        isExpanded: true,
                        underline: const SizedBox(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _minimizeButtonStyle = val);
                          }
                        },
                        items: SideBarMinimizeButtonStyle.values.map((style) {
                          return DropdownMenuItem(
                            value: style,
                            child: Text(style.name),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        dense: true,
                        title: const Text('Show Shadows'),
                        subtitle: const Text('Subtle drop shadow'),
                        value: _showShadow,
                        onChanged: (val) => setState(() => _showShadow = val),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Hover Animations'),
                        subtitle: const Text('Shift & scale on hover'),
                        value: _hoverAnimation,
                        onChanged: (val) =>
                            setState(() => _hoverAnimation = val),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Custom Item Decorations'),
                        subtitle:
                            const Text('Gradient & shadow on active item'),
                        value: _useCustomDecorations,
                        onChanged: (val) =>
                            setState(() => _useCustomDecorations = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigCard({required String title, required Widget child}) {
    final theme = Theme.of(context);
    return Container(
      width: 190,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          child,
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
