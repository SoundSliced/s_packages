import 'dart:collection';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:s_packages/post_frame/src/post_frame.dart';

/// A specialized scroll controller that enables programmatic scrolling to specific
/// indexed items within a scrollable list.
///
/// This controller extends the functionality of a standard [ScrollController] by
/// maintaining a registry of [GlobalKey]s associated with list item indices. This
/// allows for precise scrolling to any item in the list by its index, even if the
/// item hasn't been built yet or is off-screen.
///
/// The controller uses viewport offset calculations to smoothly animate the scroll
/// position and bring the target item into view. It includes intelligent handling
/// for edge cases like scrolling to the last item and off-screen items.
///
/// Example usage:
/// ```dart
/// final controller = IndexedScrollController(
///   duration: Duration(milliseconds: 300),
///   alignment: 0.2, // Position item at 20% from top
/// );
///
/// // Later, scroll to index 10
/// controller.scrollToIndex(10);
/// ```
///
/// See also:
///  * [IndexedScrollTag], which registers items with this controller
///  * [IndexScrollListViewBuilder], which integrates this controller with ListView
class IndexedScrollController {
  /// Creates an [IndexedScrollController].
  ///
  /// All parameters are optional and have sensible defaults.
  ///
  /// * [scrollController]: The underlying scroll controller. If null, a new one is created.
  /// * [duration]: Default animation duration when scrolling to an index (default: 500ms).
  /// * [curve]: The animation curve to use for scrolling (default: [Curves.easeOut]).
  /// * [alignment]: The vertical/horizontal alignment of the target item (0.0 to 1.0).
  ///   - 0.0 aligns the item at the start (top/left)
  ///   - 0.5 centers the item
  ///   - 1.0 aligns the item at the end (bottom/right)
  ///   Default is 0.2 (20% from the start).
  /// * [alignmentPolicy]: Whether to scroll at all when the target is already
  ///   visible.
  ///   - [ScrollPositionAlignmentPolicy.explicit] always scrolls and aligns the
  ///     item at [alignment].
  ///   - [ScrollPositionAlignmentPolicy.keepVisibleAtStart] scrolls only when
  ///     the item's leading edge is before the viewport start.
  ///   - [ScrollPositionAlignmentPolicy.keepVisibleAtEnd] scrolls only when the
  ///     item's trailing edge is past the viewport end.
  ///   Default is [ScrollPositionAlignmentPolicy.explicit].
  /// * [endOfFramePasses]: Number of frame passes to wait at end of scroll (default: 6).
  /// * [maxFramePasses]: Maximum number of frames to wait before scrolling (default: 12).
  IndexedScrollController({
    ScrollController? scrollController,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeOut,
    this.alignment = 0.2,
    this.alignmentPolicy = ScrollPositionAlignmentPolicy.explicit,
    this.endOfFramePasses = 6,
    this.maxFramePasses = 12,
  }) : _ownsScrollController = scrollController == null,
       _scrollController = scrollController ?? ScrollController();

  /// Whether this instance created and owns [_scrollController].
  final bool _ownsScrollController;

  /// The underlying scroll controller used for actual scrolling operations.
  final ScrollController _scrollController;

  /// Default animation duration for scroll operations.
  final Duration duration;

  /// Default animation curve for scroll operations.
  final Curve curve;

  /// Default alignment for positioning items in the viewport (0.0 to 1.0).
  final double alignment;

  /// Default policy for aligning items in the viewport.
  final ScrollPositionAlignmentPolicy alignmentPolicy;

  /// Registry of [GlobalKey]s for the currently built items, keyed by index.
  ///
  /// Only built items are registered, so the registry follows the viewport
  /// rather than the list length — scrolling to index 100000 costs the same
  /// memory as scrolling to index 10.
  final SplayTreeMap<int, GlobalKey> _registeredKeys =
      SplayTreeMap<int, GlobalKey>();

  /// Reverse lookup of [_registeredKeys], making unregistration O(1) instead
  /// of a scan over every built index.
  final Map<GlobalKey, int> _keyIndices = HashMap<GlobalKey, int>.identity();

  /// Number of frame passes to wait at the end of a scroll operation.
  final int endOfFramePasses;

  /// Maximum number of frames to wait before initiating a scroll operation.
  final int maxFramePasses;

