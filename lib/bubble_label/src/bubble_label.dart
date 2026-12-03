import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';
import 'package:xid/xid.dart';

//******************************************* */

/// Stores the anchor key for dynamic position tracking
GlobalKey? _activeAnchorKey;

/// Internal widget that renders the bubble content with animations.
class _BubbleBuildWidget extends StatefulWidget {
  final BubbleLabelContent content;
  final List<Effect<dynamic>> effects;
  final bool? isActive;
  final bool shouldIgnorePointer;

  /// The RenderBox of the Overlay where this bubble is inserted.
  /// Used to convert global coordinates to Overlay-local coordinates,
  /// which is necessary when ancestor widgets contain transforms.
  final RenderBox? overlayRenderBox;

  const _BubbleBuildWidget({
    required this.content,
    required this.effects,
    required this.isActive,
    required this.shouldIgnorePointer,
    this.overlayRenderBox,
  });

  @override
  State<_BubbleBuildWidget> createState() => _BubbleBuildWidgetState();
}

class _BubbleBuildWidgetState extends State<_BubbleBuildWidget>
    with WidgetsBindingObserver {
  Offset _currentPosition = Offset.zero;
  Size _currentSize = const Size(100, 40);
  bool _positionUpdateScheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updatePosition();
    // Schedule a post-frame callback to update position after layout
    _schedulePositionUpdate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    // Screen size/orientation changed
    _schedulePositionUpdate();
  }

  void _schedulePositionUpdate() {
    if (_positionUpdateScheduled) return;
    _positionUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _positionUpdateScheduled = false;
      if (mounted) _updatePosition();
    });
  }

  void _updatePosition() {
    final newPosition = _computeAnchorPosition();
    final newSize = _computeAnchorSize();

    if (newPosition != _currentPosition || newSize != _currentSize) {
      setState(() {
        _currentPosition = newPosition;
        _currentSize = newSize;
      });
    }
  }

  Offset _computeAnchorPosition() {
    // If position override is set, use it (absolute positioning)
    if (widget.content.positionOverride != null) {
      return widget.content.positionOverride!;
    }

    RenderBox? anchorRenderBox;

    // Try to get render box from the active anchor key (if provided)
    if (_activeAnchorKey != null) {
      final keyContext = _activeAnchorKey!.currentContext;
      if (keyContext != null) {
        final renderObject = keyContext.findRenderObject();
        if (renderObject is RenderBox && renderObject.attached) {
          anchorRenderBox = renderObject;
        }
      }
    }

    // Fallback to stored render box (from context or anchorKey)
    if (anchorRenderBox == null &&
        widget.content._renderBox != null &&
        widget.content._renderBox!.attached) {
      anchorRenderBox = widget.content._renderBox;
    }

    if (anchorRenderBox == null || !anchorRenderBox.attached) {
      return widget.content.anchorPosition;
    }

    // Convert anchor's local position to Overlay-local coordinates.
    // This handles transforms (e.g., ForcePhoneSizeOnWeb, Transform.scale)
    // by computing the position relative to the Overlay's coordinate system.
    if (widget.overlayRenderBox != null && widget.overlayRenderBox!.attached) {
      // The anchor and overlay are in different parts of the tree
      // (anchor is in main content, overlay entries are in overlay layer).
      // We need to compute the anchor's position in overlay's coordinate space.
      //
      // Method: Get anchor's global (screen) position, then convert to
      // overlay's local coordinates. This properly handles all transforms.
      final globalPosition = anchorRenderBox.localToGlobal(Offset.zero);
      final overlayLocalPosition = widget.overlayRenderBox!.globalToLocal(
        globalPosition,
      );

      // Debug: uncomment to verify positions
      // debugPrint('Anchor global: $globalPosition, Overlay local: $overlayLocalPosition');

      return overlayLocalPosition;
    }

    // Fallback to global position if overlay render box is not available
    return anchorRenderBox.localToGlobal(Offset.zero);
  }

  Size _computeAnchorSize() {
    // If position override is set, use default size
    if (widget.content.positionOverride != null) {
      return const Size(100, 40);
    }

    RenderBox? anchorRenderBox;

    // Try to get render box from the active anchor key (if provided)
    if (_activeAnchorKey != null) {
      final keyContext = _activeAnchorKey!.currentContext;
      if (keyContext != null) {
        final renderObject = keyContext.findRenderObject();
        if (renderObject is RenderBox && renderObject.attached) {
          anchorRenderBox = renderObject;
        }
      }
    }

    // Fallback to stored render box (from context or anchorKey)
    if (anchorRenderBox == null &&
        widget.content._renderBox != null &&
        widget.content._renderBox!.attached) {
      anchorRenderBox = widget.content._renderBox;
    }

    if (anchorRenderBox == null || !anchorRenderBox.attached) {
      return widget.content.anchorSize;
    }

    final localSize = anchorRenderBox.size;

    // When the anchor is inside a transform (e.g., ForcePhoneSizeOnWeb, Transform.scale),
    // we need to compute the VISUAL size as it appears on screen/in the overlay.
    // We do this by transforming the corners of the widget and measuring the result.
    if (widget.overlayRenderBox != null && widget.overlayRenderBox!.attached) {
      // Get the positions of two corners in overlay coordinates
      final topLeftGlobal = anchorRenderBox.localToGlobal(Offset.zero);
      final bottomRightGlobal = anchorRenderBox.localToGlobal(
        Offset(localSize.width, localSize.height),
      );

      final topLeftLocal = widget.overlayRenderBox!.globalToLocal(
        topLeftGlobal,
      );
      final bottomRightLocal = widget.overlayRenderBox!.globalToLocal(
        bottomRightGlobal,
      );

      // The visual size is the difference between the transformed corners
      final visualWidth = (bottomRightLocal.dx - topLeftLocal.dx).abs();
      final visualHeight = (bottomRightLocal.dy - topLeftLocal.dy).abs();

      return Size(visualWidth, visualHeight);
    }

    // Fallback to local size if overlay render box is not available
    return localSize;
  }

  @override
  void didUpdateWidget(covariant _BubbleBuildWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update position when widget updates (e.g., content changes)
    _schedulePositionUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      // Vertical position: bubble bottom at (anchor top - padding).
      // Positive padding => bubble above anchor; negative => below.
      top: _currentPosition.dy - widget.content.floatingVerticalPadding,

      // Calculate initial left position
      // to center the bubble on the child widget, with optional horizontal offset
      left:
          _currentPosition.dx +
          _currentSize.width / 2 +
          widget.content.horizontalOffset,
      child: FractionalTranslation(
        // Center horizontally and align bottom to the top coordinate
        translation: const Offset(-0.5, -1.0),
        child: TapRegion(
          key: const Key('bubble_label_tap_region'),
          // Group ID allows external widgets to join this TapRegion group
          groupId: _bubbleLabelTapRegionGroupId,
          // Use deferToChild so child widgets can still receive taps
          behavior: HitTestBehavior.deferToChild,
          // Don't consume outside taps - just observe them
          consumeOutsideTaps: false,
          onTapOutside: (event) {
            // Call user callback if provided
            widget.content.onTapOutside?.call(
              TapDownDetails(globalPosition: event.position),
            );
            // Only dismiss if dismissOnBackgroundTap is true
            if (widget.content.dismissOnBackgroundTap) {
              BubbleLabel.dismiss();
            }
          },
          onTapInside: (event) {
            // Call user callback if provided
            widget.content.onTapInside?.call(
              TapDownDetails(globalPosition: event.position),
            );
            // Just observe - don't consume, let child widgets handle the tap
          },
          child:
              Builder(
                builder: (context) {
                  final hasBorder = widget.content.borderColor != null;
                  final Widget bubbleStack = hasBorder
                      ? _BorderedBubbleWidget(
                          bubbleColor: widget.content.bubbleColor,
                          borderColor: widget.content.borderColor!,
                          borderWidth: widget.content.borderWidth,
                          borderRadius: widget.content.borderRadius,
                          contentPadding: widget.content.contentPadding,
                          content: widget.content.child ?? Container(),
                        )
                      : Stack(
                          clipBehavior: Clip.none,
                          children: [
                            //the arrow tip of the bubble
                            Positioned(
                              bottom: -12,
                              left: 0,
                              right: 0,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Transform.scale(
                                  scale: 2.0,
                                  child: Icon(
                                    Icons.arrow_drop_down,
                                    color: widget.content.bubbleColor,
                                  ),
                                ),
                              ),
                            ),
                            _BubbleWidget(
                              bubbleColor: widget.content.bubbleColor,
                              borderRadius: widget.content.borderRadius,
                              contentPadding: widget.content.contentPadding,
                              content: widget.content.child ?? Container(),
                            ),
                          ],
                        );

                  // Use AbsorbPointer when ignoring: it still participates in hit testing
                  // (so TapRegion knows taps are "inside"), but doesn't pass events to children.
                  // When NOT ignoring, just return the widget directly so children get taps.
                  if (widget.shouldIgnorePointer) {
                    return AbsorbPointer(
                      key: const Key('bubble_label_absorb'),
                      absorbing: true,
                      child: bubbleStack,
                    );
                  } else {
                    return bubbleStack;
                  }
                },
              ).animate(
                // Key on isActive so Animate restarts when transitioning from show
                // (true) to dismiss (false) even though both phases share duration.
                key: ValueKey(widget.isActive),
                effects: widget.effects,
              ),
        ),
      ),
    );
  }
}

