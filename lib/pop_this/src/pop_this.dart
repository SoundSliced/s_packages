import 'dart:ui';

import 'package:circular_countdown_timer/circular_countdown_timer.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

//****************************************** */
///            PUBLIC FUNCTIONS            ///
///******************************************* */

/// A utility class for displaying popup overlays and toast-like notifications.
///
/// [PopThis] provides methods to show customizable popup widgets on top of your
/// app, with support for animations, timers, navigation history, and styling
/// options. Layers are routed through [OverlayInterleaveManager] so they
/// interleave cleanly with `s_modoverlay` (`Modal` and `PopOverlay`).
class PopThis {
  /// Creates a new instance of [PopThis].
  ///
  /// This class is designed to be used with static methods, so you typically
  /// won't need to instantiate it directly.
  PopThis();

  /// Displays a popup [child] widget above the current app content.
  ///
  /// - [child]: The widget to display inside the popup card.
  /// - [duration]: Auto-dismiss duration. Defaults to [Duration.zero], which
  ///   keeps the popup open until dismissed manually (barrier tap, Escape key,
  ///   or programmatic dismiss).
  /// - [popUpAnimationDuration]: Entry animation duration in seconds. Defaults
  ///   to `0.4`.
  static Future<void> pop({
    required Widget child,
    Duration duration = Duration.zero,
    double popUpAnimationDuration = 0.4,
    BuildContext? context,
    Color? popBackgroundColor,
    Color? dismissBarrierColor,
    Color? backButtonBackgroundColor,
    Color? backButtonIconColor,
    Color? backgroundOverlaySplashColor,
    Color? shadowColor,
    bool showTimer = false,
    bool hasShadow = true,
    bool shouldBackgroundOverlayHaveBorderRadius = true,
    bool shouldDismissWhenTappingBackgroundOverlay = true,
    bool shouldBeMarginned = true,
    bool shouldAnimatePopup = true,
    bool shouldSaveThisPop = true,
    bool shouldBlurBackgroundOverlayLayer = true,
    bool isSecondaryTemporarySinglePop = false,
    Gradient? backgroundOverlayGradient,
    Offset? popPositionOffset,
    Offset? overlayBackgroundLayerOffset,
    BoxShadow? popShadow,
    VoidCallback? onDismiss,
    EdgeInsetsGeometry? popupBorderPadding,
    BorderRadiusGeometry? overlayBackgroundBorderRadius,
    Curve newWidgetResizeAnimationCurve = Curves.easeInOutBack,
  }) async {
    if (!WidgetsBinding.instance.isRootWidgetAttached) return;

    OverlayInterleaveManager.ensureInstalled(context: context);

    final config = SavedPopWidget(
      savedPop: child,
      savedPopPositionOffset: popPositionOffset,
      overlayBackgroundLayerOffset: overlayBackgroundLayerOffset,
      duration: duration,
      popBackgroundColor: popBackgroundColor,
      backgroundOverlayColor: dismissBarrierColor,
      backButtonBackgroundColor: backButtonBackgroundColor,
      backButtonIconColor: backButtonIconColor,
      backgroundOverlaySplashColor: backgroundOverlaySplashColor,
      shadowColor: shadowColor,
      showTimer: showTimer,
      hasShadow: hasShadow,
      shouldBackgroundOverlayHaveBorderRadius:
          shouldBackgroundOverlayHaveBorderRadius,
      shouldDismissWhenTappingBackgroundOverlay:
          shouldDismissWhenTappingBackgroundOverlay,
      shouldBeMarginned: shouldBeMarginned,
      shouldAnimatePopup: shouldAnimatePopup,
      shouldBlurBackgroundOverlayLayer: shouldBlurBackgroundOverlayLayer,
      popUpAnimationDuration: popUpAnimationDuration,
      backgroundOverlayGradient: backgroundOverlayGradient,
      popShadow: popShadow,
      popupBorderPadding: popupBorderPadding,
      overlayBackgroundBorderRadius: overlayBackgroundBorderRadius,
      animationCurve: newWidgetResizeAnimationCurve,
    );

    if (isSecondaryTemporarySinglePop) {
      _showSecondaryPop(config: config, onDismiss: onDismiss, context: context);
      return;
    }

    // If the new pop should not be saved in history and a primary pop is active,
    // dismiss the previous one cleanly before showing the new pop.
    if (!shouldSaveThisPop && isPopThisActive()) {
      dismissPopThis();
    }

    void presentPrimary() {
      if (!WidgetsBinding.instance.isRootWidgetAttached) return;

      final safeContext = (context != null && context.mounted) ? context : null;

      if (isPopThisActive()) {
        _rePop(
          config: config,
          shouldSaveThisPop: shouldSaveThisPop,
          onDismiss: onDismiss,
        );
        return;
      }

      _showPrimaryPop(
        config: config,
        shouldSaveThisPop: shouldSaveThisPop,
        onDismiss: onDismiss,
        context: safeContext,
      );
    }

    // Defer insertion only if called during a build/layout/paint pass;
    // otherwise present immediately so idle trees don't stall waiting for a frame.
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => presentPrimary());
      WidgetsBinding.instance.ensureVisualUpdate();
    } else {
      presentPrimary();
    }
  }

  /// Dismisses the currently active primary [PopThis] overlay.
  ///
  /// If there are multiple widgets in the pop history and
  /// [shouldPopBackToPreviousWidget] is `true`, navigates back to the previous
  /// widget in the stack instead of dismissing the entire overlay.
  static void dismissPopThis({
    VoidCallback? onDismissExtraCallback,
    bool shouldPopBackToPreviousWidget = false,
  }) {
    if (!isPopThisActive()) {
      // Clean up any stale state if the host was torn down externally.
      if (_primaryHandle != null) {
        _resetPrimaryState();
      }
      return;
    }

    if (shouldPopBackToPreviousWidget && _popHistory.value.length > 1) {
      final nextHistory = List<SavedPopWidget>.of(_popHistory.value)
        ..removeLast();
      _isPrimaryDismissing = false;
      _primaryAnimateOut.value = false;
      if (_primaryHandle != null) {
        OverlayInterleaveManager.updateLayerState(
          _primaryHandle!.id,
          isExiting: false,
        );
      }
      _popHistory.value = nextHistory;
      _restartPrimaryAutoDismissTimer(nextHistory.last.duration);
      return;
    }

    final callbacks = List<VoidCallback>.of(_onDismissCallbacks);
    final handle = _primaryHandle;

    _primaryGeneration++;
    _resetPrimaryState();

    handle?.dismiss();

    for (final callback in callbacks) {
      callback();
    }
    onDismissExtraCallback?.call();
  }

  /// Dismisses the primary [PopThis] overlay with an animated transition.
  ///
  /// Plays a dismissal animation (fade out and subtle scale down) at 60% of
  /// the entry animation duration before removing the overlay.
  static Future<void> animatedDismissPopThis({
    VoidCallback? onDismissExtraCallback,
    bool shouldPopBackToPreviousWidget = false,
  }) async {
    if (!isPopThisActive()) return;

    // Popping back to a previous history entry keeps the overlay open.
    if (shouldPopBackToPreviousWidget && _popHistory.value.length > 1) {
      dismissPopThis(
        onDismissExtraCallback: onDismissExtraCallback,
        shouldPopBackToPreviousWidget: true,
      );
      return;
    }

    if (_isPrimaryDismissing) return;
    _isPrimaryDismissing = true;

    final generation = _primaryGeneration;
    final currentConfig = _popHistory.value.isNotEmpty
        ? _popHistory.value.last
        : null;
    final dismissDurationMs = _computeDismissDurationMs(
      currentConfig?.popUpAnimationDuration ?? 0.4,
    );

    if (_primaryHandle != null) {
      OverlayInterleaveManager.updateLayerState(
        _primaryHandle!.id,
        isExiting: true,
      );
    }
    _primaryAnimateOut.value = true;

    if (dismissDurationMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: dismissDurationMs));
    }

    // Abort if a newer popup replaced this one or it was already dismissed.
    if (generation != _primaryGeneration || !isPopThisActive()) return;

    dismissPopThis(
      onDismissExtraCallback: onDismissExtraCallback,
      shouldPopBackToPreviousWidget: false,
    );
  }

  /// Dismisses the secondary temporary [PopThis] overlay with an animated
  /// transition.
  static Future<void> animatedDismissSecondaryTempPopThis({
    VoidCallback? onDismissExtraCallback,
  }) async {
    if (!isSecondaryPopThisActive()) return;
    if (_isSecondaryDismissing) return;
    _isSecondaryDismissing = true;

    final generation = _secondaryGeneration;
    final dismissDurationMs = _computeDismissDurationMs(
      _secondaryAnimationDuration,
    );

    if (_secondaryHandle != null) {
      OverlayInterleaveManager.updateLayerState(
        _secondaryHandle!.id,
        isExiting: true,
      );
    }
    _secondaryAnimateOut.value = true;

    if (dismissDurationMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: dismissDurationMs));
    }

    if (generation != _secondaryGeneration || !isSecondaryPopThisActive()) {
      return;
    }

    dismissSecondaryTempPopThis(onDismissExtraCallback: onDismissExtraCallback);
  }

  /// Immediately dismisses the secondary temporary [PopThis] overlay.
  static void dismissSecondaryTempPopThis({
    VoidCallback? onDismissExtraCallback,
  }) {
    final handle = _secondaryHandle;
    final storedCallback = _secondaryOnDismiss;

    _secondaryGeneration++;
    _resetSecondaryState();

    handle?.dismiss();

    storedCallback?.call();
    onDismissExtraCallback?.call();
  }

  /// Returns `true` if a primary [PopThis] overlay is currently active.
  static bool isPopThisActive() {
    final handle = _primaryHandle;
    if (handle == null) return false;
    return OverlayInterleaveManager.containsLayer(handle.id);
  }

  /// Returns `true` if a secondary temporary [PopThis] overlay is currently
  /// active.
  static bool isSecondaryPopThisActive() {
    final handle = _secondaryHandle;
    if (handle == null) return false;
    return OverlayInterleaveManager.containsLayer(handle.id);
  }

  /// Displays either a brief red flash overlay (when [errorMessage] is `null`)
  /// or a styled error popup with [errorMessage].
  static void showErrorOverlay({
    Duration? duration,
    String? errorMessage,
    IconData? icon,
    double? overlayOpacity,
    VoidCallback? onDismiss,
  }) {
    if (!WidgetsBinding.instance.isRootWidgetAttached) {
      onDismiss?.call();
      return;
    }

    _errorTimer?.cancel();
    _errorTimer = null;

    if (errorMessage == null) {
      _errorHandle?.dismiss();
      _errorHandle = _showCustomOverlay(
        (_, _) => _FlashOverlay(
          color: Colors.red.shade900.withValues(alpha: overlayOpacity ?? 0.3),
        ),
        hasBarrier: false,
      );
      _errorOnDismiss = onDismiss;
      _errorTimer = Timer(
        duration ?? const Duration(milliseconds: 200),
        dismissErrorOverlay,
      );
      return;
    }

    _errorTimer = Timer(const Duration(milliseconds: 200), () {
      _errorTimer = null;
      if (!WidgetsBinding.instance.isRootWidgetAttached) {
        onDismiss?.call();
        return;
      }
      PopThis.pop(
        shouldSaveThisPop: false,
        onDismiss: onDismiss,
        duration: duration ?? const Duration(seconds: 4),
        popBackgroundColor: Colors.white.withValues(alpha: 0.9),
        dismissBarrierColor: Colors.red.shade900.withValues(
          alpha: overlayOpacity ?? 0.7,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon ?? TablerIcons.shieldOff, color: Colors.red, size: 40),
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  /// Dismisses any active error flash overlay and any active primary [PopThis]
  /// overlay.
  static void dismissErrorOverlay() {
    _errorTimer?.cancel();
    _errorTimer = null;

    final handle = _errorHandle;
    final callback = _errorOnDismiss;
    _errorHandle = null;
    _errorOnDismiss = null;

    handle?.dismiss();
    callback?.call();

    if (isPopThisActive()) {
      PopThis.animatedDismissPopThis();
    }
  }

  /// Displays either a brief green flash overlay (when both [successMessage]
  /// and [successMessageWidget] are `null`) or a styled success popup.
  static void showSuccessOverlay({
    Duration? duration,
    String? successMessage,
    IconData? icon,
    Widget? successMessageWidget,
    VoidCallback? onDismiss,
  }) {
    if (!WidgetsBinding.instance.isRootWidgetAttached) {
      onDismiss?.call();
      return;
    }

    _successTimer?.cancel();
    _successTimer = null;

    if (successMessage == null && successMessageWidget == null) {
      _successHandle?.dismiss();
      _successHandle = _showCustomOverlay(
        (_, _) =>
            _FlashOverlay(color: Colors.green.shade900.withValues(alpha: 0.2)),
        hasBarrier: false,
      );
      _successOnDismiss = onDismiss;
      _successTimer = Timer(
        duration ?? const Duration(milliseconds: 200),
        dismissSuccessOverlay,
      );
      return;
    }

    _successTimer = Timer(const Duration(milliseconds: 200), () {
      _successTimer = null;
      if (!WidgetsBinding.instance.isRootWidgetAttached) {
        onDismiss?.call();
        return;
      }
      PopThis.pop(
        shouldSaveThisPop: false,
        onDismiss: onDismiss,
        duration: duration ?? const Duration(seconds: 4),
        popShadow: const BoxShadow(
          offset: Offset(0, 5),
          blurRadius: 15,
          spreadRadius: -10,
        ),
        popBackgroundColor: Colors.white.withValues(alpha: 0.9),
        dismissBarrierColor: Colors.green.shade900
            .darken(0.1)
            .withValues(alpha: 0.8),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon ?? TablerIcons.squareCheck,
                color: Colors.green,
                size: 100,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child:
                    successMessageWidget ??
                    Text(
                      successMessage ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w400),
                    ),
              ),
            ],
          ),
        ),
      );
    });
  }

  /// Dismisses any active success flash overlay and any active primary
  /// [PopThis] overlay.
  static void dismissSuccessOverlay() {
    _successTimer?.cancel();
    _successTimer = null;

    final handle = _successHandle;
    final callback = _successOnDismiss;
    _successHandle = null;
    _successOnDismiss = null;

    handle?.dismiss();
    callback?.call();

    if (isPopThisActive()) {
      PopThis.animatedDismissPopThis();
    }
  }
}

