import 'package:material_ui/material_ui.dart';

import '../../src/web_renderer_advisor.dart';

typedef InterleavedLayerBuilder = Widget Function();

/// Immutable description of a single interleaved overlay layer.
class InterleavedOverlayLayer {
  const InterleavedOverlayLayer({
    required this.id,
    required this.activationOrder,
    required this.stackLevel,
    required this.builder,
    this.hasBarrier = false,
    this.isVisible = true,
    this.isExiting = false,
  });

  final String id;
  final int activationOrder;
  final int stackLevel;
  final InterleavedLayerBuilder builder;

  /// Whether this layer owns an interactive or visual dismiss barrier.
  ///
  /// Non-barrier overlays (snackbars, context menus, dropdowns, tooltips)
  /// default to `false` so they never steal barrier ownership from underlying
  /// modals or pop overlays.
  final bool hasBarrier;

  /// Whether this layer is currently visible.
  ///
  /// Hidden layers (e.g. `shouldMakeInvisibleOnDismiss` pops) do not claim
  /// barrier ownership or Escape-key focus.
  final bool isVisible;

  /// Whether this layer is currently playing its exit/dismiss animation.
  ///
  /// When `true`, visual barrier ownership is handed off immediately to the
  /// next eligible layer below so the lower barrier can smoothly fade in
  /// while the exiting barrier fades out.
  final bool isExiting;

  /// Creates a new instance with selective overrides (keeps immutability).
  InterleavedOverlayLayer copyWith({
    int? activationOrder,
    int? stackLevel,
    InterleavedLayerBuilder? builder,
    bool? hasBarrier,
    bool? isVisible,
    bool? isExiting,
  }) {
    return InterleavedOverlayLayer(
      id: id,
      activationOrder: activationOrder ?? this.activationOrder,
      stackLevel: stackLevel ?? this.stackLevel,
      builder: builder ?? this.builder,
      hasBarrier: hasBarrier ?? this.hasBarrier,
      isVisible: isVisible ?? this.isVisible,
      isExiting: isExiting ?? this.isExiting,
    );
  }
}

class OverlayInterleaveManager {
  /// When enabled, PopOverlay and s_modal register lightweight layer entries
  /// into a single root overlay host. This avoids z-order surprises when both
  /// systems are active by letting a shared sorter decide the final stack.
  static bool enabled = true;

  static OverlayState? _overlayState;
  static final Map<String, OverlayEntry> _entries = <String, OverlayEntry>{};
  static List<String> _mountedOrder = <String>[];

  /// Ids whose entry this manager has inserted into the target overlay and not
  /// yet detached.
  ///
  /// [OverlayEntry.mounted] cannot answer "is this entry in the overlay's list
  /// already?": it only turns true when the Overlay rebuilds and mounts the
  /// entry widget, so an entry inserted earlier in the *same* frame reports
  /// `false` while it is in fact already listed. Detachment and minimal
  /// positional insertion are therefore driven by this record, with
  /// `entry.mounted` kept as a fallback so an entry left attached to a stale
  /// overlay is still released.
  static final Set<String> _insertedIds = <String>{};
  static bool _installScheduled = false;
  static bool _bringToFrontScheduled = false;
  static BuildContext? _pendingBringContext;

  static String? _lastVisualBarrierOwnerId;
  static String? _lastTapBarrierOwnerId;

  static List<InterleavedOverlayLayer> _layers = <InterleavedOverlayLayer>[];

  static const bool _showInterleaveDebugLogs = false;

  static void _debugInterleaveLog(String message) {
    if (!_showInterleaveDebugLogs) return;
    debugPrint('[OverlayInterleave] $message');
  }

  /// Formats a human-readable layer order for debug output.
  static String _formatLayerOrder(List<InterleavedOverlayLayer> layers) {
    if (layers.isEmpty) return '[]';
    return '[${layers.map((layer) => '${layer.id}(a:${layer.activationOrder},l:${layer.stackLevel},b:${layer.hasBarrier ? 1 : 0},v:${layer.isVisible ? 1 : 0},x:${layer.isExiting ? 1 : 0})').join(' -> ')}]';
  }