class _BubbleWidget extends StatelessWidget {
  final Color? bubbleColor;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final Widget content;

  const _BubbleWidget({
    this.bubbleColor,
    this.borderRadius = 10.0,
    this.contentPadding,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: bubbleColor ?? Colors.blue.shade300,
        ),
        child: Center(child: content),
      ),
    );
  }
}

/// Renders a speech-bubble container whose rounded rectangle and bottom-center
/// pointy tip share a single continuous filled and stroked path.
class _BorderedBubbleWidget extends StatelessWidget {
  static const double _tipWidth = 14.0;
  static const double _tipHeight = 8.0;

  final Color? bubbleColor;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final Widget content;

  const _BorderedBubbleWidget({
    this.bubbleColor,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    this.contentPadding,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final fillColor = bubbleColor ?? Colors.blue.shade300;
    final innerRadius = (borderRadius - borderWidth / 2).clamp(0.0, 100.0);
    return Material(
      color: Colors.transparent,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _BubbleShapePainter(
            fillColor: fillColor,
            borderColor: borderColor,
            borderWidth: borderWidth,
            borderRadius: borderRadius,
            tipWidth: _tipWidth,
            tipHeight: _tipHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: _tipHeight),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(innerRadius),
              child: Padding(
                padding:
                    contentPadding ??
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BubbleShapePainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final double tipWidth;
  final double tipHeight;

  const _BubbleShapePainter({
    required this.fillColor,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.tipWidth,
    required this.tipHeight,
  });

  Path _buildBubblePath(Size size) {
    final w = size.width;
    final h = (size.height - tipHeight).clamp(0.0, size.height);
    final r = borderRadius.clamp(0.0, (w < h ? w : h) / 2);
    final cx = w / 2;
    final halfTip = (tipWidth / 2).clamp(0.0, (w / 2 - r).clamp(0.0, w / 2));

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(cx + halfTip, h)
      ..lineTo(cx, h + tipHeight)
      ..lineTo(cx - halfTip, h)
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r))
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildBubblePath(size);

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.22), 8.0, false);

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    if (borderWidth > 0) {
      final strokePaint = Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubbleShapePainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.tipWidth != tipWidth ||
        oldDelegate.tipHeight != tipHeight;
  }
}

/// The background overlay widget that appears behind the bubble.
class _BackgroundOverlayWidget extends StatefulWidget {
  final BubbleLabelContent? content;
  final bool? isActive;

