import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// A drop-in replacement for [TweenAnimationBuilder] that drives frames via
/// [SchedulerBinding.scheduleFrameCallback] (VSync-locked at the display's
/// native refresh rate, including 120Hz) without relying on a [TickerProvider],
/// so it survives hot restarts and Flutter Web lifecycle transitions without
/// disposed-ticker assertions while still respecting [TickerMode].
class STweenAnimationBuilder<T> extends StatefulWidget {
  const STweenAnimationBuilder({
    super.key,
    required this.tween,
    required this.duration,
    required this.builder,
    this.child,
    this.curve = Curves.linear,
    this.onEnd,
    this.animationKey,
    this.autoRepeat = false,
    this.delay,
    this.repeatCount,
  });

  final Tween<T> tween;
  final Duration duration;
  final Curve curve;
  final Widget? child;
  final Widget Function(BuildContext context, T value, Widget? child) builder;
  final VoidCallback? onEnd;
  final Object? animationKey;
  final bool autoRepeat;

  /// Delay before the animation starts. Applied on initial build
  /// and each time the animation restarts (key change, repeat).
  final Duration? delay;

  /// Number of times to repeat the animation. If null and [autoRepeat]
  /// is true, repeats indefinitely. Ignored when [autoRepeat] is false.
  final int? repeatCount;

  @override
  State<STweenAnimationBuilder<T>> createState() =>
      _STweenAnimationBuilderState<T>();
}

class _STweenAnimationBuilderState<T> extends State<STweenAnimationBuilder<T>> {
  int? _frameCallbackId;
  Timer? _delayTimer;
  late Tween<T> _activeTween;
  late T _currentValue;

  bool _isRunning = false;
  bool _tickersEnabled = true;
  bool _pendingStartAfterResume = false;
  Duration? _startTimeStamp;
  Duration _pausedElapsed = Duration.zero;
  int _repeatsDone = 0;

  @override
  void initState() {
    super.initState();
    _activeTween = widget.tween;
    if (_activeTween.begin == null) {
      _currentValue = _activeTween.end as T;
      return;
    }
    _currentValue = _activeTween.transform(widget.curve.transform(0.0));
    _startAnimation(notify: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled == _tickersEnabled) return;

    _tickersEnabled = enabled;
    if (!enabled) {
      // Pause frame scheduling when the subtree is offscreen / covered by a
      // route while preserving elapsed progress for seamless resume.
      if (_isRunning) {
        _cancelScheduledFrame();
        if (_startTimeStamp != null) {
          final now = SchedulerBinding.instance.currentFrameTimeStamp;
          final delta = now - _startTimeStamp!;
          if (delta > Duration.zero) {
            _pausedElapsed += delta;
          }
          _startTimeStamp = null;
        }
      }
    } else {
      // Resume where we left off.
      if (_pendingStartAfterResume) {
        _pendingStartAfterResume = false;
        _startAnimationImmediate(notify: false);
      } else if (_isRunning && _frameCallbackId == null) {
        _startTimeStamp = null;
        _scheduleNextFrame();
      }
    }
  }