  /// Current list of registered layers (sorted bottom-to-top by activation/stack).
  static List<InterleavedOverlayLayer> get layers => _layers;

  /// Returns the layer id that currently owns the visual dismiss barrier.
  ///
  /// Single-active-dimming policy with smooth exit handoff:
  /// 1. Selects the topmost layer with `hasBarrier && isVisible && !isExiting`.
  ///    When the topmost layer starts exiting (`isExiting = true`), ownership
  ///    immediately hands off to the next eligible layer below so that lower
  ///    barrier can smoothly fade in while the exiting barrier fades out.
  /// 2. If all visible barrier layers are currently exiting (e.g. the last
  ///    modal/pop is dismissing), falls back to the topmost `hasBarrier &&
  ///    isVisible` layer so its barrier can finish fading out gracefully.
  static String? get visualBarrierOwnerLayerId {
    if (_layers.isEmpty) return null;

    for (var i = _layers.length - 1; i >= 0; i--) {
      final layer = _layers[i];
      if (layer.hasBarrier && layer.isVisible && !layer.isExiting) {
        return layer.id;
      }
    }

    for (var i = _layers.length - 1; i >= 0; i--) {
      final layer = _layers[i];
      if (layer.hasBarrier && layer.isVisible) {
        return layer.id;
      }
    }

    return null;
  }

  /// Returns the layer id that currently owns barrier tap-to-dismiss handling.
  ///
  /// Only the topmost visible, non-exiting barrier layer captures barrier taps.
  static String? get tapBarrierOwnerLayerId {
    if (_layers.isEmpty) return null;

    for (var i = _layers.length - 1; i >= 0; i--) {
      final layer = _layers[i];
      if (layer.hasBarrier && layer.isVisible && !layer.isExiting) {
        return layer.id;
      }
    }

    return null;
  }

  /// Returns the top-most layer id that should own the dismiss barrier.
  ///
  /// Prefer [visualBarrierOwnerLayerId] and [tapBarrierOwnerLayerId] for
  /// internal barrier ownership checks. This method is retained for backwards
  /// compatibility and respects [InterleavedOverlayLayer.hasBarrier],
  /// [InterleavedOverlayLayer.isVisible], and [InterleavedOverlayLayer.isExiting].
  static String? topBarrierOwnerLayerId({
    List<String> excludedPrefixes = const ['snackbar:'],
    List<String> preferredPrefixes = const [],
    bool preferOldest = true,
  }) {
    if (_layers.isEmpty) return null;

    bool isEligible(
      InterleavedOverlayLayer layer, {
      required bool allowExiting,
    }) {
      if (!layer.hasBarrier || !layer.isVisible) return false;
      if (!allowExiting && layer.isExiting) return false;
      return !excludedPrefixes.any((prefix) => layer.id.startsWith(prefix));
    }

    String? findMatch({required bool allowExiting}) {
      final iterable = preferOldest ? _layers : _layers.reversed;
      if (preferredPrefixes.isNotEmpty) {
        for (final layer in iterable) {
          if (!isEligible(layer, allowExiting: allowExiting)) continue;
          if (preferredPrefixes.any((prefix) => layer.id.startsWith(prefix))) {
            return layer.id;
          }
        }
      }
      for (final layer in iterable) {
        if (isEligible(layer, allowExiting: allowExiting)) {
          return layer.id;
        }
      }
      return null;
    }

    return findMatch(allowExiting: false) ?? findMatch(allowExiting: true);
  }