  const _BackgroundOverlayWidget({
    required this.content,
    required this.isActive,
  });

  @override
  State<_BackgroundOverlayWidget> createState() =>
      _BackgroundOverlayWidgetState();
}

class _BackgroundOverlayWidgetState extends State<_BackgroundOverlayWidget> {
  @override
  Widget build(BuildContext context) {
    final double opacity = widget.content?.backgroundOverlayLayerOpacity ?? 0;
    final Duration duration =
        widget.content?.animationDuration ?? const Duration(milliseconds: 200);
    if (opacity <= 0) {
      return const IgnorePointer(
        key: Key('bubble_label_background_ignore'),
        child: SizedBox.shrink(),
      );
    }

    return IgnorePointer(
      key: const Key('bubble_label_background_ignore'),
      child: Container(color: Colors.black.withValues(alpha: opacity)).animate(
        // Key on isActive so Animate restarts when transitioning to dismiss
        // even though show and dismiss share animationDuration.
        key: ValueKey(widget.isActive),
        // Keep the dimming layer in sync with the bubble animation.
        effects: widget.isActive == null
            ? []
            : widget.isActive == true
            ? [
                FadeEffect(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  begin: 0,
                  end: 1,
                ),
              ]
            : [
                FadeEffect(
                  duration: duration,
                  curve: Curves.easeInCubic,
                  begin: 1,
                  end: 0,
                ),
              ],
      ),
    );
  }
}

//******************************************* */

final _bubbleLabelContentController = RM.inject<BubbleLabelContent?>(
  () => null,
  autoDisposeWhenNotUsed: true,
);

final _bubbleLabelIsActiveAnimationController = RM.inject<bool?>(
  () => null,
  autoDisposeWhenNotUsed: true,
);

// Ids of the background and bubble layers registered with OverlayInterleaveManager.
final _bubbleLabelBackgroundLayerIdController = RM.inject<String?>(
  () => null,
  autoDisposeWhenNotUsed: true,
);

final _bubbleLabelBubbleLayerIdController = RM.inject<String?>(
  () => null,
  autoDisposeWhenNotUsed: true,
);

int _bubbleLabelLayerCounter = 0;

/// Stores the RenderBox of the Overlay for coordinate conversion.
/// This is needed to handle transforms in the ancestor widget tree.
final _bubbleLabelOverlayRenderBoxController = RM.inject<RenderBox?>(
  () => null,
  autoDisposeWhenNotUsed: true,
);

/// Timer for the dismiss animation - can be cancelled if a new dismiss is called
Timer? _dismissAnimationTimer;

/// Pending completer for an in-flight animated dismiss, completed on cancel or finish.
Completer<void>? _dismissCompleter;

/// The group ID object used by the bubble's TapRegion.
/// External widgets can wrap themselves with TapRegion using this groupId
/// to be considered "inside" the bubble (preventing dismissOnBackgroundTap).
final Object _bubbleLabelTapRegionGroupId = Object();
//******************************************* */

/// Defines the content and appearance of a bubble shown by
/// `BubbleLabel.show()`.
class BubbleLabelContent {
  ///
  /// Create a `BubbleLabelContent` to specify the widget to show inside
  /// the bubble as well as color, size, padding, and how it should
  /// behave when activated.
  ///

