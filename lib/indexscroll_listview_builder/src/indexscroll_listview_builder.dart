import 'dart:async';

// Needed on Flutter 3.47.x, where widgets.dart does not export
// ScrollCacheExtent; 3.50 does, hence the lint.
// ignore: unnecessary_import
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/indexscroll_listview_builder/src/indexed_scroll_child.dart';
import 'package:s_packages/indexscroll_listview_builder/src/indexed_scroll_controller.dart';

/// A highly customizable ListView.builder with built-in index-based scrolling capabilities.
///
/// This widget extends the functionality of Flutter's standard [ListView.builder] by adding
/// the ability to programmatically scroll to any item by its index, even before that item
/// has been built or is off-screen.
///
/// Key features:
/// * **Index-based scrolling**: Jump to any item in the list by index
/// * **Automatic scroll on initialization**: Optionally scroll to a specific item when the list is first built
/// * **Smooth animations**: Configurable animation duration and curves
/// * **Smart positioning**: Control where items appear in the viewport (alignment)
/// * **Offset support**: Scroll to an item while keeping previous items visible
/// * **Optional scrollbar**: Built-in scrollbar support with full customization
/// * **Unbounded constraint handling**: Automatically manages shrinkWrap based on layout constraints
///
/// Example - Basic usage:
/// ```dart
/// IndexScrollListViewBuilder(
///   itemCount: 100,
///   itemBuilder: (context, index) => ListTile(
///     title: Text('Item $index'),
///   ),
/// )
/// ```
///
/// Example - Scroll to specific index on initialization:
/// ```dart
/// IndexScrollListViewBuilder(
///   itemCount: 100,
///   indexToScrollTo: 50,  // Automatically scrolls to item 50
///   itemBuilder: (context, index) => ListTile(
///     title: Text('Item $index'),
///   ),
/// )
/// ```
///
/// Example - With custom controller for programmatic control:
/// ```dart
/// final controller = IndexedScrollController();
///
/// IndexScrollListViewBuilder(
///   controller: controller,
///   itemCount: 100,
///   itemBuilder: (context, index) => ListTile(
///     title: Text('Item $index'),
///   ),
/// )
///
/// // Later, scroll programmatically
/// controller.scrollToIndex(75);
/// ```
///
/// See also:
///  * [ListView.builder], the underlying widget being enhanced
///  * [IndexedScrollController], which manages the scrolling logic
///  * [IndexedScrollTag], which tags each item for scrolling
class IndexScrollListViewBuilder extends StatefulWidget {
  /// The total number of items in the list.
  final int itemCount;

  /// Builder function that creates widgets for each item in the list.
  ///
  /// Called with the build context and item index. Should return a widget
  /// representing that item.
  final Widget Function(BuildContext, int) itemBuilder;

  /// Optional index to automatically scroll to when the widget rebuilds.
  ///
  /// This parameter acts as a **declarative "home position"** for the list.
  /// When specified, the list will automatically scroll to this index on every
  /// rebuild, even if you've scrolled away using [controller.scrollToIndex()].
  ///
  /// **Behavior**:
  /// - When `null`: No automatic scrolling occurs. The list stays at its current
  ///   scroll position, and imperative scrolling via controller persists across rebuilds.
  /// - When set to an index: The list will scroll to this index on every rebuild,
  ///   overriding any imperative scrolling done via the controller.
  ///
  /// **Use cases**:
  /// - **Declarative positioning**: Keep the list at a specific position that's
  ///   tied to your app state (e.g., currently selected item).
  /// - **Mixed scrolling**: Use imperative scrolling temporarily (e.g., preview),
  ///   then let rebuilds restore the declarative position.
  /// - **Pure imperative control**: Set to `null` to let controller scrolling
  ///   persist across rebuilds.
  ///
  /// Example:
  /// ```dart
  /// // Declarative: list always shows the selected item
  /// IndexScrollListViewBuilder(
  ///   indexToScrollTo: selectedIndex, // Rebuilds restore this position
  ///   itemCount: 100,
  ///   itemBuilder: (context, index) => ListTile(title: Text('Item $index')),
  /// )
  ///
  /// // Imperative: controller scrolling persists
  /// IndexScrollListViewBuilder(
  ///   indexToScrollTo: null, // No automatic positioning
  ///   controller: myController,
  ///   itemCount: 100,
  ///   itemBuilder: (context, index) => ListTile(title: Text('Item $index')),
  /// )
  /// // myController.scrollToIndex(50) will persist across rebuilds
  /// ```
  final int? indexToScrollTo;

  /// The axis along which the list scrolls.
  ///
  /// Defaults to [Axis.vertical].
  final Axis? scrollDirection;

  /// The scroll physics for the list.
  ///
  /// Defaults to [BouncingScrollPhysics].
  final ScrollPhysics? physics;

  /// Whether the list should shrink-wrap its content.
  ///
  /// If null (default), this is automatically determined based on the layout
  /// constraints. When the list has unbounded constraints, shrinkWrap is
  /// automatically enabled to prevent errors.
  final bool? shrinkWrap;