  /// Register or update a layer in the global interleaved host.
  static void registerLayer({
    required String id,
    required int activationOrder,
    required int stackLevel,
    required InterleavedLayerBuilder builder,
    bool hasBarrier = false,
    bool isVisible = true,
    bool isExiting = false,
    BuildContext? context,
  }) {
    if (!enabled) return;

    final existingIndex = _layers.indexWhere((layer) => layer.id == id);
    final next = List<InterleavedOverlayLayer>.from(_layers);
    final previous = existingIndex == -1 ? null : _layers[existingIndex];

    final candidate = InterleavedOverlayLayer(
      id: id,
      activationOrder: activationOrder,
      stackLevel: stackLevel,
      builder: builder,
      hasBarrier: hasBarrier,
      isVisible: isVisible,
      isExiting: isExiting,
    );

    if (existingIndex == -1) {
      next.add(candidate);
    } else {
      next[existingIndex] = candidate;
    }

    final orderChanged =
        previous != null &&
        (previous.activationOrder != activationOrder ||
            previous.stackLevel != stackLevel);

    _sortLayers(next);
    _layers = next;
    ensureInstalled(context: context);
    _syncEntries(
      forceToFront: false,
      context: context,
      changedIds: <String>{id},
      reorderedIds: orderChanged ? <String>{id} : const <String>{},
    );
    _debugInterleaveLog(
      'registerLayer id=$id order=${_formatLayerOrder(_layers)}',
    );
  }

  /// Lightweight metadata update for an already-registered layer (e.g. toggling
  /// `isExiting`, `isVisible`, `hasBarrier`, or `activationOrder`).
  static void updateLayerState(
    String id, {
    int? activationOrder,
    int? stackLevel,
    bool? hasBarrier,
    bool? isVisible,
    bool? isExiting,
    BuildContext? context,
  }) {
    if (!enabled) return;

    final existingIndex = _layers.indexWhere((layer) => layer.id == id);
    if (existingIndex == -1) return;

    final previous = _layers[existingIndex];
    final updated = previous.copyWith(
      activationOrder: activationOrder,
      stackLevel: stackLevel,
      hasBarrier: hasBarrier,
      isVisible: isVisible,
      isExiting: isExiting,
    );

    final orderChanged =
        previous.activationOrder != updated.activationOrder ||
        previous.stackLevel != updated.stackLevel;
    final barrierChanged =
        previous.hasBarrier != updated.hasBarrier ||
        previous.isVisible != updated.isVisible ||
        previous.isExiting != updated.isExiting;

    if (!orderChanged && !barrierChanged) return;

    final next = List<InterleavedOverlayLayer>.from(_layers);
    next[existingIndex] = updated;
    if (orderChanged) {
      _sortLayers(next);
    }
    _layers = next;

    _syncEntries(
      forceToFront: false,
      context: context,
      changedIds: <String>{id},
      reorderedIds: orderChanged ? <String>{id} : const <String>{},
    );
    _debugInterleaveLog(
      'updateLayerState id=$id order=${_formatLayerOrder(_layers)}',
    );
  }