  final String? id;

  /// The background color to use for the bubble itself. If null, a
  /// default color will be used by `_BubbleWidget`.
  final Color? bubbleColor;

  /// Optional outline color painted continuously around both the bubble body
  /// and its bottom-center pointy tip.
  final Color? borderColor;

  /// Stroke width of [borderColor] when set. Defaults to `1.5`.
  final double borderWidth;

  /// Corner radius of the bubble container. Defaults to `10.0`.
  final double borderRadius;

  /// Optional padding around [child] inside the bubble. Defaults to
  /// `EdgeInsets.symmetric(horizontal: 10, vertical: 6)`.
  final EdgeInsetsGeometry? contentPadding;

  // Removed explicit label width and height; bubble adapts to child size.

  /// Vertical padding between the child widget and the bubble (floating
  /// offset in logical pixels).
  final double floatingVerticalPadding;

  /// The widget to display inside the bubble. When null the bubble
  /// will contain an empty `Container`.
  final Widget? child;

  /// The opacity of the background overlay layer that will darken the
  /// content behind the bubble.
  final double? backgroundOverlayLayerOpacity;

  /// When true, the bubble will be activated on long press on all
  /// platforms (not just mobile).
  final bool shouldActivateOnLongPressOnAllPlatforms;

  // Removed explicit childWidgetPosition and childWidgetSize.
  // Position and size are now derived from [childWidgetRenderBox] or
  // [positionOverride]. Use the computed getters below.

  /// Optional render box of the widget the bubble is anchored to. This is
  /// managed internally; callers provide an [anchorKey] when calling
  /// `BubbleLabel.show` so they no longer need to supply the render box
  /// themselves.
  final RenderBox? _childWidgetRenderBox;

  /// Optional explicit position override. When provided, this value will be
  /// used as the anchor position and any [childWidgetRenderBox] will be
  /// ignored for positioning.
  final Offset? positionOverride;

  /// if true, tapping on the background overlay will dismiss the bubble.
  final bool dismissOnBackgroundTap;

  /// When true (default), the bubble ignores pointer events, allowing
  /// taps to pass through to widgets underneath. When false, the bubble
  /// content can receive pointer events (e.g., buttons inside the bubble).
  final bool shouldIgnorePointer;

  /// Optional callback invoked when a tap is detected inside the bubble.
  /// Useful for visual feedback or analytics.
  final void Function(TapDownDetails event)? onTapInside;

  /// Optional callback invoked when a tap is detected outside the bubble.
  /// Called before `dismissOnBackgroundTap` logic is applied.
  final void Function(TapDownDetails event)? onTapOutside;

  /// Duration of the show/dismiss animation.
  /// Defaults to 200ms.
  final Duration animationDuration;

  /// Curve used for the show animation.
  /// Defaults to [Curves.easeOutCubic].
  final Curve showCurve;

  /// Curve used for the dismiss animation.
  /// Defaults to [Curves.easeInCubic].
  final Curve dismissCurve;

  /// Horizontal offset in logical pixels to shift the bubble from its
  /// default centered position above the anchor.
  /// Positive values shift right, negative values shift left.
  final double horizontalOffset;

  /// How long the mouse must hover over the anchor before the bubble
  /// appears, on every platform with a mouse. The bubble is dismissed
  /// with the dismiss animation when the mouse leaves. `null` disables
  /// hover.
  final Duration? showOnHoverAfter;

  /// Creates a `BubbleLabelContent`.
  ///
  /// The `bubbleColor`, `labelWidth`, and `labelHeight` parameters
  /// can be used to customize the appearance of the bubble.
  BubbleLabelContent._internal({
    String? id,
    this.bubbleColor,
    this.borderColor,
    this.borderWidth = 1.5,
    this.borderRadius = 10.0,
    this.contentPadding,
    this.child,
    this.backgroundOverlayLayerOpacity,
    // label size is derived from child
    double? verticalPadding,
    this.shouldActivateOnLongPressOnAllPlatforms = false,
    this._childWidgetRenderBox,
    this.positionOverride,
    this.dismissOnBackgroundTap = false,
    this.shouldIgnorePointer = true,
    this.onTapInside,
    this.onTapOutside,
    this.animationDuration = const Duration(milliseconds: 200),
    this.showCurve = Curves.easeOutCubic,
    this.dismissCurve = Curves.easeInCubic,
    this.horizontalOffset = 0.0,
    this.showOnHoverAfter = const Duration(seconds: 1),
  }) : id = id ?? Xid().toString(),
       // Default: slightly above anchor (5 px)
       floatingVerticalPadding = verticalPadding ?? 5.0;