  /// Notifies listeners when a programmatic scroll is requested via [scrollToIndex].
  /// Emits the desired target index (before resolution) so consumers can react.
  final ValueNotifier<int?> programmaticScrollIndex = ValueNotifier<int?>(null);

  /// Counter to track scroll operation versions for cancellation.
  /// Incremented each time a new scroll operation is requested, allowing
  /// in-progress operations to detect if they've been superseded.
  int _scrollOperationVersion = 0;

  /// Whether [dispose] has run; in-flight and late calls become no-ops.
  bool _isDisposed = false;

  Object? _indexMappingOwner;
  ({int index, int itemCount})? Function(int index)? _indexMapping;

  /// Maps consumer indices to list slots while [owner] is attached.
  ///
  /// This is intended for composite lists that insert non-data slots. The
  /// owner must remove its mapping when detached.
  void setIndexMapping(
    Object owner,
    ({int index, int itemCount})? Function(int index) mapping,
  ) {
    assert(
      _indexMappingOwner == null || identical(_indexMappingOwner, owner),
      'An IndexedScrollController cannot map indices for multiple lists.',
    );
    _indexMappingOwner = owner;
    _indexMapping = mapping;
  }

  /// Removes the index mapping installed by [owner].
  void clearIndexMapping(Object owner) {
    if (!identical(_indexMappingOwner, owner)) return;
    _indexMappingOwner = null;
    _indexMapping = null;
  }

  /// Provides access to the underlying [ScrollController].
  ///
  /// Use this to access standard scroll controller properties like
  /// position, offset, or to attach listeners.
  ScrollController get controller => _scrollController;

  /// Registers a [GlobalKey] for a specific item index.
  ///
  /// This method is typically called by [IndexedScrollTag] widgets to register
  /// themselves with the controller. The registered key allows the controller
  /// to locate and scroll to the corresponding item.
  ///
  /// * [index]: The item's position in the list (must be non-negative).
  /// * [key]: The [GlobalKey] associated with the item.
  ///
  /// If [index] is negative, the registration is silently ignored.
  void registerKey({required int index, required GlobalKey key}) {
    if (index < 0 || _isDisposed) {
      return;
    }

    // The key may still be registered at another index (a tag rebuilt with a
    // new index without going through [updateKeyIndex]).
    final previousIndex = _keyIndices[key];
    if (previousIndex != null &&
        previousIndex != index &&
        identical(_registeredKeys[previousIndex], key)) {
      _registeredKeys.remove(previousIndex);
    }

    // Whoever held this slot before is no longer reachable by index.
    final replaced = _registeredKeys[index];
    if (replaced != null && !identical(replaced, key)) {
      _keyIndices.remove(replaced);
    }

    _registeredKeys[index] = key;
    _keyIndices[key] = index;
  }

  /// Updates a key's registration from an old index to a new index.
  ///
  /// This is useful when list items are reordered or when the same widget
  /// changes its position in the list. The method safely handles the transition
  /// by first removing the old registration and then adding the new one.
  ///
  /// * [oldIndex]: The previous index (can be null if this is a new registration).
  /// * [newIndex]: The new index for this key.
  /// * [key]: The [GlobalKey] being moved.
  ///
  /// If [oldIndex] is null or invalid, only the new registration is performed.
  void updateKeyIndex({
    required int? oldIndex,
    required int newIndex,
    required GlobalKey key,
  }) {
    // Remove the old registration if it exists and still belongs to [key].
    if (oldIndex != null && oldIndex >= 0) {
      if (identical(_registeredKeys[oldIndex], key)) {
        _registeredKeys.remove(oldIndex);
      }
      _keyIndices.remove(key);
    }

    // Register at the new index
    registerKey(index: newIndex, key: key);
  }

  /// Unregisters a [GlobalKey] from the controller.
  ///
  /// This is typically called when a widget is being disposed. The method
  /// removes the key from the registry and trims any trailing null entries
  /// to keep the registry compact.
  ///
  /// * [key]: The [GlobalKey] to unregister.
  ///
  /// If the key is not found, this method has no effect.
  void unregisterKey(GlobalKey key) {
    final index = _keyIndices.remove(key);
    if (index == null) {
      return;
    }
    // A newer key may have taken this slot since; only clear our own.
    if (identical(_registeredKeys[index], key)) {
      _registeredKeys.remove(index);
    }
  }