///****************************************** */
///         OVERLAY LAYER REGISTRATION       ///
///******************************************* */

/// Handle to a [PopThis] layer registered with [OverlayInterleaveManager].
class _PopThisLayerHandle {
  const _PopThisLayerHandle(this.id);

  final String id;

  void dismiss() => OverlayInterleaveManager.unregisterLayer(id);
}

int _popThisLayerCounter = 0;

/// Registers a [PopThis] layer with [OverlayInterleaveManager].
_PopThisLayerHandle _showCustomOverlay(
  Widget Function(BuildContext, double) builder, {
  bool hasBarrier = true,
  BuildContext? context,
}) {
  OverlayInterleaveManager.ensureInstalled(context: context);

  if (OverlayInterleaveManager.resolveRootOverlay(context) == null) {
    throw Exception(
      'PopThis: Could not find an Overlay in the widget tree. '
      'Make sure your app has a MaterialApp or WidgetsApp.',
    );
  }

  final handle = _PopThisLayerHandle('pop_this_${++_popThisLayerCounter}');
  OverlayInterleaveManager.registerLayer(
    id: handle.id,
    activationOrder: OverlayActivationOrder.next(),
    stackLevel: PopOverlayStackLevels.critical,
    hasBarrier: hasBarrier,
    context: context,
    builder: () => Builder(builder: (overlayCtx) => builder(overlayCtx, 1.0)),
  );
  return handle;
}