  /// Creates a `BubbleLabelContent`.
  BubbleLabelContent({
    String? id,
    this.bubbleColor,
    this.borderColor,
    this.borderWidth = 1.5,
    this.borderRadius = 10.0,
    this.contentPadding,
    this.child,
    this.backgroundOverlayLayerOpacity,
    // label size is derived from child
    double? verticalPadding,
    this.shouldActivateOnLongPressOnAllPlatforms = false,
    this.positionOverride,
    this.dismissOnBackgroundTap = false,
    this.shouldIgnorePointer = true,
    this.onTapInside,
    this.onTapOutside,
    this.animationDuration = const Duration(milliseconds: 200),
    this.showCurve = Curves.easeOutCubic,
    this.dismissCurve = Curves.easeInCubic,
    this.horizontalOffset = 0.0,
    this.showOnHoverAfter = const Duration(seconds: 1),
  }) : id = id ?? Xid().toString(),
       floatingVerticalPadding = verticalPadding ?? 5.0,
       _childWidgetRenderBox = null;

  // Computed anchor position based on override or render box
  RenderBox? get _renderBox => _childWidgetRenderBox;

  /// computed anchor position based on override or render box
  Offset get anchorPosition =>
      positionOverride ??
      (_renderBox != null && _renderBox!.attached
          ? _renderBox!.localToGlobal(Offset.zero)
          : const Offset(0, 0));

  /// Computed anchor size
  Size get anchorSize => positionOverride != null
      ? const Size(100, 40)
      : (_renderBox?.size ?? const Size(100, 40));

  /// Returns a copy of this `BubbleLabelContent` with the given fields
  /// replaced by new values. Any parameter that is `null` will preserve
  /// the original value from the current instance.
  BubbleLabelContent copyWith({
    Color? bubbleColor,
    Color? borderColor,
    double? borderWidth,
    double? borderRadius,
    EdgeInsetsGeometry? contentPadding,
    double? floatingVerticalPadding,
    Widget? child,
    double? backgroundOverlayLayerOpacity,
    bool? shouldActiveOnLongPressOnAllPlatforms,
    String? id,
    Offset? positionOverride,
    bool? shouldIgnorePointer,
    void Function(TapDownDetails event)? onTapInside,
    void Function(TapDownDetails event)? onTapOutside,
    Duration? animationDuration,
    Curve? showCurve,
    Curve? dismissCurve,
    double? horizontalOffset,
    Duration? showOnHoverAfter,
  }) {
    return BubbleLabelContent._internal(
      id: id ?? this.id,
      bubbleColor: bubbleColor ?? this.bubbleColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      contentPadding: contentPadding ?? this.contentPadding,
      verticalPadding: floatingVerticalPadding ?? this.floatingVerticalPadding,
      child: child ?? this.child,
      backgroundOverlayLayerOpacity:
          backgroundOverlayLayerOpacity ?? this.backgroundOverlayLayerOpacity,
      shouldActivateOnLongPressOnAllPlatforms:
          shouldActiveOnLongPressOnAllPlatforms ??
          shouldActivateOnLongPressOnAllPlatforms,
      childWidgetRenderBox: _childWidgetRenderBox,
      positionOverride: positionOverride ?? this.positionOverride,
      dismissOnBackgroundTap: dismissOnBackgroundTap,
      shouldIgnorePointer: shouldIgnorePointer ?? this.shouldIgnorePointer,
      onTapInside: onTapInside ?? this.onTapInside,
      onTapOutside: onTapOutside ?? this.onTapOutside,
      animationDuration: animationDuration ?? this.animationDuration,
      showCurve: showCurve ?? this.showCurve,
      dismissCurve: dismissCurve ?? this.dismissCurve,
      horizontalOffset: horizontalOffset ?? this.horizontalOffset,
      showOnHoverAfter: showOnHoverAfter ?? this.showOnHoverAfter,
    );
  }