  /// Number of items to show before the target item when scrolling.
  ///
  /// When scrolling to an item, this offset determines how many previous items
  /// should remain visible above (or to the left of) the target item.
  ///
  /// For example, with a value of 2, scrolling to index 10 will actually scroll
  /// to index 8, keeping items 8 and 9 visible above item 10.
  ///
  /// Defaults to 1. Values are automatically clamped to valid ranges.
  final int numberOfOffsetedItemsPriorToSelectedItem;

  /// The alignment of the target item in the viewport (0.0 to 1.0).
  ///
  /// * 0.0: Aligns the item at the start (top for vertical, left for horizontal)
  /// * 0.5: Centers the item in the viewport
  /// * 1.0: Aligns the item at the end (bottom for vertical, right for horizontal)
  ///
  /// Defaults to 0.2 (20% from the start). This property is passed to the
  /// [IndexedScrollController].
  final double? scrollAlignment;

  /// Starting padding for the list.
  ///
  /// Deprecated and currently unused. Use [padding] instead.
  @Deprecated('Use padding parameter instead')
  final double? startPadding;

  /// Optional [IndexedScrollController] to use for this list.
  ///
  /// If provided, this controller can be used to programmatically scroll the
  /// list from outside the widget. If null, an internal controller is created
  /// and managed automatically.
  final IndexedScrollController? controller;

  /// Unified callback invoked whenever the list scrolls to an index
  /// as a result of either declarative `indexToScrollTo` or a programmatic
  /// `controller.scrollToIndex(...)`.
  ///
  /// Use this to confirm that a requested index was reached and optionally
  /// update your declarative state (e.g., set `indexToScrollTo` to the new
  /// index or to `null` to switch to imperative persistence).
  final void Function(int index) onScrolledTo;

  /// Duration of the scroll animation.
  ///
  /// Defaults to 400 milliseconds.
  final Duration scrollAnimationDuration;

  /// Padding around the list content.
  ///
  /// Defaults to [EdgeInsets.zero].
  final EdgeInsetsGeometry? padding;

  /// Whether to show a scrollbar.
  ///
  /// Defaults to false. When true, a [Scrollbar] widget wraps the list.
  final bool showScrollbar;

  /// Whether the scrollbar thumb should always be visible.
  ///
  /// Only applies when [showScrollbar] is true.
  final bool? scrollbarThumbVisibility;

  /// Whether the scrollbar track should always be visible.
  ///
  /// Only applies when [showScrollbar] is true.
  final bool? scrollbarTrackVisibility;

  /// The thickness of the scrollbar.
  ///
  /// Only applies when [showScrollbar] is true.
  final double? scrollbarThickness;

  /// The radius of the scrollbar corners.
  ///
  /// Only applies when [showScrollbar] is true.
  final Radius? scrollbarRadius;

  /// Which side of the list to show the scrollbar.
  ///
  /// Only applies when [showScrollbar] is true.
  final ScrollbarOrientation? scrollbarOrientation;

  /// Whether the scrollbar can be dragged for seeking.
  ///
  /// Only applies when [showScrollbar] is true.
  final bool? scrollbarInteractive;

  /// Whether to suppress platform-specific scrollbars.
  ///
  /// Defaults to false. When true, platform scrollbars (like those on web)
  /// are hidden in favor of custom scrollbar configuration.
  final bool suppressPlatformScrollbars;

  /// Maximum number of frames to wait before initiating auto-scroll.
  ///
  /// Overrides the controller's default [maxFramePasses] value.
  final int? autoScrollMaxFrameDelay;

  /// Number of frames to wait at the end of auto-scroll.
  ///
  /// Overrides the controller's default [endOfFramePasses] value.
  final int? autoScrollEndOfFrameDelay;

  /// Whether to animate rows when they are inserted or removed.
  ///
  /// When `true` (default), the builder switches from [ListView.builder] to
  /// [AnimatedList] internally, so rows fade+slide in/out when [itemCount]
  /// changes. All existing features (indexed scrolling, auto-scroll, scrollbar)
  /// continue to work.
  ///
  /// Provide [itemKeyBuilder] for stable row identity — otherwise keys are
  /// derived from the row index, which works well for appends/removes at the
  /// end but won't correctly track items that shift indices.
  final bool enableRowAnimations;

  /// Optional key builder that gives each row a stable identity across rebuilds.
  ///
  /// When [enableRowAnimations] is true, providing a key that reflects the
  /// underlying data (e.g., a database ID or timestamp) lets [AnimatedList]
  /// correctly map old rows to new rows even when their indices change.
  ///
  /// If `null`, keys are derived from `ValueKey(index)` — animations work
  /// correctly only for items appended/removed at the end of the list.
  final Key Function(int index)? itemKeyBuilder;

  /// Duration of the insert/remove row animation.
  /// Defaults to 400 milliseconds to match [scrollAnimationDuration].
  final Duration rowAnimationDuration;

  /// Curve for the insert/remove row animation.
  final Curve rowAnimationCurve;

  /// Whether to stagger removal animations from bottom to top when multiple
  /// items are removed at once (e.g. filtering).
  ///
  /// When `true` (default), removed items animate out sequentially starting
  /// from the bottom of the list, creating a natural \"list shortens upward\"
  /// effect. The total stagger time is capped by [maxStaggerDuration].
  ///
  /// Set to `false` for the original simultaneous-removal behavior.
  final bool staggerRowRemovals;