///****************************************** */
///       INTERNAL STATE & CONTROLLERS       ///
///******************************************* */

const double _kDismissSpeedMultiplier = 0.6;
const Duration _kBackdropAnimationDuration = Duration(milliseconds: 300);

// Primary pop state
_PopThisLayerHandle? _primaryHandle;
final ValueNotifier<List<SavedPopWidget>> _popHistory =
    ValueNotifier<List<SavedPopWidget>>(const <SavedPopWidget>[]);
final ValueNotifier<bool> _primaryAnimateOut = ValueNotifier<bool>(false);
final List<VoidCallback> _onDismissCallbacks = <VoidCallback>[];
Timer? _primaryAutoDismissTimer;
bool _shouldSavePreviousPop = true;
bool _isPrimaryDismissing = false;
int _primaryGeneration = 0;

// Secondary temporary pop state (isolated from primary pop)
_PopThisLayerHandle? _secondaryHandle;
final ValueNotifier<bool> _secondaryAnimateOut = ValueNotifier<bool>(false);
Timer? _secondaryAutoDismissTimer;
VoidCallback? _secondaryOnDismiss;
double _secondaryAnimationDuration = 0.4;
bool _isSecondaryDismissing = false;
int _secondaryGeneration = 0;

// Flash overlay state
_PopThisLayerHandle? _errorHandle;
Timer? _errorTimer;
VoidCallback? _errorOnDismiss;