  BubbleLabelContent _withRenderBox(RenderBox? renderBox) {
    return BubbleLabelContent._internal(
      id: id,
      bubbleColor: bubbleColor,
      borderColor: borderColor,
      borderWidth: borderWidth,
      borderRadius: borderRadius,
      contentPadding: contentPadding,
      child: child,
      backgroundOverlayLayerOpacity: backgroundOverlayLayerOpacity,
      verticalPadding: floatingVerticalPadding,
      shouldActivateOnLongPressOnAllPlatforms:
          shouldActivateOnLongPressOnAllPlatforms,
      childWidgetRenderBox: renderBox,
      positionOverride: positionOverride,
      dismissOnBackgroundTap: dismissOnBackgroundTap,
      shouldIgnorePointer: shouldIgnorePointer,
      onTapInside: onTapInside,
      onTapOutside: onTapOutside,
      animationDuration: animationDuration,
      showCurve: showCurve,
      dismissCurve: dismissCurve,
      horizontalOffset: horizontalOffset,
      showOnHoverAfter: showOnHoverAfter,
    );
  }
}

/// A simple controller API used to show and dismiss a `BubbleLabel`
/// overlay from anywhere in the application.
///
/// Use `BubbleLabel.show` to display a bubble and `BubbleLabel.dismiss`
/// to remove it. The `controller` getter exposes the current
/// `BubbleLabelContent` state so you can read or update the content
/// directly when needed.
///
/// No wrapper widget is required! The app just needs to use MaterialApp,
/// CupertinoApp, or have an Overlay widget in the widget tree.
class BubbleLabel {
  /// Default constructor for `BubbleLabel`.
  BubbleLabel();

  //-------------------------------------------------------------//

  /// The injected state that holds the current [BubbleLabelContent].
  ///
  /// This can be used to read the active bubble content, or to update
  /// it without calling `show` again.
  static Injected<BubbleLabelContent?> get controller =>
      _bubbleLabelContentController;

  static Injected<bool?> get _animationController =>
      _bubbleLabelIsActiveAnimationController;

  //-------------------------------------------------------------//

  /// Returns `true` when a bubble is currently active and visible.
  static bool get isActive => controller.state != null;

  /// Returns `true` when a bubble is currently active and visible by id.
  static bool isActiveById(String? id) =>
      id == null ? false : controller.state?.id == id;

  /// The group ID object used by the bubble's TapRegion.
  ///
  /// External widgets can wrap themselves with a `TapRegion` using this
  /// `groupId` to be considered "inside" the bubble. This prevents
  /// `dismissOnBackgroundTap` from triggering when tapping those widgets.
  ///
  /// Example:
  /// ```dart
  /// TapRegion(
  ///   groupId: BubbleLabel.tapRegionGroupId,
  ///   child: MyWidget(),
  /// )
  /// ```
  static Object get tapRegionGroupId => _bubbleLabelTapRegionGroupId;

  //-------------------------------------------------------------//

  /// Returns the animation effects to apply when the bubble appears
  /// and disappears.
  ///
  /// This is used internally to animate the bubble.
  static List<Effect<dynamic>> _getEffects() {
    List<Effect<dynamic>> effects = [];
    final content = controller.state;
    final duration =
        content?.animationDuration ?? const Duration(milliseconds: 200);
    final showCurve = content?.showCurve ?? Curves.easeOutCubic;
    final dismissCurve = content?.dismissCurve ?? Curves.easeInCubic;

    if (_bubbleLabelIsActiveAnimationController.state != null) {
      if (_bubbleLabelIsActiveAnimationController.state!) {
        // Fade in while growing out of the tip and rising into place.
        effects = [
          FadeEffect(begin: 0, end: 1, duration: duration, curve: showCurve),
          ScaleEffect(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1, 1),
            alignment: Alignment.bottomCenter,
            duration: duration,
            curve: showCurve,
          ),
          MoveEffect(
            begin: const Offset(0, 6),
            end: const Offset(0, -1),
            duration: duration,
            curve: showCurve,
          ),
        ];
      } else {
        // Mirror of the show animation: fade out while shrinking toward
        // the tip and sinking slightly. All effects run together so the
        // bubble is fully transparent when the overlay entry is removed.
        effects = [
          FadeEffect(begin: 1, end: 0, duration: duration, curve: dismissCurve),
          ScaleEffect(
            begin: const Offset(1, 1),
            end: const Offset(0.95, 0.95),
            alignment: Alignment.bottomCenter,
            duration: duration,
            curve: dismissCurve,
          ),
          MoveEffect(
            begin: const Offset(0, -1),
            end: const Offset(0, 4),
            duration: duration,
            curve: dismissCurve,
          ),
        ];
      }
    }

    return effects;
  }

  //-------------------------------------------------------------//

