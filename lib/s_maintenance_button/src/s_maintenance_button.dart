import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

/// Debug-only maintenance toggle button with optional confirmation dialog.
///
/// This widget is hidden in release mode and is intended for internal/testing
/// workflows where maintenance state needs to be toggled quickly.
class SMaintenanceButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool isOnMaintenance;
  final Color? activeColor;
  final Color? nonActiveColor;

  /// Custom icon to display instead of the default build icon.
  final Widget? icon;

  /// When true, shows a confirmation dialog before toggling maintenance.
  final bool showConfirmation;

  /// Custom message for the confirmation dialog.
  final String? confirmationMessage;

  const SMaintenanceButton({
    super.key,
    this.onTap,
    this.isOnMaintenance = false,
    this.activeColor,
    this.nonActiveColor,
    this.icon,
    this.showConfirmation = false,
    this.confirmationMessage,
  });

  void _handleTap(BuildContext context) {
    if (showConfirmation) {
      final String id =
          'smaintenance_confirm_${DateTime.now().microsecondsSinceEpoch}';
      Modal.show(
        context: context,
        id: id,
        modalType: ModalType.dialog,
        isDismissable: true,
        blockBackgroundInteraction: true,
        barrierColor: Colors.black54,
        builder: ([_]) => AlertDialog(
          title: const Text('Confirm'),
          content: Text(
            confirmationMessage ??
                (isOnMaintenance
                    ? 'Disable maintenance mode?'
                    : 'Enable maintenance mode?'),
          ),
          actions: [
            TextButton(
              onPressed: () => Modal.dismissById(id),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Modal.dismissById(id);
                onTap?.call();
              },
              child: const Text('Confirm'),
            ),
          ],
        ),
      );
    } else {
      onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kReleaseMode) {
      return SizedBox.shrink();
    }

    final activeColor = this.activeColor ?? Colors.red;

    return SDisabled(
      isDisabled: kReleaseMode,
      child: SButton(
        onTap: (position) => _handleTap(context),
        child: SizedBox(
          height: 23,
          width: 23,
          child: Glow2(
            key: ValueKey(
              '${isOnMaintenance}_${this.activeColor}_$nonActiveColor',
            ),
            glowColor: !isOnMaintenance ? Colors.transparent : activeColor,
            glowRadiusFactor: !isOnMaintenance ? 0 : 0.5,
            duration: 2.sec,
            animate: isOnMaintenance,
            repeat: true,
            glowCount: 2,
            startDelay: 0.2.sec,
            curve: Curves.easeInOut,
            child: CircleButton(
              clickAreaMargin: 0.allPad,
              backgroundColor: !isOnMaintenance
                  ? Colors.white
                  : activeColor.lighten(0.25),
              tapColor: Colors.white70,
              iconPadding: 0.allPad,
              size: 20,
              icon:
                  icon ??
                  Icon(
                    Icons.build_circle_rounded,
                    color:
                        (isOnMaintenance
                                ? activeColor.darken(0.15)
                                : (nonActiveColor ?? Colors.blue.shade900))
                            .withValues(alpha: 1),
                    size: 20,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