_PopThisLayerHandle? _successHandle;
Timer? _successTimer;
VoidCallback? _successOnDismiss;

int _computeDismissDurationMs(double popUpAnimationDuration) {
  if (popUpAnimationDuration <= 0) return 0;
  return (popUpAnimationDuration * 1000 * _kDismissSpeedMultiplier).round();
}

void _restartPrimaryAutoDismissTimer(Duration duration) {
  _primaryAutoDismissTimer?.cancel();
  _primaryAutoDismissTimer = null;

  if (duration > Duration.zero) {
    final generation = _primaryGeneration;
    _primaryAutoDismissTimer = Timer(duration, () {
      if (generation == _primaryGeneration && PopThis.isPopThisActive()) {
        PopThis.animatedDismissPopThis(shouldPopBackToPreviousWidget: false);
      }
    });
  }
}

void _resetPrimaryState() {
  _primaryAutoDismissTimer?.cancel();
  _primaryAutoDismissTimer = null;
  _onDismissCallbacks.clear();
  _primaryHandle = null;
  _isPrimaryDismissing = false;
  _shouldSavePreviousPop = true;
  _primaryAnimateOut.value = false;
  _popHistory.value = const <SavedPopWidget>[];
}

void _resetSecondaryState() {
  _secondaryAutoDismissTimer?.cancel();
  _secondaryAutoDismissTimer = null;
  _secondaryOnDismiss = null;
  _secondaryHandle = null;
  _secondaryAnimationDuration = 0.4;
  _isSecondaryDismissing = false;
  _secondaryAnimateOut.value = false;
}

/// Resets pop history and exit animation state.
void refreshRepopControllers() {
  _popHistory.value = const <SavedPopWidget>[];
  _primaryAnimateOut.value = false;
}

/// Resets all primary [PopThis] controllers.
void refreshPopThisControllers() {
  _resetPrimaryState();
}