  /// Schedule a bring-to-front request on the next frame.
  static void requestBringToFront({BuildContext? context}) {
    if (context != null && context.mounted) {
      _pendingBringContext = context;
    }

    if (_bringToFrontScheduled) return;
    _bringToFrontScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bringToFrontScheduled = false;
      final pendingContext = _pendingBringContext;
      _pendingBringContext = null;
      bringToFront(
        context: (pendingContext != null && pendingContext.mounted)
            ? pendingContext
            : null,
      );
    });
  }

  /// Remove a single layer by id.
  static void unregisterLayer(String id) {
    if (_layers.isEmpty) return;

    final next = List<InterleavedOverlayLayer>.from(_layers)
      ..removeWhere((layer) => layer.id == id);
    if (next.length == _layers.length) return;

    _layers = next;
    _syncEntries(forceToFront: false);
    _debugInterleaveLog(
      'unregisterLayer id=$id order=${_formatLayerOrder(_layers)}',
    );
  }

  /// Remove any layer whose id matches the predicate.
  static void unregisterWhere(bool Function(String id) predicate) {
    if (_layers.isEmpty) return;

    final next = List<InterleavedOverlayLayer>.from(_layers)
      ..removeWhere((layer) => predicate(layer.id));

    if (next.length == _layers.length) return;

    _layers = next;
    _syncEntries(forceToFront: false);
    _debugInterleaveLog('unregisterWhere order=${_formatLayerOrder(_layers)}');
  }

  /// Quick membership check by id.
  static bool containsLayer(String id) {
    return _layers.any((layer) => layer.id == id);
  }

  /// Clear all interleaved layers.
  static void clearLayers() {
    if (_layers.isEmpty) return;
    _layers = <InterleavedOverlayLayer>[];
    _syncEntries(forceToFront: false);
    _debugInterleaveLog('clearLayers order=[]');
  }

  /// Removes all host overlay entries and optionally clears layer state.
  ///
  /// Useful for hard resets (for example test teardown) so stale host entries
  /// do not accumulate across widget tree lifecycles.
  static void teardownHost({bool clearLayers = true}) {
    final entries = Map<String, OverlayEntry>.from(_entries);
    _entries.clear();
    _mountedOrder = <String>[];
    _overlayState = null;
    _installScheduled = false;
    _bringToFrontScheduled = false;
    _pendingBringContext = null;
    _lastVisualBarrierOwnerId = null;
    _lastTapBarrierOwnerId = null;

    for (final entry in entries.entries) {
      _detachEntry(entry.key, entry.value, dispose: true);
    }
    _insertedIds.clear();

    if (clearLayers) {
      _layers = <InterleavedOverlayLayer>[];
    }
  }

  /// Ensure the interleaved overlay target overlay is resolved.
  static void ensureInstalled({BuildContext? context}) {
    if (!enabled) return;
    SPackagesWebRenderer.debugAdviseSkwasm();
    if (_overlayState != null && !_overlayState!.mounted) {
      _resetOverlayState();
    }
    if (context != null && context.mounted) {
      _pendingBringContext = context;
    }

    final safeContext =
        _validContext(context) ?? _validContext(_pendingBringContext);
    final resolvedNow = resolveRootOverlay(safeContext);
    if (resolvedNow != null && resolvedNow.mounted) {
      if (_overlayState != null && !identical(_overlayState, resolvedNow)) {
        _resetOverlayState();
      }
      _overlayState = resolvedNow;
      return;
    }

    if (_installScheduled) return;
    _installScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _installScheduled = false;

      final callbackContext =
          _validContext(context) ?? _validContext(_pendingBringContext);
      final overlayState = resolveRootOverlay(callbackContext);
      if (overlayState == null || !overlayState.mounted) return;

      if (_overlayState != null && !identical(_overlayState, overlayState)) {
        _resetOverlayState();
      }
      _overlayState = overlayState;
      _syncEntries(forceToFront: false, context: callbackContext);
    });
  }

  /// Bring the interleaved layer group to the front of the root overlay.
  static void bringToFront({BuildContext? context}) {
    ensureInstalled(context: context);
    _syncEntries(forceToFront: true, context: context);
  }

  static BuildContext? _validContext(BuildContext? context) {
    if (context == null || !context.mounted) return null;
    return context;
  }

  static void _resetOverlayState() {
    for (final entry in _entries.entries) {
      _detachEntry(entry.key, entry.value);
    }
    _overlayState = null;
    _mountedOrder = <String>[];
    _insertedIds.clear();
  }

  /// Resolve the best root overlay from a context or the app root.
  static OverlayState? resolveRootOverlay(BuildContext? context) {
    final safeContext = _validContext(context);
    if (safeContext != null) {
      // Prefer the true root overlay when available.
      final rootOverlay = Overlay.maybeOf(safeContext, rootOverlay: true);
      if (rootOverlay != null && rootOverlay.mounted) return rootOverlay;

      // Fallback to the nearest overlay in unusual embed cases.
      final nearestOverlay = Overlay.maybeOf(safeContext, rootOverlay: false);
      if (nearestOverlay != null && nearestOverlay.mounted) {
        return nearestOverlay;
      }
    }

    final rootElement = WidgetsBinding.instance.rootElement;
    if (rootElement == null) return null;

    final rootOverlay = Overlay.maybeOf(rootElement, rootOverlay: true);
    if (rootOverlay != null && rootOverlay.mounted) return rootOverlay;

    OverlayState? found;

    void visit(Element element) {
      if (found != null) return;
      if (element is StatefulElement && element.state is OverlayState) {
        final overlayState = element.state as OverlayState;
        if (overlayState.mounted) {
          found = overlayState;
          return;
        }
        return;
      }
      element.visitChildElements(visit);
    }

    visit(rootElement);
    return found;
  }

  /// Sort layers by activation order and stack level, stable by insertion.
  static void _sortLayers(List<InterleavedOverlayLayer> list) {
    final indexed = list.asMap().entries.toList();
    indexed.sort((a, b) {
      final byOrder = a.value.activationOrder.compareTo(
        b.value.activationOrder,
      );
      if (byOrder != 0) return byOrder;

      final byLevel = a.value.stackLevel.compareTo(b.value.stackLevel);
      if (byLevel != 0) return byLevel;

      return a.key.compareTo(b.key);
    });

    list
      ..clear()
      ..addAll(indexed.map((e) => e.value));
  }

  /// Returns `true` if every element of [subsequence] appears in [sequence]
  /// in the same relative order.
  static bool _isRelativeSubsequence(
    List<String> subsequence,
    List<String> sequence,
  ) {
    if (subsequence.isEmpty) return true;
    var subIndex = 0;
    for (final item in sequence) {
      if (item == subsequence[subIndex]) {
        subIndex++;
        if (subIndex == subsequence.length) return true;
      }
    }
    return false;
  }

  /// Detaches [entry] from whichever overlay currently holds it, and forgets
  /// its id. Optionally disposes [entry] when permanently removed.
  static void _detachEntry(
    String id,
    OverlayEntry entry, {
    bool dispose = false,
  }) {
    final bool tracked = _insertedIds.remove(id);
    if (tracked || entry.mounted) {
      entry.remove();
    }
    if (dispose) {
      entry.dispose();
    }
  }

  static void _syncEntries({
    bool forceToFront = false,
    BuildContext? context,
    Set<String> changedIds = const <String>{},
    Set<String> reorderedIds = const <String>{},
  }) {
    if (!enabled) return;

    final safeContext =
        _validContext(context) ?? _validContext(_pendingBringContext);
    final staleOverlayState = _overlayState;
    final overlayState =
        (staleOverlayState != null && staleOverlayState.mounted)
        ? staleOverlayState
        : resolveRootOverlay(safeContext);
    if (overlayState == null || !overlayState.mounted) {
      _resetOverlayState();
      ensureInstalled(context: safeContext);
      return;
    }
    if (staleOverlayState != null &&
        !identical(staleOverlayState, overlayState)) {
      _resetOverlayState();
    }
    _overlayState = overlayState;

    final desiredIds = _layers.map((layer) => layer.id).toSet();
    final currentIds = List<String>.from(_entries.keys);

    for (final id in currentIds) {
      if (desiredIds.contains(id)) continue;
      final removed = _entries.remove(id);
      if (removed != null) {
        _detachEntry(id, removed, dispose: true);
      }
    }

    _mountedOrder = _mountedOrder
        .where((id) => desiredIds.contains(id) && _insertedIds.contains(id))
        .toList(growable: false);

    InterleavedOverlayLayer? findLayer(String id) {
      for (final layer in _layers) {
        if (layer.id == id) return layer;
      }
      return null;
    }

    for (final layer in _layers) {
      _entries.putIfAbsent(
        layer.id,
        () => OverlayEntry(
          maintainState: true,
          builder: (overlayContext) {
            final currentLayer = findLayer(layer.id);
            if (currentLayer == null) {
              return const SizedBox.shrink();
            }

            return KeyedSubtree(
              key: ValueKey('interleave_layer_${currentLayer.id}'),
              child: currentLayer.builder(),
            );
          },
        ),
      );
    }

    final desiredOrder = _layers
        .map((layer) => layer.id)
        .toList(growable: false);

    if (desiredOrder.isEmpty) {
      _mountedOrder = <String>[];
      _lastVisualBarrierOwnerId = null;
      _lastTapBarrierOwnerId = null;
      return;
    }

    if (forceToFront) {
      // Explicit promote-all: detach and re-insert every managed entry at the
      // top of the root overlay in exact desiredOrder.
      for (final id in desiredOrder) {
        final entry = _entries[id]!;
        _detachEntry(id, entry);
      }
      for (final id in desiredOrder) {
        overlayState.insert(_entries[id]!);
        _insertedIds.add(id);
      }
      _mountedOrder = desiredOrder;
    } else {
      // If specific layers changed their sort keys (e.g. bringToFront /
      // sendToBack), detach only those layers so all other mounted subtrees
      // keep their Element & State intact.
      if (reorderedIds.isNotEmpty) {
        for (final id in reorderedIds) {
          final entry = _entries[id];
          if (entry != null && _insertedIds.contains(id)) {
            _detachEntry(id, entry);
          }
        }
        _mountedOrder = _mountedOrder
            .where((id) => _insertedIds.contains(id))
            .toList(growable: false);
      }

      // Fallback safety: if the remaining attached entries are still not a
      // relative subsequence of desiredOrder, detach them so we can re-insert
      // cleanly in exact order.
      if (!_isRelativeSubsequence(_mountedOrder, desiredOrder)) {
        for (final id in _mountedOrder) {
          final entry = _entries[id];
          if (entry != null) {
            _detachEntry(id, entry);
          }
        }
        _mountedOrder = <String>[];
      }

      // Insert only entries that are not yet attached, placing each one
      // directly below the next already-attached entry (or at the top when
      // none sit above it). Existing entries remain untouched and preserve
      // their mounted State.
      OverlayEntry? nextInsertedEntry;
      for (var i = desiredOrder.length - 1; i >= 0; i--) {
        final id = desiredOrder[i];
        final entry = _entries[id]!;
        if (_insertedIds.contains(id)) {
          nextInsertedEntry = entry;
          continue;
        }
        if (nextInsertedEntry != null) {
          overlayState.insert(entry, below: nextInsertedEntry);
        } else {
          overlayState.insert(entry);
        }
        _insertedIds.add(id);
        nextInsertedEntry = entry;
      }
      _mountedOrder = desiredOrder;
    }

    // Recompute barrier owners and mark only affected entries dirty.
    final nextVisualOwner = visualBarrierOwnerLayerId;
    final nextTapOwner = tapBarrierOwnerLayerId;

    final idsToRebuild = <String>{...changedIds};
    if (nextVisualOwner != _lastVisualBarrierOwnerId) {
      if (_lastVisualBarrierOwnerId != null) {
        idsToRebuild.add(_lastVisualBarrierOwnerId!);
      }
      if (nextVisualOwner != null) {
        idsToRebuild.add(nextVisualOwner);
      }
      _lastVisualBarrierOwnerId = nextVisualOwner;
    }
    if (nextTapOwner != _lastTapBarrierOwnerId) {
      if (_lastTapBarrierOwnerId != null) {
        idsToRebuild.add(_lastTapBarrierOwnerId!);
      }
      if (nextTapOwner != null) {
        idsToRebuild.add(nextTapOwner);
      }
      _lastTapBarrierOwnerId = nextTapOwner;
    }

    for (final id in idsToRebuild) {
      _entries[id]?.markNeedsBuild();
    }
  }
}
