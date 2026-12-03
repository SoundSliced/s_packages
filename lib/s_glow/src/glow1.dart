import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class Glow1 extends StatefulWidget {
  /// The child widget that will have the glow effect
  final Widget child;

  /// Whether the glow effect is enabled
  final bool isEnabled;

  /// Maximum opacity of the glow effect (0.0 to 1.0)
  final double opacity;

  /// Color of the glow effect
  final Color? color;

  /// Whether the animation should repeat continuously
  final bool repeatAnimation;

  /// Border radius for the glow effect
  final BorderRadiusGeometry? borderRadius;

  /// Alignment of the stack
  final AlignmentGeometry alignment;

  /// Duration of the glow animation
  final Duration animationDuration;

  /// Animation curve for the glow effect
  final Curve animationCurve;

  /// Blur radius for the glow effect
  final double startScaleRadius, endScaleRadius;

  /// Called when the glow animation completes a cycle.
  final VoidCallback? onAnimationComplete;

  /// Optional gradient to use instead of solid [color] for the glow.
  final Gradient? gradient;

  const Glow1({
    super.key,
    required this.child,
    this.isEnabled = true,
    this.opacity = 0.4,
    this.color,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.repeatAnimation = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    this.animationCurve = Curves.fastEaseInToSlowEaseOut,
    this.startScaleRadius = 1.08,
    this.endScaleRadius = 1.1,
    this.onAnimationComplete,
    this.gradient,
  }) : assert(
         opacity >= 0.0 && opacity <= 1.0,
         'glowOpacity must be between 0.0 and 1.0',
       );

  @override
  State<Glow1> createState() => _Glow1State();
}

class _Glow1State extends State<Glow1> {
  int _animationKey = 0;
  Timer? _repeatTimer;

  @override
  void didUpdateWidget(Glow1 oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isEnabled != oldWidget.isEnabled) {
      _repeatTimer?.cancel();
      _repeatTimer = null;
      if (widget.isEnabled) {
        _animationKey++;
      }
    } else if (widget.isEnabled &&
        (widget.repeatAnimation != oldWidget.repeatAnimation ||
            widget.animationDuration != oldWidget.animationDuration ||
            widget.animationCurve != oldWidget.animationCurve)) {
      _repeatTimer?.cancel();
      _repeatTimer = null;
      _animationKey++;
    }
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }

  void _onAnimationEnd() {
    if (!mounted) return;
    widget.onAnimationComplete?.call();

    if (widget.repeatAnimation && widget.isEnabled) {
      _repeatTimer?.cancel();
      _repeatTimer = Timer(const Duration(milliseconds: 200), () {
        if (mounted && widget.isEnabled) {
          setState(() {
            _animationKey++;
          });
        }
      });
    }
  }

  double _calculateScale(double t) {
    // Breathing effect: go up then back down
    final double scale;
    if (t < 0.5) {
      scale =
          widget.startScaleRadius +
          (widget.endScaleRadius - widget.startScaleRadius) * (t * 2);
    } else {
      scale =
          widget.endScaleRadius -
          (widget.endScaleRadius - widget.startScaleRadius) * ((t - 0.5) * 2);
    }
    return scale < 0.0 ? 0.0 : scale;
  }

  double _calculateOpacity(double t) {
    // Fade in, peak, then fade out; clamp to [0.0, 1.0] for overshoot curves
    // such as Curves.elasticOut or Curves.easeInOutBack.
    final clampedT = t.clamp(0.0, 1.0);
    final double rawOpacity;
    if (clampedT < 0.2) {
      rawOpacity = (widget.opacity * 0.3) * (clampedT / 0.2);
    } else if (clampedT < 0.5) {
      final localT = (clampedT - 0.2) / 0.3;
      rawOpacity = widget.opacity * 0.3 + (widget.opacity * 0.7) * localT;
    } else if (clampedT < 0.75) {
      final localT = (clampedT - 0.5) / 0.25;
      rawOpacity = widget.opacity - (widget.opacity * 0.3) * localT;
    } else {
      final localT = (clampedT - 0.75) / 0.25;
      rawOpacity = widget.opacity * 0.7 * (1.0 - localT);
    }
    return rawOpacity.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEnabled) {
      return widget.child;
    }

    final effectiveGlowColor =
        widget.color ?? Theme.of(context).colorScheme.primary;
    final effectiveBorderRadius =
        widget.borderRadius ?? BorderRadius.circular(12);

    return RepaintBoundary(
      child: STweenAnimationBuilder<double>(
        animationKey: _animationKey,
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: widget.animationDuration,
        curve: widget.animationCurve,
        onEnd: _onAnimationEnd,
        child: widget.child,
        builder: (context, value, child) {
          final scale = _calculateScale(value);
          final opacity = _calculateOpacity(value);

          return SizedBox.fromSize(
            size: null,
            child: Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.hardEdge,
              children: [
                ?child,
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: true,
                    child: Align(
                      alignment: widget.alignment,
                      child: Transform.scale(
                        scaleX: scale * 1.1,
                        scaleY: scale * 1.13,
                        alignment: Alignment.center,
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            decoration: BoxDecoration(
                              color: widget.gradient == null
                                  ? effectiveGlowColor
                                  : null,
                              gradient: widget.gradient,
                              borderRadius: effectiveBorderRadius,
                              boxShadow: [
                                BoxShadow(
                                  color: effectiveGlowColor.withValues(
                                    alpha: opacity * 0.8,
                                  ),
                                  blurRadius: 8.0,
                                  spreadRadius: 2.0,
                                ),
                                BoxShadow(
                                  color: effectiveGlowColor.withValues(
                                    alpha: opacity * 0.4,
                                  ),
                                  blurRadius: 16.0,
                                  spreadRadius: 4.0,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