void _showPrimaryPop({
  required SavedPopWidget config,
  required bool shouldSaveThisPop,
  VoidCallback? onDismiss,
  BuildContext? context,
}) {
  _primaryGeneration++;
  _primaryAutoDismissTimer?.cancel();
  _primaryAutoDismissTimer = null;
  _onDismissCallbacks.clear();
  if (onDismiss != null) {
    _onDismissCallbacks.add(onDismiss);
  }

  _isPrimaryDismissing = false;
  _primaryAnimateOut.value = false;
  _shouldSavePreviousPop = shouldSaveThisPop;
  _popHistory.value = <SavedPopWidget>[config];

  _restartPrimaryAutoDismissTimer(config.duration);

  _primaryHandle = _showCustomOverlay(
    (_, _) => ValueListenableBuilder<List<SavedPopWidget>>(
      valueListenable: _popHistory,
      builder: (_, history, _) {
        if (history.isEmpty) return const SizedBox.shrink();
        final current = history.last;
        return _PopOverlayView(
          layerId: _primaryHandle?.id,
          config: current,
          isSecondaryPop: false,
          canPopBack: history.length > 1 && _shouldSavePreviousPop,
          animateOutListenable: _primaryAnimateOut,
          defaultOverlayBorderRadius: BorderRadius.zero,
          onBarrierTap: () => PopThis.animatedDismissPopThis(
            shouldPopBackToPreviousWidget: false,
          ),
        );
      },
    ),
    hasBarrier: true,
    context: context,
  );
}

void _rePop({
  required SavedPopWidget config,
  required bool shouldSaveThisPop,
  VoidCallback? onDismiss,
}) {
  _isPrimaryDismissing = false;
  _primaryAnimateOut.value = false;

  if (_primaryHandle != null) {
    OverlayInterleaveManager.updateLayerState(
      _primaryHandle!.id,
      isExiting: false,
    );
  }

  if (onDismiss != null) {
    _onDismissCallbacks.add(onDismiss);
  }

  _shouldSavePreviousPop = shouldSaveThisPop;

  if (shouldSaveThisPop) {
    _popHistory.value = <SavedPopWidget>[..._popHistory.value, config];
  } else {
    _popHistory.value = <SavedPopWidget>[config];
  }

  _restartPrimaryAutoDismissTimer(config.duration);
}

void _showSecondaryPop({
  required SavedPopWidget config,
  VoidCallback? onDismiss,
  BuildContext? context,
}) {
  PopThis.dismissSecondaryTempPopThis();

  _secondaryGeneration++;
  _secondaryOnDismiss = onDismiss;
  _secondaryAnimationDuration = config.popUpAnimationDuration;
  _isSecondaryDismissing = false;
  _secondaryAnimateOut.value = false;

  if (config.duration > Duration.zero) {
    final generation = _secondaryGeneration;
    _secondaryAutoDismissTimer = Timer(config.duration, () {
      if (generation == _secondaryGeneration &&
          PopThis.isSecondaryPopThisActive()) {
        PopThis.animatedDismissSecondaryTempPopThis();
      }
    });
  }

  _secondaryHandle = _showCustomOverlay(
    (_, _) => _PopOverlayView(
      layerId: _secondaryHandle?.id,
      config: config,
      isSecondaryPop: true,
      canPopBack: false,
      animateOutListenable: _secondaryAnimateOut,
      defaultOverlayBorderRadius: BorderRadius.circular(32),
      onBarrierTap: PopThis.animatedDismissSecondaryTempPopThis,
    ),
    hasBarrier: true,
    context: context,
  );
}

//**************************************************** */

/// Snapshot of a popup widget and its visual/behavioral configuration.
class SavedPopWidget {
  SavedPopWidget({
    this.savedPop,
    this.savedPopPositionOffset,
    this.overlayBackgroundLayerOffset,
    this.duration = Duration.zero,
    this.popBackgroundColor,
    this.backgroundOverlayColor,
    this.backButtonBackgroundColor,
    this.backButtonIconColor,
    this.backgroundOverlaySplashColor,
    this.shadowColor,
    this.showTimer = false,
    this.hasShadow = true,
    this.shouldBackgroundOverlayHaveBorderRadius = true,
    this.shouldDismissWhenTappingBackgroundOverlay = true,
    this.shouldBeMarginned = true,
    this.shouldAnimatePopup = true,
    this.shouldBlurBackgroundOverlayLayer = true,
    this.shouldAnimateOut = false,
    this.popUpAnimationDuration = 0.4,
    this.backgroundOverlayGradient,
    this.popShadow,
    this.popupBorderPadding,
    this.overlayBackgroundBorderRadius,
    this.animationCurve = Curves.easeInOutBack,
  });

  Widget? savedPop;
  Offset? savedPopPositionOffset;
  Offset? overlayBackgroundLayerOffset;
  Duration duration;

  Color? popBackgroundColor;
  Color? backgroundOverlayColor;
  Color? backButtonBackgroundColor;
  Color? backButtonIconColor;
  Color? backgroundOverlaySplashColor;
  Color? shadowColor;
  bool showTimer;
  bool hasShadow;
  bool shouldBackgroundOverlayHaveBorderRadius;
  bool shouldDismissWhenTappingBackgroundOverlay;
  bool shouldBeMarginned;
  bool shouldAnimatePopup;
  bool shouldBlurBackgroundOverlayLayer;
  bool shouldAnimateOut;
  double popUpAnimationDuration;
  Gradient? backgroundOverlayGradient;
  BoxShadow? popShadow;
  EdgeInsetsGeometry? popupBorderPadding;
  BorderRadiusGeometry? overlayBackgroundBorderRadius;
  Curve animationCurve;
}