  /// Maximum total duration over which removal animations are spread when
  /// [staggerRowRemovals] is enabled.
  ///
  /// Defaults to 300ms. The per-item delay is computed as
  /// `min(maxStaggerDuration / removedCount, 100ms)` so individual delays
  /// don't exceed 100ms.
  final Duration maxStaggerDuration;

  /// Creates an [IndexScrollListViewBuilder].
  ///
  /// The [itemBuilder] and [itemCount] parameters are required.
  ///
  /// All other parameters are optional and provide fine-grained control over
  /// scrolling behavior, appearance, and performance.
  const IndexScrollListViewBuilder({
    super.key,
    required this.itemBuilder,
    required this.itemCount,
    this.scrollDirection,
    this.physics,
    this.shrinkWrap,
    this.indexToScrollTo,
    this.numberOfOffsetedItemsPriorToSelectedItem = 1,
    this.startPadding,
    this.controller,
    required this.onScrolledTo,
    this.scrollAnimationDuration = const Duration(milliseconds: 400),
    this.scrollAlignment,
    this.padding,
    this.showScrollbar = false,
    this.scrollbarThumbVisibility,
    this.scrollbarTrackVisibility,
    this.scrollbarThickness,
    this.scrollbarRadius,
    this.scrollbarOrientation,
    this.scrollbarInteractive,
    this.suppressPlatformScrollbars = false,
    this.autoScrollMaxFrameDelay,
    this.autoScrollEndOfFrameDelay,
    this.enableRowAnimations = true,
    this.itemKeyBuilder,
    this.rowAnimationDuration = const Duration(milliseconds: 400),
    this.rowAnimationCurve = Curves.easeOutCubic,
    this.staggerRowRemovals = true,
    this.maxStaggerDuration = const Duration(milliseconds: 300),
  });

  @override
  State<IndexScrollListViewBuilder> createState() =>
      _IndexScrollListViewBuilderState();
}