  /// Internal method that performs the actual scroll operation.
  ///
  /// Resolves the target index, brings the row into the built range when it is
  /// still off-screen, then aligns it in the viewport.
  ///
  /// Special handling:
  /// - The last built row is aligned with 1.0 so it stays fully visible at the
  ///   end of the list.
  /// - Off-screen items are reached with short estimate hops before the final
  ///   animation, and never snap back to a stale index.
  /// - Operations superseded by a newer request stop immediately.
  Future<void> _scrollToIndex(
    int index, {
    Duration? durationOverride,
    Curve? curveOverride,
    double? alignmentOverride,
    ScrollPositionAlignmentPolicy? alignmentPolicyOverride,
    required int? itemCount,
    required int operationVersion,
  }) async {
    if (_isCancelled(operationVersion)) {
      return;
    }

    var safeIndex = _resolveIndex(index);
    if (safeIndex == null) {
      return; // No registered items available
    }

    // The exact row is not built yet: hop towards its estimated offset so the
    // list builds it, then align it precisely.
    if (index != safeIndex &&
        itemCount != null &&
        index < itemCount &&
        _scrollController.hasClients &&
        _scrollController.position.hasContentDimensions) {
      final reached = await _hopTowardsIndex(
        index,
        itemCount: itemCount,
        currentIndex: safeIndex,
        durationOverride: durationOverride,
        curveOverride: curveOverride,
        operationVersion: operationVersion,
      );
      if (_isCancelled(operationVersion)) {
        return;
      }
      // `null` means the hops found nothing closer: staying at the estimated
      // offset is better than animating back to where we came from.
      if (reached == null) {
        return;
      }
      safeIndex = reached;
    }

    await _revealRegisteredIndex(
      safeIndex,
      durationOverride: durationOverride,
      curveOverride: curveOverride,
      alignmentOverride: alignmentOverride,
      alignmentPolicyOverride: alignmentPolicyOverride,
      operationVersion: operationVersion,
    );
  }

  /// Whether [operationVersion] has been superseded by a newer request or the
  /// controller has been disposed.
  bool _isCancelled(int operationVersion) =>
      _isDisposed || operationVersion != _scrollOperationVersion;

  /// Duration of an intermediate estimate hop, capped so a far jump still feels
  /// like one gesture instead of two full animations.
  Duration _hopDuration(Duration? durationOverride) {
    final total = durationOverride ?? duration;
    return total < const Duration(milliseconds: 150)
        ? total
        : const Duration(milliseconds: 150);
  }

  /// Animates towards the estimated offset of [index] until the list builds a
  /// row closer to it.
  ///
  /// Returns the best index found, or `null` when the hops produced nothing
  /// better than [currentIndex] (the caller then keeps the estimated offset).
  Future<int?> _hopTowardsIndex(
    int index, {
    required int itemCount,
    required int currentIndex,
    required int operationVersion,
    Duration? durationOverride,
    Curve? curveOverride,
  }) async {
    var resolved = currentIndex;

    // Three hops are enough for a uniform list: the first lands near the target
    // and the next ones only correct errors in the extent estimate.
    for (var attempt = 0; attempt < 3; attempt++) {
      if (_isCancelled(operationVersion)) {
        return resolved;
      }

      final position = _scrollController.position;
      final targetOffset = _estimateOffset(index, itemCount, position);

      // Re-estimating can land exactly where we already are; animating 0 px
      // would still burn the whole duration.
      if ((targetOffset - position.pixels).abs() > 0.5) {
        await _scrollController.animateTo(
          targetOffset,
          duration: attempt == 0
              ? _hopDuration(durationOverride)
              : (durationOverride ?? duration),
          curve: curveOverride ?? curve,
        );
        if (_isCancelled(operationVersion)) {
          return resolved;
        }
      }

      // Let the rows built by this scroll reach the tree before resolving.
      await _waitForBuild();
      if (_isCancelled(operationVersion)) {
        return resolved;
      }

      final next = _resolveIndex(index);
      if (next == null) {
        return null;
      }
      if (next == index) {
        return next;
      }
      if (next == resolved) {
        break; // Hopping made no progress.
      }
      resolved = next;
    }

    return resolved == currentIndex ? null : resolved;
  }