  /// Show a bubble overlay with the provided [bubbleContent].
  ///
  /// If `animate` is true (default) the opening animation will be
  /// played. If another bubble is active, it is dismissed first and
  /// then the new one is shown.
  ///
  /// `context` is required and serves two purposes:
  /// 1. Finding the Overlay widget in the widget tree
  /// 2. As the anchor widget for positioning (if no `anchorKey` or
  ///    `positionOverride` is provided)
  ///
  /// `anchorKey` is optional. If provided, the bubble will be anchored to
  /// that widget. If not provided and no `positionOverride` is set, the
  /// bubble will be anchored to the widget associated with `context`.
  ///
  /// Requires: An Overlay widget in the widget tree (provided by
  /// MaterialApp, CupertinoApp, or manually added).
  static Future<void> show({
    required BuildContext context,
    required BubbleLabelContent bubbleContent,
    bool animate = true,
    GlobalKey? anchorKey,
  }) async {
    var content = bubbleContent;

    // Use the provided context for overlay lookup
    final targetContext = context;

    // Try root overlay first (works in most cases with MaterialApp/CupertinoApp)
    OverlayState? overlay = Overlay.maybeOf(targetContext, rootOverlay: true);

    // Fallback to nearest overlay
    overlay ??= Overlay.maybeOf(targetContext, rootOverlay: false);

    if (overlay == null) {
      _throwOverlayError();
      return;
    }

    // Resolve render box BEFORE any async gaps to avoid lint warning
    // "Don't use BuildContext across async gaps"
    RenderBox? renderBox;
    if (anchorKey != null) {
      renderBox = _resolveAnchorRenderBox(anchorKey);
    } else if (content.positionOverride == null) {
      // Use the context's render object as the anchor
      final renderObject = context.findRenderObject();
      if (renderObject is RenderBox) {
        renderBox = renderObject;
      }
    }

    // Capture the Overlay's RenderBox for coordinate conversion.
    // This is needed to properly position bubbles when ancestor widgets
    // contain transforms (e.g., ForcePhoneSizeOnWeb, Transform.scale).
    RenderBox? overlayRenderBox;
    final overlayContext = overlay.context;
    final overlayRenderObject = overlayContext.findRenderObject();
    if (overlayRenderObject is RenderBox) {
      overlayRenderBox = overlayRenderObject;
    }

    //dismiss the previous bubble (just in case)
    if (BubbleLabel.isActive) {
      // When replacing an active bubble, honor the caller's animate flag.
      await BubbleLabel.dismiss(animate: animate);
      if (!targetContext.mounted) return;
    }

    // Set the overlayRenderBox AFTER dismiss to avoid it being cleared
    // when replacing an active bubble with a new one.
    _bubbleLabelOverlayRenderBoxController.state = overlayRenderBox;

    if (animate) {
      BubbleLabel._animationController.state = true;
    }

    if (renderBox != null && renderBox != content._renderBox) {
      content = content._withRenderBox(renderBox);
    }

    // Store the anchor key for dynamic position tracking (null if using context)
    _activeAnchorKey = anchorKey;

    //set the new bubble content
    BubbleLabel.controller.update<BubbleLabelContent?>((state) => content);

    // Insert entries using the pre-resolved overlay
    _insertOverlayEntries(content, context: targetContext);
  }

  //-------------------------------------------------------------//

  /// Dismiss the currently active bubble.
  ///
  /// If `animate` is true (default) the closing animation will be
  /// played. If `animate` is false the bubble is removed immediately
  /// (useful for testing or when you need an immediate dismissal).
  static Future<void> dismiss({bool animate = true}) async {
    // Cancel any pending dismiss animation timer and complete its future
    _dismissAnimationTimer?.cancel();
    _dismissAnimationTimer = null;
    if (_dismissCompleter != null && !_dismissCompleter!.isCompleted) {
      _dismissCompleter!.complete();
    }
    _dismissCompleter = null;

    if (animate) {
      // trigger the 'dismiss' animation
      BubbleLabel._animationController.state = false;

      // Use a Completer to allow awaiting the timer completion
      final completer = Completer<void>();
      _dismissCompleter = completer;

      // Use the content's animation duration + a small buffer so the
      // entries are removed right after the exit animation completes.
      final content = controller.state;
      final dismissDelay =
          (content?.animationDuration ?? const Duration(milliseconds: 200)) +
          const Duration(milliseconds: 50);

      _dismissAnimationTimer = Timer(dismissDelay, () {
        _dismissAnimationTimer = null;
        _activeAnchorKey = null; // Clear anchor key
        _bubbleLabelOverlayRenderBoxController.state =
            null; // Clear overlay reference
        _removeOverlayEntries();
        BubbleLabel._animationController.state = null;
        BubbleLabel.controller.state = null;
        if (!completer.isCompleted) {
          completer.complete();
        }
        if (identical(_dismissCompleter, completer)) {
          _dismissCompleter = null;
        }
      });

      return completer.future;
    } else {
      // no animation -> remove immediately
      _activeAnchorKey = null; // Clear anchor key
      _bubbleLabelOverlayRenderBoxController.state =
          null; // Clear overlay reference
      _removeOverlayEntries();
      BubbleLabel._animationController.state = null;
      BubbleLabel.controller.state = null;
    }
  }

  //-------------------------------------------------------------//