//**************************************************** */
///                 OVERLAY WIDGETS                  ///
//**************************************************** */

/// Unified overlay view shared by primary and secondary [PopThis] popups.
class _PopOverlayView extends StatelessWidget {
  const _PopOverlayView({
    required this.layerId,
    required this.config,
    required this.isSecondaryPop,
    required this.canPopBack,
    required this.animateOutListenable,
    required this.defaultOverlayBorderRadius,
    required this.onBarrierTap,
  });

  final String? layerId;
  final SavedPopWidget config;
  final bool isSecondaryPop;
  final bool canPopBack;
  final ValueListenable<bool> animateOutListenable;
  final BorderRadiusGeometry defaultOverlayBorderRadius;
  final VoidCallback onBarrierTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = config.shouldBackgroundOverlayHaveBorderRadius
        ? (config.overlayBackgroundBorderRadius ?? defaultOverlayBorderRadius)
        : BorderRadius.zero;

    final contentChild = config.savedPop ?? const SizedBox.shrink();
    final isCentered = config.savedPopPositionOffset == null;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Background dismiss barrier with optional blur and fade.
            Positioned.fill(
              left: config.overlayBackgroundLayerOffset?.dx ?? 0,
              top: config.overlayBackgroundLayerOffset?.dy ?? 0,
              child: _PopBackdrop(
                animateOutListenable: animateOutListenable,
                shouldBlur: config.shouldBlurBackgroundOverlayLayer,
                shouldDismissOnTap:
                    config.shouldDismissWhenTappingBackgroundOverlay,
                barrierColor: config.backgroundOverlayColor,
                barrierGradient: config.backgroundOverlayGradient,
                splashColor: config.backgroundOverlaySplashColor,
                onTap: onBarrierTap,
              ),
            ),

            // Popup content card.
            Positioned.fill(
              left: config.savedPopPositionOffset?.dx ?? 0,
              top: config.savedPopPositionOffset?.dy ?? 0,
              child: _AnimatedPopContent(
                animationDuration: config.popUpAnimationDuration,
                animationCurve: config.animationCurve,
                shouldAnimatePopup: config.shouldAnimatePopup,
                animateOutListenable: animateOutListenable,
                child: RepaintBoundary(
                  child: _PopThisUp(
                    layerId: layerId,
                    isSecondaryPop: isSecondaryPop,
                    canPopBack: canPopBack,
                    backgroundColor: config.popBackgroundColor,
                    duration: config.duration,
                    showTimer: config.showTimer,
                    shouldBeMarginned: isCentered
                        ? false
                        : config.shouldBeMarginned,
                    isCentered: isCentered,
                    hasShadow: config.hasShadow,
                    boxShadow: config.popShadow,
                    shadowColor: config.shadowColor,
                    backButtonBackgroundColor: config.backButtonBackgroundColor,
                    backButtonIconColor: config.backButtonIconColor,
                    popupBorderPadding: config.popupBorderPadding,
                    child: contentChild,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated dismiss barrier supporting optional Gaussian blur, color/gradient,
/// and tap-to-dismiss.
class _PopBackdrop extends StatefulWidget {
  const _PopBackdrop({
    required this.animateOutListenable,
    required this.shouldBlur,
    required this.shouldDismissOnTap,
    required this.onTap,
    this.barrierColor,
    this.barrierGradient,
    this.splashColor,
  });

  final ValueListenable<bool> animateOutListenable;
  final bool shouldBlur;
  final bool shouldDismissOnTap;
  final VoidCallback onTap;
  final Color? barrierColor;
  final Gradient? barrierGradient;
  final Color? splashColor;

  @override
  State<_PopBackdrop> createState() => _PopBackdropState();
}

class _PopBackdropState extends State<_PopBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: _kBackdropAnimationDuration,
      reverseDuration: Duration(
        milliseconds:
            (_kBackdropAnimationDuration.inMilliseconds *
                    _kDismissSpeedMultiplier)
                .round(),
      ),
      vsync: this,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    widget.animateOutListenable.addListener(_onAnimateOutChanged);

    if (!widget.animateOutListenable.value) {
      _controller.forward();
    }
  }

  void _onAnimateOutChanged() {
    if (!mounted) return;
    if (widget.animateOutListenable.value) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _PopBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animateOutListenable != widget.animateOutListenable) {
      oldWidget.animateOutListenable.removeListener(_onAnimateOutChanged);
      widget.animateOutListenable.addListener(_onAnimateOutChanged);
    }
  }

  @override
  void dispose() {
    widget.animateOutListenable.removeListener(_onAnimateOutChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barrierSurface = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.shouldDismissOnTap ? widget.onTap : () {},
        splashColor: widget.shouldDismissOnTap
            ? (widget.splashColor ?? Colors.transparent)
            : Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.barrierGradient == null
                ? (widget.barrierColor ?? Colors.black.withValues(alpha: 0.3))
                : null,
            gradient: widget.barrierGradient,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _curved,
      builder: (context, child) {
        final t = _curved.value.clamp(0.0, 1.0);
        Widget result = Opacity(opacity: t, child: child);

        if (widget.shouldBlur) {
          final sigma = 10.0 * t;
          if (sigma > 0.01) {
            result = ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: result,
              ),
            );
          }
        }
        return result;
      },
      child: barrierSurface,
    );
  }
}