  /// Waits for the frame started by a hop to finish building and laying out.
  ///
  /// The timer (rather than `SchedulerBinding.endOfFrame`) keeps the scroll
  /// path drivable from widget tests: a future chained across frames from
  /// inside a post-frame callback never completes under `WidgetTester.pump`.
  Future<void> _waitForBuild() => Future<void>.delayed(Duration.zero);

  /// Estimated scroll offset of [index], assuming roughly uniform row extents.
  double _estimateOffset(int index, int itemCount, ScrollPosition position) {
    if (index <= 0) {
      return 0.0;
    }
    if (index >= itemCount - 1) {
      return position.maxScrollExtent;
    }
    final estimated =
        (index / itemCount) *
        (position.maxScrollExtent + position.viewportDimension);
    return estimated.clamp(0.0, position.maxScrollExtent);
  }

  /// Aligns the row registered at [safeIndex] in the viewport.
  ///
  /// The effective policy follows [ScrollPositionAlignmentPolicy] semantics:
  /// [ScrollPositionAlignmentPolicy.explicit] aligns the row at the requested
  /// alignment, while the `keepVisible` policies only scroll in the direction
  /// needed to bring the corresponding edge back into view.
  Future<void> _revealRegisteredIndex(
    int safeIndex, {
    Duration? durationOverride,
    Curve? curveOverride,
    double? alignmentOverride,
    ScrollPositionAlignmentPolicy? alignmentPolicyOverride,
    required int operationVersion,
  }) async {
    if (_isCancelled(operationVersion)) {
      return;
    }

    final context = _registeredKeys[safeIndex]?.currentContext;
    if (context == null || !context.mounted || !_scrollController.hasClients) {
      return; // Not built, already disposed, or list detached
    }

    final ro = context.findRenderObject();
    final viewport = ro != null ? RenderAbstractViewport.of(ro) : null;
    if (ro == null || viewport == null) {
      return;
    }

    final position = _scrollController.position;
    final isLastItem = _lastRegisteredIndex() == safeIndex;
    final align = (alignmentOverride ?? (isLastItem ? 1.0 : alignment)).clamp(
      0.0,
      1.0,
    );

    double target;
    switch (alignmentPolicyOverride ?? alignmentPolicy) {
      case ScrollPositionAlignmentPolicy.explicit:
        target = viewport.getOffsetToReveal(ro, align).offset;
      case ScrollPositionAlignmentPolicy.keepVisibleAtStart:
        target = viewport.getOffsetToReveal(ro, 0.0).offset;
        if (target > position.pixels) {
          target = position.pixels; // Already at or past the start: stay put.
        }
      case ScrollPositionAlignmentPolicy.keepVisibleAtEnd:
        target = viewport.getOffsetToReveal(ro, 1.0).offset;
        if (target < position.pixels) {
          target = position.pixels; // Already at or before the end: stay put.
        }
    }

    final clamped = target.clamp(0.0, position.maxScrollExtent);
    if ((clamped - position.pixels).abs() <= 0.5) {
      // Already there: settle any in-flight scroll instead of animating 0 px.
      position.jumpTo(clamped);
      return;
    }

    await _scrollController.animateTo(
      clamped,
      duration: durationOverride ?? duration,
      curve: curveOverride ?? curve,
    );
  }

