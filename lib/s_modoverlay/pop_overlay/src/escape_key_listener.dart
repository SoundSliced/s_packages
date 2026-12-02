/// Escape Key Listener for Pop Overlays & Modals
///
/// This file implements global escape key handling for `s_modoverlay`
/// (both `PopOverlay` and `Modal`).
/// It provides reliable dismissal of the topmost dismissible overlay via the
/// Escape key without requiring focus management or complex widget hierarchies.
library;

import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

/// Simple, reliable escape key handler that works globally without focus dependencies.
///
/// NOTE: This is auto-installed by `PopOverlay` and `Modal` (via
/// [ensureGlobalHandler]), so manual wrapping is optional. If mounted explicitly
/// in the widget tree, duplicate handler execution is automatically prevented.
class EscapeKeyHandler extends StatefulWidget {
  final Widget child;
  final Function? onKeyEvent;
  final LogicalKeyboardKey? dismissKey;
  final bool enableVisualDebug;

  const EscapeKeyHandler({
    super.key,
    required this.child,
    this.dismissKey,
    this.onKeyEvent,
    this.enableVisualDebug = false,
  });

  static bool _globalHandlerInstalled = false;
  static int _mountedWidgetCount = 0;

  /// Ensures a single global Escape key handler is attached to
  /// [HardwareKeyboard] even when no [EscapeKeyHandler] widget is mounted.
  static void ensureGlobalHandler() {
    if (_globalHandlerInstalled) return;
    _globalHandlerInstalled = true;
    HardwareKeyboard.instance.addHandler(_globalHardwareHandler);
  }

  /// Removes the fallback global handler (useful for test teardown).
  static void removeGlobalHandler() {
    if (!_globalHandlerInstalled) return;
    _globalHandlerInstalled = false;
    HardwareKeyboard.instance.removeHandler(_globalHardwareHandler);
  }

  static bool _globalHardwareHandler(KeyEvent event) {
    // If an EscapeKeyHandler widget is mounted, let it handle the key so
    // custom dismissKey/onKeyEvent/enableVisualDebug are respected without
    // double-firing.
    if (_mountedWidgetCount > 0) return false;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        event is! KeyRepeatEvent) {
      if (SContextMenu.hasAnyOpenMenus == true) {
        return false;
      }
      return dismissTopmostOverlay();
    }
    return false;
  }

  /// Dismisses the topmost visible, non-exiting overlay (`PopOverlay` or `Modal`)
  /// in activation order.
  ///
  /// Returns `true` if an active overlay/modal was present and handled the
  /// Escape key (even if that topmost overlay disallows Escape dismissal,
  /// preventing the keypress from leaking to layers underneath).
  static bool dismissTopmostOverlay() {
    if (OverlayInterleaveManager.enabled &&
        OverlayInterleaveManager.layers.isNotEmpty) {
      final layers = OverlayInterleaveManager.layers;
      for (var i = layers.length - 1; i >= 0; i--) {
        final layer = layers[i];
        if (!layer.isVisible || layer.isExiting) continue;
        if (layer.id.startsWith('snackbar:')) continue;

        if (layer.id.startsWith('pop:')) {
          final popId = layer.id.substring(4);
          final overlay = PopOverlay.getActiveById(popId);
          if (overlay == null) continue;
          if (PopOverlay.invisibleController.state.contains(overlay.id)) {
            continue;
          }
          if (overlay.shouldDismissOnEscapeKey) {
            PopOverlay.dismissPop(overlay.id);
          }
          return true;
        }

        if (layer.id.startsWith('dialog:') ||
            layer.id.startsWith('sheet:') ||
            layer.id.startsWith('custom:')) {
          if (Modal.handleEscapeKeyForLayer(layer.id)) {
            return true;
          }
        }
      }
    }

    // Fallback for non-interleaved mode (or when no interleaved layer matched).
    if (PopOverlay.isActive) {
      final overlays = PopOverlay.controller.state;
      for (var i = overlays.length - 1; i >= 0; i--) {
        final overlay = overlays[i];
        if (PopOverlay.invisibleController.state.contains(overlay.id)) {
          continue;
        }
        if (overlay.shouldDismissOnEscapeKey) {
          PopOverlay.dismissPop(overlay.id);
        }
        return true;
      }
    }

    if (Modal.isActive) {
      return Modal.handleEscapeKey();
    }

    return false;
  }

  @override
  State<EscapeKeyHandler> createState() => _EscapeKeyHandlerState();
}

class _EscapeKeyHandlerState extends State<EscapeKeyHandler> {
  late final LogicalKeyboardKey _effectiveKey;

  @override
  void initState() {
    super.initState();
    _effectiveKey = widget.dismissKey ?? LogicalKeyboardKey.escape;
    EscapeKeyHandler._mountedWidgetCount++;
    HardwareKeyboard.instance.addHandler(_hardwareHandler);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_hardwareHandler);
    if (EscapeKeyHandler._mountedWidgetCount > 0) {
      EscapeKeyHandler._mountedWidgetCount--;
    }
    super.dispose();
  }

  bool _handleDismiss() {
    widget.onKeyEvent?.call();
    return EscapeKeyHandler.dismissTopmostOverlay();
  }

  bool _hardwareHandler(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == _effectiveKey &&
        event is! KeyRepeatEvent) {
      if (SContextMenu.hasAnyOpenMenus == true) {
        return false;
      }

      final handled = _handleDismiss();

      if (handled && widget.enableVisualDebug) {
        _showKeyDebug(event.logicalKey.keyLabel);
      }

      return handled;
    }
    return false;
  }

  void _showKeyDebug(String keyName) {
    PopOverlay.addPop(
      PopOverlayContent(
        id: 'ek_debug_key_${DateTime.now().millisecondsSinceEpoch}',
        duration: const Duration(milliseconds: 800),
        shouldDismissOnBackgroundTap: false,
        shouldAnimatePopup: false,
        widget: Align(
          alignment: Alignment.topRight,
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: Text(
              '🎯 $keyName',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