/// Brief full-screen fade-in flash overlay used by `showErrorOverlay` and
/// `showSuccessOverlay` when no message is provided.
class _FlashOverlay extends StatelessWidget {
  const _FlashOverlay({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOut,
        builder: (context, value, child) =>
            Opacity(opacity: value, child: child),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Handles entry and reverse-dismiss animations for popup content.
class _AnimatedPopContent extends StatefulWidget {
  const _AnimatedPopContent({
    required this.child,
    required this.animationDuration,
    required this.animationCurve,
    required this.shouldAnimatePopup,
    required this.animateOutListenable,
  });

  final Widget child;
  final double animationDuration;
  final Curve animationCurve;
  final bool shouldAnimatePopup;
  final ValueListenable<bool> animateOutListenable;

  @override
  State<_AnimatedPopContent> createState() => _AnimatedPopContentState();
}

class _AnimatedPopContentState extends State<_AnimatedPopContent>
    with SingleTickerProviderStateMixin {
  static const double _dismissMinScale = 0.85;

  late final AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleInAnimation;
  late Animation<double> _scaleOutAnimation;
  bool _isReversing = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: _forwardDuration(widget.animationDuration),
      reverseDuration: _reverseDuration(widget.animationDuration),
      vsync: this,
    );

    _configureAnimations();

    widget.animateOutListenable.addListener(_onAnimateOutChanged);

    if (widget.animationDuration <= 0) {
      _controller.value = widget.animateOutListenable.value ? 0.0 : 1.0;
    } else if (!widget.animateOutListenable.value) {
      _controller.forward();
    }
  }

  Duration _forwardDuration(double seconds) {
    if (seconds <= 0) return Duration.zero;
    return Duration(milliseconds: (seconds * 1000).round());
  }

  Duration _reverseDuration(double seconds) {
    if (seconds <= 0) return Duration.zero;
    return Duration(
      milliseconds: (seconds * 1000 * _kDismissSpeedMultiplier).round(),
    );
  }

  void _configureAnimations() {
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeOut,
    );

    final double scaleEnd;
    if (!widget.shouldAnimatePopup || widget.animationDuration <= 0) {
      scaleEnd = 1.0;
    } else {
      final adjusted = (widget.animationDuration - 0.2).clamp(
        0.01,
        widget.animationDuration,
      );
      scaleEnd = (adjusted / widget.animationDuration).clamp(0.01, 1.0);
    }

    _scaleInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, scaleEnd, curve: widget.animationCurve),
      ),
    );

    _scaleOutAnimation = Tween<double>(
      begin: _dismissMinScale,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  void _onAnimateOutChanged() {
    if (!mounted) return;
    if (widget.animateOutListenable.value) {
      setState(() => _isReversing = true);
      _controller.reverse();
    } else {
      setState(() => _isReversing = false);
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedPopContent oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animateOutListenable != widget.animateOutListenable) {
      oldWidget.animateOutListenable.removeListener(_onAnimateOutChanged);
      widget.animateOutListenable.addListener(_onAnimateOutChanged);
    }

    if (oldWidget.animationDuration != widget.animationDuration ||
        oldWidget.animationCurve != widget.animationCurve ||
        oldWidget.shouldAnimatePopup != widget.shouldAnimatePopup) {
      _controller
        ..duration = _forwardDuration(widget.animationDuration)
        ..reverseDuration = _reverseDuration(widget.animationDuration);
      _configureAnimations();
    }
  }

  @override
  void dispose() {
    widget.animateOutListenable.removeListener(_onAnimateOutChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double scale;
        if (!widget.shouldAnimatePopup) {
          scale = 1.0;
        } else if (_isReversing) {
          scale = _scaleOutAnimation.value;
        } else {
          scale = _scaleInAnimation.value.clamp(0.0, 1.0);
        }

        return Opacity(
          opacity: _fadeAnimation.value.clamp(0.0, 1.0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: widget.child,
    );
  }
}

//**************************************************** */

class _PopThisUp extends StatefulWidget {
  const _PopThisUp({
    required this.child,
    required this.isCentered,
    this.layerId,
    this.backgroundColor,
    this.duration,
    this.showTimer = true,
    this.hasShadow = true,
    this.isSecondaryPop = false,
    this.canPopBack = false,
    this.boxShadow,
    this.shadowColor,
    this.popupBorderPadding,
    this.backButtonBackgroundColor,
    this.backButtonIconColor,
    this.shouldBeMarginned = true,
  });

  final String? layerId;
  final bool showTimer;
  final bool hasShadow;
  final bool shouldBeMarginned;
  final bool isCentered;
  final bool isSecondaryPop;
  final bool canPopBack;
  final Duration? duration;
  final Color? backgroundColor;
  final Color? shadowColor;
  final Color? backButtonBackgroundColor;
  final Color? backButtonIconColor;
  final BoxShadow? boxShadow;
  final Widget child;
  final EdgeInsetsGeometry? popupBorderPadding;

  @override
  State<_PopThisUp> createState() => _PopThisUpState();
}

class _PopThisUpState extends State<_PopThisUp> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleHardwareKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleHardwareKey);
    super.dispose();
  }

  bool _isTopmostInterleavedLayer() {
    final id = widget.layerId;
    if (id == null) return true;
    final layers = OverlayInterleaveManager.layers;
    for (var i = layers.length - 1; i >= 0; i--) {
      final layer = layers[i];
      if (!layer.isVisible || layer.isExiting) continue;
      if (layer.id.startsWith('snackbar:')) continue;
      return layer.id == id;
    }
    return false;
  }

  bool _handleHardwareKey(KeyEvent event) {
    if (!mounted) return false;
    if (event is! KeyDownEvent ||
        event is KeyRepeatEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    if (!_isTopmostInterleavedLayer()) return false;

    if (widget.isSecondaryPop) {
      if (PopThis.isSecondaryPopThisActive()) {
        PopThis.animatedDismissSecondaryTempPopThis();
        return true;
      }
      return false;
    }

    if (PopThis.isPopThisActive()) {
      PopThis.animatedDismissPopThis();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      minimum: widget.shouldBeMarginned
          ? const EdgeInsets.only(left: 5, right: 8, top: 10, bottom: 10)
          : EdgeInsets.zero,
      child: Column(
        mainAxisAlignment: widget.isCentered
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        crossAxisAlignment: widget.isCentered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: widget.canPopBack
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Tooltip(
                      message: 'Previous toast page',
                      child: Material(
                        color:
                            widget.backButtonBackgroundColor ??
                            colorScheme.surfaceContainerHigh,
                        elevation: 2,
                        shadowColor: colorScheme.shadow.withValues(alpha: 0.25),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => PopThis.animatedDismissPopThis(
                            shouldPopBackToPreviousWidget: true,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  TablerIcons.arrowLeft,
                                  color:
                                      widget.backButtonIconColor ??
                                      colorScheme.onSurface,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Back',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        widget.backButtonIconColor ??
                                        colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Flexible(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              padding:
                  widget.popupBorderPadding ??
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: widget.backgroundColor ?? colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                boxShadow: widget.hasShadow
                    ? [
                        widget.boxShadow ??
                            BoxShadow(
                              color:
                                  widget.shadowColor ??
                                  colorScheme.shadow.withValues(alpha: 0.35),
                              blurRadius: 12.0,
                              spreadRadius: 1.0,
                              offset: const Offset(0, 8.0),
                            ),
                      ]
                    : null,
              ),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      widget.child,
                      if (bottomInset > 0) SizedBox(height: bottomInset),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (widget.showTimer)
            _PopTimer(
              key: ValueKey<Duration>(
                widget.duration ?? const Duration(seconds: 1),
              ),
              duration: widget.duration ?? const Duration(seconds: 1),
            ),
        ],
      ),
    );
  }
}

//**************************************************** */

class _PopTimer extends StatefulWidget {
  const _PopTimer({super.key, required this.duration});

  final Duration duration;

  @override
  State<_PopTimer> createState() => _PopTimerState();
}

class _PopTimerState extends State<_PopTimer> {
  final CountDownController _countDownController = CountDownController();

  @override
  Widget build(BuildContext context) {
    final totalSeconds = widget.duration.inSeconds > 0
        ? widget.duration.inSeconds + 1
        : 1;

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CircularCountDownTimer(
        duration: totalSeconds,
        initialDuration: 0,
        controller: _countDownController,
        width: 50,
        height: 50,
        ringColor: Colors.grey[300]!,
        ringGradient: null,
        fillColor: Colors.yellowAccent.shade700,
        fillGradient: null,
        backgroundColor: Colors.yellow.shade800,
        backgroundGradient: null,
        strokeWidth: 20.0,
        strokeCap: StrokeCap.round,
        textStyle: const TextStyle(
          fontSize: 20.0,
          color: Colors.black87,
          backgroundColor: Colors.transparent,
          fontWeight: FontWeight.bold,
        ),
        textFormat: CountdownTextFormat.SS,
        isReverse: true,
        isReverseAnimation: false,
        isTimerTextShown: true,
        autoStart: true,
      ),
    );
  }
}