/// State class for [IndexScrollListViewBuilder].
///
/// Manages the scroll controller lifecycle, handles widget updates, and
/// coordinates automatic scrolling operations.
class _IndexScrollListViewBuilderState
    extends State<IndexScrollListViewBuilder> {
  /// The scroll controller used for this list.
  /// Either provided externally or created internally.
  late IndexedScrollController _scrollController;

  /// Whether this state object owns and should dispose the scroll controller.
  /// True when using an internally created controller, false when using an external one.
  late bool _ownsController;

  /// Current target index for automatic scrolling.
  /// Null if no auto-scroll is requested.
  int? indexToScrollTo;

  /// Current offset value, clamped to valid range based on item count.
  late int numberOfOffsetedItemsPriorToSelectedItem;

  /// Flag to track if we're currently handling a programmatic scroll.
  /// When true, prevents declarative scroll from cancelling the imperative one.
  bool _isHandlingProgrammaticScroll = false;

  /// Tracks whether we've had at least one rebuild since the last programmatic scroll.
  /// Used to distinguish between immediate rebuilds (from onScrolledTo) and subsequent
  /// external rebuilds (from user actions like clicking a button).
  bool _hasRebuiltSinceProgrammaticScroll = false;

  // ── AnimatedList support ──────────────────────────────────────────

  /// GlobalKey for the [AnimatedList] when row animations are enabled.
  /// We use a [GlobalObjectKey] that changes identity when the underlying
  /// data set changes drastically (e.g., filtering). This forces Flutter to
  /// dispose the old AnimatedList state and create a fresh one with the
  /// correct initialItemCount, ensuring all visible rows are built against
  /// the current data rather than stale cached widgets.
  GlobalKey<AnimatedListState> _animatedListKey =
      GlobalKey<AnimatedListState>();

  /// The [AnimatedList] replaced by the last structural reset, kept mounted
  /// (offstage, tickers muted) until the frame after the reset.
  ///
  /// Disposing it in the reset frame itself can dispose a row's
  /// AnimationController twice on Flutter web: web does not flush microtasks
  /// between `onBeginFrame` and `onDrawFrame`, so a row animation that
  /// completed on that frame's tick still has its completion callback (which
  /// disposes the controller) queued when the build disposes the list — whose
  /// own `dispose()` has already disposed it. Kept alive for that frame, the
  /// queued callbacks run against a live list; muted from then on, nothing can
  /// complete in the frame that finally disposes it.
  GlobalKey<AnimatedListState>? _retiringAnimatedListKey;

  /// Whether we've already built with [AnimatedList] (controls initialItemCount).
  bool _animatedListInitialised = false;

  /// Cache of the most recently built row widget for each index.
  /// Used as the old widget during removal animations in [AnimatedList].
  final Map<int, Widget> _builtWidgets = <int, Widget>{};

  /// Tracks the stable keys for items currently managed by the [AnimatedList].
  /// When [itemCount] changes we compute a diff against these keys to
  /// determine which indices must be inserted or removed.
  final List<Key> _currentKeys = <Key>[];

  /// Timer for pending insertions scheduled after removals complete.
  Timer? _pendingInsertionTimer;

  /// The set of keys that were being inserted when [_pendingInsertionTimer]
  /// was scheduled. Used for a consistency check before actually inserting.
  List<Key>? _pendingInsertionNewKeys;

  /// Whether a staggered diff operation is currently in progress (staggered
  /// removals or delayed insertions pending). When true, [_applyKeyBasedAnimatedListDiff]
  /// is a no-op to prevent desynchronising [_currentKeys] from the AnimatedList.
  bool _isDiffInProgress = false;

  /// Whether an update arrived while [_isDiffInProgress] was true; it is
  /// replayed as soon as the in-flight diff finishes instead of being dropped.
  bool _diffQueued = false;

  /// Generation counter incremented on each diff, reset, or disposal so
  /// in-flight staggered removal delays and timers are invalidated.
  int _diffGeneration = 0;

  @override
  void initState() {
    super.initState();

    // Initialize with the provided controller or create a new one
    if (widget.controller != null) {
      // Use the externally provided controller
      _scrollController = widget.controller!;
      _ownsController = false;
      // Subscribe to programmatic scroll events and forward to callback
      _attachProgrammaticListener();
    } else {
      // Create and manage our own controller
      _scrollController = _createInternalController();
      _ownsController = true;
    }

    // Initialize state variables and trigger initial auto-scroll if needed
    initializeAll();

    // Seed the key list for AnimatedList bookkeeping (if animations enabled)
    if (widget.enableRowAnimations) {
      _animatedListInitialised = true;
      _seedCurrentKeys();
    }
  }

  /// Creates the controller used when the caller does not provide one.
  IndexedScrollController _createInternalController() =>
      IndexedScrollController(
        alignment: widget.scrollAlignment ?? 0.2,
        duration: widget.scrollAnimationDuration,
        curve: Curves.easeOut,
      );

  void _attachProgrammaticListener() => _scrollController
      .programmaticScrollIndex
      .addListener(_handleProgrammaticScroll);

  void _detachProgrammaticListener() => _scrollController
      .programmaticScrollIndex
      .removeListener(_handleProgrammaticScroll);

  /// Rebuilds [_currentKeys] from the current [IndexScrollListViewBuilder.itemCount].
  void _seedCurrentKeys() {
    _currentKeys
      ..clear()
      ..addAll(List.generate(widget.itemCount, _rowKey));
  }

  void _handleProgrammaticScroll() {
    final idx = _scrollController.programmaticScrollIndex.value;
    if (idx != null) {
      // Mark that we're handling a programmatic scroll
      _isHandlingProgrammaticScroll = true;
      // Reset the rebuild tracker - we haven't rebuilt since this new scroll
      _hasRebuiltSinceProgrammaticScroll = false;
      // Defer callback to post-frame to avoid setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onScrolledTo(idx);
          // Reset flag after a short delay to allow user's setState to complete
          Future.delayed(const Duration(milliseconds: 50), () {
            if (mounted) {
              _isHandlingProgrammaticScroll = false;
              // Mark that the programmatic scroll sequence is complete and ready
              // for auto-restore detection on the next rebuild
              _hasRebuiltSinceProgrammaticScroll = true;
            }
          });
        }
      });
    }
  }

  /// Initializes or re-initializes state variables and triggers auto-scroll if needed.
  ///
  /// This method:
  /// 1. Clamps the offset value to a valid range
  /// 2. Updates the target scroll index
  /// 3. Triggers auto-scroll if an index is specified
  void initializeAll() {
    // Ensure offset doesn't exceed item count to prevent out-of-bounds errors
    final maxOffset = widget.itemCount > 0 ? widget.itemCount - 1 : 0;
    numberOfOffsetedItemsPriorToSelectedItem = widget
        .numberOfOffsetedItemsPriorToSelectedItem
        .clamp(0, maxOffset);

    // Set the target index from widget property
    indexToScrollTo = widget.indexToScrollTo;

    // Only auto-scroll if we need to (if index is specified)
    if (indexToScrollTo != null) {
      _autoScroll();
    }
  }

  /// Performs automatic scrolling to the target index with offset applied.
  ///
  /// This method calculates the effective scroll target by:
  /// 1. Subtracting the offset from the target index
  /// 2. Clamping the result to valid list bounds [0, itemCount-1]
  /// 3. Initiating the scroll animation
  ///
  /// The offset allows showing items before the target, providing better context.
  void _autoScroll() {
    final target = indexToScrollTo;
    if (target == null || widget.itemCount <= 0) {
      return;
    }

    // Show the configured number of rows before the target, clamped to bounds.
    final ind = (target - numberOfOffsetedItemsPriorToSelectedItem).clamp(
      0,
      widget.itemCount - 1,
    );

    // Initiate the scroll operation with configured parameters
    _scrollController.scrollToIndex(
      ind,
      duration: widget.scrollAnimationDuration,
      alignmentOverride: widget.scrollAlignment,
      maxFrameDelay: widget.autoScrollMaxFrameDelay,
      endOfFrameDelay: widget.autoScrollEndOfFrameDelay,
      itemCount: widget.itemCount,
    );
    // Inform parent that a declarative scroll was initiated to the target index
    // Note: we report the requested indexToScrollTo, not the offset-adjusted `ind`.
    // Defer to post-frame to avoid setState during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onScrolledTo(target);
      }
    });
  }

  @override
  void didUpdateWidget(IndexScrollListViewBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ── AnimatedList key-based diffing ─────────────────────────
    if (oldWidget.enableRowAnimations != widget.enableRowAnimations) {
      _diffGeneration++;
      _pendingInsertionTimer?.cancel();
      _pendingInsertionTimer = null;
      _pendingInsertionNewKeys = null;
      _isDiffInProgress = false;
      _diffQueued = false;
      _builtWidgets.clear();
      _currentKeys.clear();
      if (widget.enableRowAnimations) {
        _animatedListInitialised = true;
        _seedCurrentKeys();
      } else {
        _animatedListInitialised = false;
      }
    } else if (widget.enableRowAnimations && _animatedListInitialised) {
      if (oldWidget.itemCount != widget.itemCount ||
          !identical(oldWidget.itemKeyBuilder, widget.itemKeyBuilder)) {
        // Check if this is a "structural reset" (e.g., filtering) rather than
        // a simple append/remove. If the key sets are completely different,
        // we force a new AnimatedList to ensure fresh data bindings.
        final bool needsStructuralReset = _shouldForceAnimatedListReset(
          oldWidget.itemCount,
          widget.itemCount,
        );
        if (needsStructuralReset) {
          _resetAnimatedList();
        } else {
          _applyKeyBasedAnimatedListDiff();
        }
      }
    }
    // Handle controller updates if provided externally
    // Case 1: New external controller provided
    if (widget.controller != null &&
        !identical(widget.controller, _scrollController)) {
      // Dispose old controller if we owned it, or detach from the old one
      if (_ownsController) {
        _scrollController.dispose();
      } else {
        _detachProgrammaticListener();
      }
      // Switch to the new external controller
      _scrollController = widget.controller!;
      _ownsController = false;
      _attachProgrammaticListener();
      initializeAll();
    }
    // Case 2: External controller removed, need to create our own
    else if (widget.controller == null && !_ownsController) {
      // Detach listener from the old external controller
      _detachProgrammaticListener();
      // Create a new internal controller
      _scrollController = _createInternalController();
      _ownsController = true;
      // No external controller, ensure listener is not attached
      initializeAll();
    }

    // Handle declarative scroll target:
    // If indexToScrollTo is non-null, always honor it (acts as "home position")
    // This means rebuilds will restore the declarative position, even if
    // the user scrolled away imperatively via controller.scrollToIndex()
    // UNLESS we're currently handling a programmatic scroll - in that case,
    // the user is updating indexToScrollTo in response to the imperative scroll,
    // so we should NOT trigger another scroll (which would cancel the current one).
    if (widget.indexToScrollTo != null &&
        widget.indexToScrollTo != indexToScrollTo) {
      // Skip if we're handling a programmatic scroll and the new value matches
      // what we're scrolling to (user is following the imperative scroll)
      final skipBecauseProgrammatic = _isHandlingProgrammaticScroll;

      indexToScrollTo = widget.indexToScrollTo!;
      if (!skipBecauseProgrammatic) {
        _autoScroll();
      }
    }
    // NEW: Auto-restore logic - only triggers when ALL these conditions are met:
    // 1. indexToScrollTo is non-null (declarative mode active)
    // 2. We have an external controller (user provided one)
    // 3. Controller's last scroll differs from declarative target (mismatch exists)
    // 4. We're NOT currently handling a programmatic scroll (not in the middle of one)
    // 5. We've had at least one rebuild since the programmatic scroll
    //    (ensures the immediate rebuild from onScrolledTo doesn't trigger auto-restore)
    //
    // This ensures we only auto-restore on truly "external" rebuilds (like user
    // clicking a button that calls setState), not on the immediate rebuild that
    // happens as part of the programmatic scroll's onScrolledTo callback.
    else if (widget.indexToScrollTo != null &&
        !_ownsController &&
        _scrollController.programmaticScrollIndex.value != null &&
        _scrollController.programmaticScrollIndex.value !=
            widget.indexToScrollTo &&
        !_isHandlingProgrammaticScroll &&
        _hasRebuiltSinceProgrammaticScroll) {
      // Mismatch detected: controller scrolled to one index, declarative target
      // is different, and we've already had the first rebuild after that scroll.
      // This is a subsequent "external" rebuild.
      // User didn't update indexToScrollTo in callback → auto-restore to home position.
      indexToScrollTo = widget.indexToScrollTo!;
      _autoScroll();
    }

    // Handle offset changes - re-initialize to recalculate with new offset
    if (oldWidget.numberOfOffsetedItemsPriorToSelectedItem !=
        widget.numberOfOffsetedItemsPriorToSelectedItem) {
      initializeAll();
    }
  }

  @override
  void dispose() {
    _diffGeneration++;
    _pendingInsertionTimer?.cancel();
    _pendingInsertionTimer = null;
    _pendingInsertionNewKeys = null;
    _isDiffInProgress = false;
    _diffQueued = false;
    // Only dispose the controller if we created it internally
    // External controllers are managed by their owner, not by us
    if (_ownsController) {
      _scrollController.dispose();
    } else {
      // Detach listener from external controller if present
      _detachProgrammaticListener();
    }

    super.dispose();
  }

  /// Returns the key for a given row index, either from [itemKeyBuilder]
  /// or a plain index-based [ValueKey].
  Key _rowKey(int index) =>
      widget.itemKeyBuilder?.call(index) ?? ValueKey(index);

  /// Builds a single tagged row, wrapping the user's [itemBuilder] in
  /// [IndexedScrollTag] for indexed-scroll support.
  /// Caches the result in [_builtWidgets] for potential removal animations.
  Widget _buildTaggedRow(BuildContext context, int index) {
    // Rows animating out keep their slot in the [AnimatedList] until their
    // removal completes, but the data behind that slot is already gone: the
    // caller's [itemCount] has shrunk. Replay the row last built there instead
    // of handing the caller's builders an index that no longer exists.
    if (index < 0 || index >= widget.itemCount) {
      final cached = _builtWidgets[index];
      if (cached == null) return const SizedBox.shrink();
      // Its own key may now also belong to a live row (e.g. after a removal
      // shifted rows down), so keep it clear of sibling-key conflicts.
      return KeyedSubtree(key: ValueKey('exiting_row_$index'), child: cached);
    }

    late final Widget built;
    built = IndexedScrollTag(
      key: _rowKey(index),
      controller: _scrollController,
      index: index,
      onDisposed: () {
        // Drop the cached widget once its row leaves the tree, so the cache
        // follows the viewport instead of every index ever visited.
        if (identical(_builtWidgets[index], built)) {
          _builtWidgets.remove(index);
        }
      },
      child: widget.itemBuilder(context, index),
    );
    _builtWidgets[index] = built;
    return built;
  }

  /// Builds the wrapper for an item being removed from [AnimatedList].
  /// Uses the cached widget from [_builtWidgets] (the one that *was* on screen).
  Widget _buildRemovedItem(
    BuildContext context,
    int index,
    Animation<double> animation,
  ) {
    final axis = widget.scrollDirection ?? Axis.vertical;
    return SizeTransition(
      sizeFactor: Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(parent: animation, curve: widget.rowAnimationCurve),
      ),
      axis: axis,
      alignment: axis == Axis.vertical ? Alignment.topCenter : Alignment.center,
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(animation),
        child: _builtWidgets.remove(index) ?? const SizedBox.shrink(),
      ),
    );
  }

  /// AnimatedList item builder: wraps [_buildTaggedRow] with the animation
  /// so insertions slide+fade in.
  Widget _buildAnimatedRow(
    BuildContext context,
    int index,
    Animation<double> animation,
  ) {
    final axis = widget.scrollDirection ?? Axis.vertical;
    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: animation,
        curve: widget.rowAnimationCurve,
      ),
      axis: axis,
      alignment: axis == Axis.vertical ? Alignment.topCenter : Alignment.center,
      child: FadeTransition(
        opacity: animation,
        child: _buildTaggedRow(context, index),
      ),
    );
  }

  /// Performs a key-based diff between the previous and current item sets
  /// and drives [AnimatedList] insert/remove operations so that rows animate
  /// in/out even when items are removed from arbitrary positions (e.g. filtering).
  ///
  /// Fixes two common animation issues when many rows change at once:
  /// 1. Removals are staggered from bottom to top (list "shortens upward").
  /// 2. Insertions are delayed until after all removals finish animating
  ///    (clean "old leave → new arrive" sequence).
  void _applyKeyBasedAnimatedListDiff() {
    // A diff cannot be interleaved with one already in flight without
    // desynchronising _currentKeys from the AnimatedList's internal state, so
    // remember the update and replay it once the in-flight diff settles.
    if (_isDiffInProgress) {
      _diffQueued = true;
      return;
    }

    // Cancel any pending insertion from a previous diff call.
    _pendingInsertionTimer?.cancel();
    _pendingInsertionTimer = null;
    _pendingInsertionNewKeys = null;

    final state = _animatedListKey.currentState;
    if (state == null) return;

    final int generation = ++_diffGeneration;

    // Compute the list of keys that should exist after this update.
    final List<Key> newKeys = <Key>[];
    for (int i = 0; i < widget.itemCount; i++) {
      newKeys.add(_rowKey(i));
    }

    // Build a quick lookup for new keys.
    final Set<Key> newKeySet = newKeys.toSet();

    // 1) Identify removals: keys present in _currentKeys but not in newKeys.
    //    We process removals from highest to lowest index so earlier removals
    //    don't shift later indices.
    final List<int> removalOldIndices = <int>[];
    for (int oldIndex = _currentKeys.length - 1; oldIndex >= 0; oldIndex--) {
      final Key k = _currentKeys[oldIndex];
      if (!newKeySet.contains(k)) {
        removalOldIndices.add(oldIndex);
      }
    }

    // Update _currentKeys for removals synchronously so our bookkeeping
    // stays correct for computing insertions below.
    for (final int oldIndex in removalOldIndices) {
      _currentKeys.removeAt(oldIndex);
    }

    // Execute removals.
    // When staggerRowRemovals is enabled and multiple items are removed,
    // stagger them from bottom to top so the list appears to "shorten
    // upward" when filtering produces fewer rows. Each removal still
    // plays for the full rowAnimationDuration.
    if (removalOldIndices.isNotEmpty) {
      if (widget.staggerRowRemovals && removalOldIndices.length > 1) {
        _isDiffInProgress = true;
        // removalOldIndices are in reverse order (bottom to top).
        // Stagger: bottom items (first in list) start first.
        final int maxStaggerMs = widget.maxStaggerDuration.inMilliseconds;
        final int perItemMs = (maxStaggerMs ~/ removalOldIndices.length).clamp(
          10,
          100,
        );
        for (int i = 0; i < removalOldIndices.length; i++) {
          final int oldIndex = removalOldIndices[i];
          final int delayMs = (i * perItemMs).clamp(0, maxStaggerMs);
          final bool isLast = i == removalOldIndices.length - 1;
          Future.delayed(Duration(milliseconds: delayMs), () {
            if (!mounted || generation != _diffGeneration) return;
            final s = _animatedListKey.currentState;
            if (s != null) {
              s.removeItem(
                oldIndex,
                (context, animation) =>
                    _buildRemovedItem(context, oldIndex, animation),
                duration: widget.rowAnimationDuration,
              );
            }
            // Clear the diff-in-progress flag after the last staggered
            // removal fires (even if AnimatedListState was null), unless
            // there are pending insertions (insertions manage the flag
            // themselves).
            if (isLast && _pendingInsertionTimer == null) {
              _isDiffInProgress = false;
              _flushQueuedDiff();
            }
          });
        }
      } else {
        // No staggering — execute all immediately (original behavior).
        for (final int oldIndex in removalOldIndices) {
          state.removeItem(
            oldIndex,
            (context, animation) =>
                _buildRemovedItem(context, oldIndex, animation),
            duration: widget.rowAnimationDuration,
          );
        }
      }
    }

    // 2) Identify insertions: keys present in newKeys but not in _currentKeys.
    final Set<Key> oldKeySet = _currentKeys.toSet();
    final List<({int index, Key key})> insertions = <({int index, Key key})>[];
    for (int newIndex = 0; newIndex < newKeys.length; newIndex++) {
      final Key k = newKeys[newIndex];
      if (!oldKeySet.contains(k)) {
        insertions.add((index: newIndex, key: k));
      }
    }

    if (insertions.isEmpty) {
      // Final safety: ensure bookkeeping length matches reality.
      if (_currentKeys.length != widget.itemCount) {
        _currentKeys
          ..clear()
          ..addAll(newKeys);
      }
      return;
    }

    // 3) Schedule insertions. If there were removals, wait for them to
    //    finish animating so we get a clean "old leave → new arrive"
    //    sequence. If no removals, insert immediately.
    if (removalOldIndices.isEmpty) {
      _performInsertions(state, insertions, newKeys);
    } else {
      // Calculate how long we need to wait: stagger tail + full removal
      // animation duration.
      int totalStaggerMs = 0;
      if (widget.staggerRowRemovals && removalOldIndices.length > 1) {
        final int maxStaggerMs = widget.maxStaggerDuration.inMilliseconds;
        final int perItemMs = (maxStaggerMs ~/ removalOldIndices.length).clamp(
          10,
          100,
        );
        totalStaggerMs = ((removalOldIndices.length - 1) * perItemMs).clamp(
          0,
          maxStaggerMs,
        );
      }
      final int totalDelayMs =
          totalStaggerMs + widget.rowAnimationDuration.inMilliseconds;

      _pendingInsertionNewKeys = newKeys;
      _pendingInsertionTimer = Timer(Duration(milliseconds: totalDelayMs), () {
        _pendingInsertionTimer = null;
        if (!mounted || generation != _diffGeneration) {
          _pendingInsertionNewKeys = null;
          _isDiffInProgress = false;
          _flushQueuedDiff();
          return;
        }
        final s = _animatedListKey.currentState;
        if (s == null) {
          _pendingInsertionNewKeys = null;
          _isDiffInProgress = false;
          _flushQueuedDiff();
          return;
        }
        _performInsertions(s, insertions, _pendingInsertionNewKeys ?? newKeys);
        _pendingInsertionNewKeys = null;
        _isDiffInProgress = false;
        _flushQueuedDiff();
      });
    }
  }

  /// Replays an update that arrived while a diff was in flight.
  void _flushQueuedDiff() {
    if (!_diffQueued || !mounted) return;
    _diffQueued = false;
    _applyKeyBasedAnimatedListDiff();
  }

  /// Inserts items into the [AnimatedList] and updates [_currentKeys].
  void _performInsertions(
    AnimatedListState state,
    List<({int index, Key key})> insertions,
    List<Key> newKeys,
  ) {
    for (final insertion in insertions) {
      state.insertItem(insertion.index, duration: widget.rowAnimationDuration);
      _currentKeys.insert(insertion.index, insertion.key);
    }

    // Final safety: ensure bookkeeping length matches reality.
    if (_currentKeys.length != newKeys.length) {
      _currentKeys
        ..clear()
        ..addAll(newKeys);
    }
  }

  /// Determines if the change from [oldCount] to [newCount] represents a
  /// "structural reset" (e.g., filtering producing a completely different set
  /// of rows) rather than a simple append/remove at the ends.
  ///
  /// We force a new AnimatedList when the overlap between old and new key sets
  /// is small relative to the change size — indicating a filter operation.
  bool _shouldForceAnimatedListReset(int oldCount, int newCount) {
    if (!_animatedListInitialised) return false;
    if (oldCount == 0 || newCount == 0) return false;

    // Compute how many keys from the old list still exist in the new list.
    final Set<Key> currentKeySet = _currentKeys.toSet();
    int overlap = 0;
    for (int i = 0; i < widget.itemCount; i++) {
      if (currentKeySet.contains(_rowKey(i))) overlap++;
    }

    final int removed = oldCount - overlap;
    final int added = newCount - overlap;

    // Heuristic: if we're removing or adding a substantial portion (> 30%)
    // of the previous list, treat it as a structural reset.
    final double removalRatio = oldCount > 0 ? removed / oldCount : 0;
    final double additionRatio = newCount > 0 ? added / newCount : 0;

    return removalRatio > 0.3 || additionRatio > 0.3;
  }

  /// Forces recreation of the AnimatedList by assigning a new GlobalKey.
  /// This causes Flutter to dispose the old AnimatedList state and build
  /// a fresh one with the correct initialItemCount, ensuring all rows
  /// are constructed against the current data source.
  void _resetAnimatedList() {
    _diffGeneration++;
    _pendingInsertionTimer?.cancel();
    _pendingInsertionTimer = null;
    _pendingInsertionNewKeys = null;
    _isDiffInProgress = false;
    _diffQueued = false;
    _seedCurrentKeys();
    _builtWidgets.clear();

    final retiring = _animatedListKey;
    _retiringAnimatedListKey = retiring;
    _animatedListKey = GlobalKey<AnimatedListState>();
    _animatedListInitialised = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_retiringAnimatedListKey, retiring)) {
        setState(() => _retiringAnimatedListKey = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final useAnimated = widget.enableRowAnimations;
    final axis = widget.scrollDirection ?? Axis.vertical;

    // Wrap in LayoutBuilder to detect unbounded constraints
    // This is necessary to automatically handle shrinkWrap when needed
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine if we need shrinkWrap based on constraints
        // shrinkWrap is required when:
        // - The user explicitly requests it, OR
        // - We have unbounded constraints in the scroll direction
        //   (vertical scroll with infinite height, or horizontal scroll with infinite width)
        final bool needsShrinkWrap =
            widget.shrinkWrap ??
            (axis == Axis.vertical
                ? constraints.maxHeight == double.infinity
                : constraints.maxWidth == double.infinity);

        // Build the core list — either AnimatedList or ListView.builder
        Widget listWidget;
        if (useAnimated) {
          listWidget = AnimatedList(
            key: _animatedListKey,
            initialItemCount: widget.itemCount,
            controller: _scrollController.controller,
            scrollDirection: axis,
            physics: widget.physics ?? const BouncingScrollPhysics(),
            shrinkWrap: needsShrinkWrap,
            padding: widget.padding ?? EdgeInsets.zero,
            scrollCacheExtent: const ScrollCacheExtent.pixels(500),
            itemBuilder: _buildAnimatedRow,
          );
        } else {
          listWidget = ListView.builder(
            padding: widget.padding ?? EdgeInsets.zero,
            controller: _scrollController.controller,
            itemCount: widget.itemCount,
            scrollDirection: axis,
            physics: widget.physics ?? const BouncingScrollPhysics(),
            shrinkWrap: needsShrinkWrap,
            scrollCacheExtent: const ScrollCacheExtent.pixels(500),
            itemBuilder: (context, index) => _buildTaggedRow(context, index),
          );
        }

        // Start with the base list
        Widget content = listWidget;

        // Optionally wrap in a Scrollbar widget
        if (widget.showScrollbar) {
          content = Scrollbar(
            controller: _scrollController.controller,
            thumbVisibility: widget.scrollbarThumbVisibility,
            trackVisibility: widget.scrollbarTrackVisibility,
            thickness: widget.scrollbarThickness,
            radius: widget.scrollbarRadius,
            scrollbarOrientation: widget.scrollbarOrientation,
            interactive: widget.scrollbarInteractive,
            child: content,
          );
        }

        // Optionally suppress platform-specific scrollbars
        // This is useful when you want complete control over scrollbar appearance
        if (widget.suppressPlatformScrollbars) {
          final ScrollBehavior behavior = ScrollConfiguration.of(context);
          content = ScrollConfiguration(
            behavior: behavior.copyWith(scrollbars: false),
            child: content,
          );
        }

        // Always a Stack when animated, so mounting/dropping the retiring list
        // never reparents [content]. `passthrough` keeps its constraints as is.
        if (useAnimated) {
          final retiringKey = _retiringAnimatedListKey;
          content = Stack(
            fit: StackFit.passthrough,
            children: [
              content,
              if (retiringKey != null)
                Offstage(
                  child: TickerMode(
                    enabled: false,
                    child: AnimatedList(
                      key: retiringKey,
                      primary: false,
                      itemBuilder: (context, index, animation) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
            ],
          );
        }

        return content;
      },
    );
  }
}