  @override
  void didUpdateWidget(covariant STweenAnimationBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final keyChanged = widget.animationKey != oldWidget.animationKey;
    final beginChanged = widget.tween.begin != oldWidget.tween.begin;
    final endChanged = widget.tween.end != oldWidget.tween.end;
    final typeChanged = widget.tween.runtimeType != oldWidget.tween.runtimeType;
    final durationChanged = widget.duration != oldWidget.duration;
    final curveChanged = widget.curve != oldWidget.curve;

    if (keyChanged ||
        beginChanged ||
        endChanged ||
        typeChanged ||
        durationChanged ||
        curveChanged) {
      _repeatsDone = 0;
      if (!keyChanged && !beginChanged && !typeChanged && endChanged) {
        // Only `end` changed: retarget smoothly from `_currentValue` to the new
        // `end` (matching Flutter's TweenAnimationBuilder behavior).
        _activeTween = _retargetTween(widget.tween, _currentValue);
      } else {
        _activeTween = widget.tween;
      }
      _startAnimation(notify: false);
      return;
    }

    if (widget.autoRepeat && !oldWidget.autoRepeat && !_isRunning) {
      _activeTween = widget.tween;
      _startAnimation(notify: false);
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    if (mounted) {
      _activeTween = widget.tween;
      _startAnimation(notify: true);
    }
  }

  @override
  void dispose() {
    _stopAnimation();
    super.dispose();
  }

  bool get _canRepeat {
    if (!widget.autoRepeat) return false;
    if (widget.repeatCount == null) return true;
    return _repeatsDone < widget.repeatCount!;
  }

  Tween<T> _retargetTween(Tween<T> source, T current) {
    if (source is ColorTween) {
      return ColorTween(begin: current as Color?, end: source.end as Color?)
          as Tween<T>;
    }
    if (source is IntTween) {
      return IntTween(begin: current as int?, end: source.end as int?)
          as Tween<T>;
    }
    if (source is RectTween) {
      return RectTween(begin: current as Rect?, end: source.end as Rect?)
          as Tween<T>;
    }
    return Tween<T>(begin: current, end: source.end);
  }

  void _startAnimation({required bool notify}) {
    _stopAnimation();

    if (!mounted) {
      return;
    }

    // No-op animation when begin == end (or begin is null): avoid scheduling
    // frames for idle layers.
    if (_activeTween.begin == null || _activeTween.begin == _activeTween.end) {
      _setProgress(1.0, notify: notify);
      return;
    }

    if (widget.delay != null && widget.delay! > Duration.zero) {
      _delayTimer = Timer(widget.delay!, () {
        _delayTimer = null;
        if (!mounted) return;
        if (!_tickersEnabled) {
          _pendingStartAfterResume = true;
          return;
        }
        _startAnimationImmediate(notify: true);
      });
      return;
    }

    _startAnimationImmediate(notify: notify);
  }

  void _startAnimationImmediate({required bool notify}) {
    if (widget.duration <= Duration.zero) {
      _setProgress(1.0, notify: notify);
      widget.onEnd?.call();
      if (_canRepeat && mounted) {
        _repeatsDone++;
        _activeTween = widget.tween;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _startAnimation(notify: true),
        );
      }
      return;
    }

    _isRunning = true;
    _pausedElapsed = Duration.zero;
    // When starting inside an active frame (initState / didUpdateWidget),
    // anchor to the current frame's VSync timestamp so the very next frame
    // advances by the exact inter-frame delta. When starting from idle (e.g.
    // after a delay Timer), leave null so the first _onFrame anchors cleanly.
    final scheduler = SchedulerBinding.instance;
    _startTimeStamp = scheduler.schedulerPhase != SchedulerPhase.idle
        ? scheduler.currentFrameTimeStamp
        : null;

    _setProgress(0.0, notify: notify);

    if (_tickersEnabled) {
      _scheduleNextFrame();
    }
  }

  void _scheduleNextFrame() {
    if (_frameCallbackId != null || !mounted || !_isRunning) return;
    _frameCallbackId = SchedulerBinding.instance.scheduleFrameCallback(
      _onFrame,
    );
  }

  void _cancelScheduledFrame() {
    if (_frameCallbackId != null) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(_frameCallbackId!);
      _frameCallbackId = null;
    }
  }

  void _onFrame(Duration timeStamp) {
    _frameCallbackId = null;
    if (!mounted || !_isRunning || !_tickersEnabled) {
      return;
    }

    _startTimeStamp ??= timeStamp;
    final rawElapsed = timeStamp - _startTimeStamp!;
    final elapsed =
        _pausedElapsed +
        (rawElapsed > Duration.zero ? rawElapsed : Duration.zero);
    final totalMicros = widget.duration.inMicroseconds;
    final nextProgress = (elapsed.inMicroseconds / totalMicros).clamp(0.0, 1.0);

    _setProgress(nextProgress, notify: true);

    if (nextProgress >= 1.0) {
      _isRunning = false;
      _startTimeStamp = null;
      _pausedElapsed = Duration.zero;
      widget.onEnd?.call();
      if (_canRepeat && mounted) {
        _repeatsDone++;
        _activeTween = widget.tween;
        _startAnimation(notify: true);
      }
      return;
    }

    if (mounted && _isRunning && _tickersEnabled) {
      _scheduleNextFrame();
    }
  }

  void _stopAnimation() {
    _cancelScheduledFrame();
    _delayTimer?.cancel();
    _delayTimer = null;
    _isRunning = false;
    _pendingStartAfterResume = false;
    _startTimeStamp = null;
    _pausedElapsed = Duration.zero;
  }

  void _setProgress(double progress, {required bool notify}) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final curvedProgress = widget.curve.transform(clampedProgress);
    final nextValue = _activeTween.transform(curvedProgress);

    if (nextValue == _currentValue) {
      return;
    }

    if (notify) {
      setState(() {
        _currentValue = nextValue;
      });
    } else {
      _currentValue = nextValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _currentValue, widget.child);
  }
}