  /// Scrolls to the item at the given [index] with animation.
  ///
  /// This is the primary method for programmatically scrolling to a specific
  /// item. It uses [PostFrame.postFrame] to ensure the target widget has been
  /// built and laid out before attempting to scroll.
  ///
  /// The method intelligently handles several edge cases:
  /// - If the exact index isn't registered, it finds the nearest available index
  /// - Automatically waits for widgets to be built before scrolling
  /// - Special handling for scrolling to the last item in the list
  ///
  /// Parameters:
  /// * [index]: The target item's index (will be clamped to available range).
  /// * [duration]: Animation duration (overrides default if provided).
  /// * [curveOverride]: Animation curve (overrides default if provided).
  /// * [alignmentOverride]: Viewport alignment (overrides default if provided).
  /// * [alignmentPolicyOverride]: Alignment policy (overrides default if provided).
  /// * [maxFrameDelay]: Maximum frames to wait before scrolling (default: 12).
  /// * [endOfFrameDelay]: Frames to wait at end of scroll (default: 6).
  /// * [itemCount]: Total number of items in the list (used for estimation when scrolling to unbuilt items).
  ///
  /// Returns a [Future] that completes when the scroll animation finishes.
  ///
  /// Example:
  /// ```dart
  /// // Scroll to index 20 with custom duration
  /// await controller.scrollToIndex(
  ///   20,
  ///   duration: Duration(milliseconds: 500),
  ///   alignmentOverride: 0.5, // Center the item
  /// );
  /// ```
  Future<void> scrollToIndex(
    int index, {
    Duration? duration,
    Curve? curveOverride,
    double? alignmentOverride,
    ScrollPositionAlignmentPolicy? alignmentPolicyOverride,
    int? maxFrameDelay,
    int? endOfFrameDelay,
    required int? itemCount,
  }) {
    if (_isDisposed) {
      return Future<void>.value();
    }

    // Resolve the mapping first: an index that maps to no list slot must not
    // emit a scroll intent, otherwise listeners report a position that was
    // never reached.
    final mapping = _indexMapping;
    final mapped = mapping?.call(index);
    if (mapping != null && mapped == null) {
      return Future<void>.value();
    }

    // Emit programmatic scroll intent for listeners (e.g., widget callbacks)
    programmaticScrollIndex.value = index;

    // Increment the operation version to cancel any in-progress scroll operations
    final currentVersion = ++_scrollOperationVersion;

    return PostFrame.postFrame(
      scrollControllers: [_scrollController],
      maxWaitFrames: maxFrameDelay ?? maxFramePasses,
      endOfFramePasses: endOfFrameDelay ?? endOfFramePasses,
      () => _scrollToIndex(
        mapped?.index ?? index,
        durationOverride: duration,
        curveOverride: curveOverride,
        alignmentOverride: alignmentOverride,
        alignmentPolicyOverride: alignmentPolicyOverride,
        itemCount: mapped?.itemCount ?? itemCount,
        operationVersion: currentVersion,
      ),
    );
  }

  /// Resolves a desired index to the nearest registered index.
  ///
  /// 1. Exact index registered → returned as is (the fast path).
  /// 2. Otherwise the desired index is clamped into the registered range and the
  ///    nearest registered index at or below it is used, falling back to the one
  ///    at or above it.
  ///
  /// The registry is a sorted map, so this is O(log n) and independent of how
  /// far down the list the desired index is.
  ///
  /// Returns:
  /// * The resolved index if any registered indices exist
  /// * `null` if no indices are currently registered
  int? _resolveIndex(int desiredIndex) {
    if (_registeredKeys.isEmpty) {
      return null;
    }
    if (_registeredKeys.containsKey(desiredIndex)) {
      return desiredIndex;
    }

    final first = _registeredKeys.firstKey()!;
    final last = _registeredKeys.lastKey()!;
    if (desiredIndex <= first) {
      return first;
    }
    if (desiredIndex >= last) {
      return last;
    }

    return _registeredKeys.lastKeyBefore(desiredIndex) ??
        _registeredKeys.firstKeyAfter(desiredIndex);
  }

  /// Finds the highest index with a registered key.
  ///
  /// This is used to detect when scrolling to the last item in the list,
  /// which requires special handling to ensure full visibility.
  ///
  /// Returns:
  /// * The highest registered index
  /// * `null` if no keys are registered
  int? _lastRegisteredIndex() =>
      _registeredKeys.isEmpty ? null : _registeredKeys.lastKey();

  /// Disposes of the underlying scroll controller if it was created by this instance.
  ///
  /// Call this method when you no longer need the controller to free up resources.
  /// Only call this if you created the controller without providing an external
  /// [ScrollController]. If you provided your own [ScrollController], you are
  /// responsible for disposing it.
  void dispose() {
    _isDisposed = true;
    // Supersede any in-flight scroll operation.
    _scrollOperationVersion++;
    programmaticScrollIndex.dispose();
    if (_ownsScrollController) {
      _scrollController.dispose();
    }
  }
}