  /// Updates the currently active bubble's content properties.
  ///
  /// Use this to reactively update bubble properties while it's displayed,
  /// such as changing `shouldIgnorePointer` when a toggle changes.
  ///
  /// Only updates if a bubble is currently active. Returns `true` if
  /// the update was applied, `false` if no bubble is active.
  ///
  /// Example:
  /// ```dart
  /// BubbleLabel.updateContent(shouldIgnorePointer: newValue);
  /// ```
  static bool updateContent({
    Widget? child,
    Color? bubbleColor,
    double? backgroundOverlayLayerOpacity,
    double? floatingVerticalPadding,
    bool? shouldActiveOnLongPressOnAllPlatforms,
    Offset? positionOverride,
    bool? shouldIgnorePointer,
  }) {
    if (!isActive || controller.state == null) {
      return false;
    }

    final currentContent = controller.state!;
    controller.state = currentContent.copyWith(
      child: child,
      bubbleColor: bubbleColor,
      backgroundOverlayLayerOpacity: backgroundOverlayLayerOpacity,
      floatingVerticalPadding: floatingVerticalPadding,
      shouldActiveOnLongPressOnAllPlatforms:
          shouldActiveOnLongPressOnAllPlatforms,
      positionOverride: positionOverride,
      shouldIgnorePointer: shouldIgnorePointer,
    );
    return true;
  }

  //-------------------------------------------------------------//

  static void _throwOverlayError() {
    throw FlutterError(
      'BubbleLabel could not find an Overlay widget.\n\n'
      'This typically happens when:\n'
      '  • Your app does not use MaterialApp or CupertinoApp\n'
      '  • The widget tree has complex nesting with custom overlays\n\n'
      'Solutions:\n'
      '  1. Ensure MaterialApp/CupertinoApp is at the root of your app\n'
      '  2. Pass context explicitly: BubbleLabel.show(context: context, anchorKey: key, ...)\n'
      '  3. Wrap your widget in Builder to get proper context\n\n'
      'Example:\n'
      '  BubbleLabel.show(\n'
      '    context: context,  // Pass context here\n'
      '    anchorKey: myKey,\n'
      '    bubbleContent: BubbleLabelContent(...),\n'
      '  )\n',
    );
  }

  /// Inserts the background overlay and bubble entries into the Overlay.
  static void _insertOverlayEntries(
    BubbleLabelContent content, {
    BuildContext? context,
  }) {
    final layerSeq = ++_bubbleLabelLayerCounter;
    final backgroundLayerId = 'bubble_label_background_$layerSeq';
    final bubbleLayerId = 'bubble_label_bubble_$layerSeq';

    // Background is registered first, so its activation order is lower and
    // the bubble stays above it.
    OverlayInterleaveManager.registerLayer(
      id: backgroundLayerId,
      activationOrder: OverlayActivationOrder.next(),
      stackLevel: PopOverlayStackLevels.overlay,
      context: context,
      builder: () => OnBuilder(
        listenToMany: [
          BubbleLabel._animationController,
          BubbleLabel.controller,
        ],
        builder: () => _BackgroundOverlayWidget(
          content: BubbleLabel.controller.state,
          isActive: BubbleLabel._animationController.state,
        ),
      ),
    );

    OverlayInterleaveManager.registerLayer(
      id: bubbleLayerId,
      activationOrder: OverlayActivationOrder.next(),
      stackLevel: PopOverlayStackLevels.overlay,
      context: context,
      builder: () => Stack(
        clipBehavior: Clip.none,
        children: [
          OnBuilder(
            listenToMany: [
              BubbleLabel.controller,
              BubbleLabel._animationController,
            ],
            builder: () {
              //if there is no bubble content, return an empty widget
              if (BubbleLabel.controller.state == null) {
                return const SizedBox();
              }

              //return the bubble widget
              return _BubbleBuildWidget(
                content: BubbleLabel.controller.state!,
                effects: BubbleLabel._getEffects(),
                isActive: BubbleLabel._animationController.state,
                shouldIgnorePointer:
                    BubbleLabel.controller.state!.shouldIgnorePointer,
                overlayRenderBox: _bubbleLabelOverlayRenderBoxController.state,
              );
            },
          ),
        ],
      ),
    );

    // Store the layer ids so they can be unregistered
    _bubbleLabelBackgroundLayerIdController.state = backgroundLayerId;
    _bubbleLabelBubbleLayerIdController.state = bubbleLayerId;
  }

  //-------------------------------------------------------------//

  /// Removes the overlay entries from the Overlay.
  static void _removeOverlayEntries() {
    final backgroundLayerId = _bubbleLabelBackgroundLayerIdController.state;
    final bubbleLayerId = _bubbleLabelBubbleLayerIdController.state;

    if (backgroundLayerId != null) {
      OverlayInterleaveManager.unregisterLayer(backgroundLayerId);
    }

    if (bubbleLayerId != null) {
      OverlayInterleaveManager.unregisterLayer(bubbleLayerId);
    }

    _bubbleLabelBackgroundLayerIdController.state = null;
    _bubbleLabelBubbleLayerIdController.state = null;
  }

  //-------------------------------------------------------------//

  static RenderBox? _resolveAnchorRenderBox(GlobalKey? anchorKey) {
    if (anchorKey == null) {
      return null;
    }

    final context = anchorKey.currentContext;
    if (context == null) {
      return null;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is RenderBox) {
      return renderObject;
    }

    return null;
  }
}
