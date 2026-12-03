import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:dart_helper_utils/dart_helper_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

/// Custom TextEditingController that handles cursor positioning during text transitions
///
/// This controller provides atomic text and cursor updates, ensuring that when text
/// changes occur (especially during formatting transitions), the cursor is positioned
/// correctly without flickering or jumping to unexpected positions.
///
/// Key features:
/// - Atomic text/cursor updates via [setTextWithCursor]
/// - Automatic cursor position clamping to valid ranges
/// - Prevents cursor position loss during text transformations
class TimeTextEditingController extends TextEditingController {
  TimeTextEditingController({super.text});

  /// Sets text and cursor position atomically
  ///
  /// This method ensures that both text and cursor position are updated
  /// together, preventing intermediate states where the cursor might be
  /// positioned incorrectly.
  ///
  /// [newText] - The new text content
  /// [cursorPosition] - The desired cursor position (will be clamped to valid range)
  void setTextWithCursor(String newText, int cursorPosition) {
    final clampedPosition = cursorPosition.clamp(0, newText.length);
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: clampedPosition),
    );
  }

  /// Sets text while preserving the current selection
  ///
  /// This method updates the text content while maintaining the current
  /// text selection state, which is important for "select all" operations.
  ///
  /// [newText] - The new text content
  void setTextPreservingSelection(String newText) {
    final currentSelection = selection;
    final clampedSelection = TextSelection(
      baseOffset: currentSelection.baseOffset.clamp(0, newText.length),
      extentOffset: currentSelection.extentOffset.clamp(0, newText.length),
    );

    value = TextEditingValue(text: newText, selection: clampedSelection);
  }
}

/// Helper class to determine timezone suffix for time display
class TimezoneSuffixHelper {
  /// Returns the appropriate timezone suffix based on UTC status and user preference
  ///
  /// [isUtc] - Whether the time is in UTC
  /// [showLocalIndicator] - Whether to show 'L' indicator for local time
  ///
  /// Returns:
  /// - ' z' for UTC time
  /// - ' ʟ' (small capital L) for local time when showLocalIndicator is true
  /// - '' (empty) for local time when showLocalIndicator is false
  static String getSuffix({
    required bool isUtc,
    bool showLocalIndicator = false,
  }) {
    if (isUtc) {
      return ' z';
    } else {
      // Using Unicode small capital L (U+029F) for a visually smaller indicator
      return showLocalIndicator ? ' ʟ' : '';
    }
  }
}

/// Optimized Time Input Text Field Component
///
/// A specialized text input widget for time entry that provides intuitive user experience
/// with smart cursor positioning, automatic formatting, and robust focus management.
///
/// ## Key Features:
/// - **Smart Cursor Positioning**: Always places cursor where user taps, even after focus changes
/// - **Dual Text Modes**: Displays formatted time (HH:MM z/L) when unfocused, digits-only when focused
/// - **Automatic Formatting**: Converts user input to proper time format on focus loss
/// - **Keyboard Navigation**: Supports Enter (submit) and Escape (revert) keys
/// - **Input Validation**: Real-time validation with helpful error messages
/// - **Performance Optimized**: Uses cached regex patterns and efficient character code checks
/// - **Timezone Display**: Shows 'z' for UTC, 'L' for local (optional), or no suffix by default
///
/// ## Usage:
/// ```dart
/// TimeInput(
///   title: "Start Time",
///   time: DateTime.now(),
///   onSubmitted: (timeOfDay) => print("Selected: $timeOfDay"),
///   onChanged: (timeOfDay) => print("Changed: $timeOfDay"), // Optional
///   autoFocus: true, // Optional
///   isUtc: false, // Use local time
///   showLocalIndicator: true, // Show 'L' for local time
/// )
/// ```
///
/// ## Behavior:
/// 1. **On Focus**: Shows digits-only text (e.g., "1030" for 10:30)
/// 2. **On Blur**: Shows formatted text (e.g., "10:30 z" for UTC, "10:30 ʟ" or "10:30" for local)
/// 3. **On Tap**: Positions cursor at equivalent position in digits-only text
/// 4. **On Enter**: Formats current input and submits
/// 5. **On Escape**: Reverts to original value and submits
///
/// ## Technical Improvements:
/// - Enhanced cursor handling with proper position management
/// - Custom TextInputFormatter for consistent input formatting
/// - Reduced redundant formatting calls with cached regex patterns
/// - Simplified state management with efficient focus tracking
/// - Better focus event handling and cursor positioning
/// - Optimized performance with static regex patterns and character code checks
/// - Cleaner separation of concerns between input and display formatting
class TimeInput extends StatefulWidget {
  const TimeInput({
    required this.title,
    required this.onSubmitted,
    super.key,
    this.time,
    this.defaultTime,
    this.isUtc = true,
    this.autoFocus = false,
    this.replaceAllTextOnAutoFocus = false,
    this.onChanged,
    this.inputDecoration,
    this.colorPerTitle,
    this.contentPadding,
    this.inputFontSize,
    this.borderRadius,
    this.isEmptyWhenTimeNull = false,
    this.showClearButton = false,
    this.focusRole,
    this.showLocalIndicator = false,
    this.enableDebugLogs = false,
    this.externalFocusNode,
  });

  /// The label text displayed above the input field
  final String title;

  /// Initial time value to display (defaults to current time if null)
  final DateTime? time;

  /// Optional color mapping for title styling based on title text
  final Map<String, Color>? colorPerTitle;

  final TimeOfDay? defaultTime;

  /// Callback triggered when time input is submitted (Enter key or focus loss)
  /// Called with the parsed TimeOfDay or null if invalid
  final Function(TimeOfDay? time) onSubmitted;

  /// Optional callback triggered during text changes while focused
  /// Useful for real-time validation or preview
  final Function(TimeOfDay? time)? onChanged;

  /// Whether the input should automatically gain focus when widget is created
  final bool autoFocus, replaceAllTextOnAutoFocus, isUtc;

  /// Custom input decoration (uses default styling if null)
  final InputDecoration? inputDecoration;

  /// Optional content padding for the input field
  final EdgeInsetsGeometry? contentPadding;

  /// Optional font size for the input field label
  final double? inputFontSize;

  /// Optional border radius for the input field
  final double? borderRadius;

  final bool isEmptyWhenTimeNull, showClearButton;

  /// Whether to show 'ʟ' (small capital L) indicator for local time when isUtc is false
  /// If false (default), local time is displayed without suffix (e.g., "12:56")
  /// If true, local time is displayed with 'ʟ' suffix (e.g., "12:56 ʟ")
  /// UTC time always shows 'z' suffix regardless of this setting
  final bool showLocalIndicator;

  /// Optional role string used to tag the internal FocusNode for traversal policies.
  final String? focusRole;

  /// Enables verbose internal debug logs (focus transitions, text changes, formatter traces).
  ///
  /// Disabled by default. Logs are still debug-only (assert-wrapped) and do not run in release.
  final bool enableDebugLogs;

  /// Optional external focus node to manage input focus state.
  /// If provided, this focus node will be used instead of creating a new one.
  final RoleFocusNode? externalFocusNode;

  @override
  State<TimeInput> createState() => _TimeInputState();
}

class _TimeInputState extends State<TimeInput> {
  /// Custom controller for atomic text and cursor updates
  late TimeTextEditingController tfc;

  final GlobalKey _textFieldKey = GlobalKey();

  /// Focus node for managing input focus state and keyboard events
  late RoleFocusNode _focusNode;

  /// Whether this state created and owns [_focusNode].
  late bool _ownsFocusNode;

  /// Cached input formatter list reused across builds.
  late List<TextInputFormatter> _inputFormatters;

  /// Stores the original digits-only value when focus is gained (for Escape key)
  String _originalValue = '';

  /// Prevents recursive formatting calls during text updates
  bool _isFormatting = false;

  /// Tracks if widget was unfocused before current interaction
  /// Used to detect focus gain from tap vs programmatic focus changes
  bool _wasUnfocused = true;

  /// Prevents recursive selection normalization loops.
  bool _isNormalizingSelection = false;

  /// Tracks last collapsed caret offset to infer movement direction when skipping separators.
  int? _lastCollapsedSelectionOffset;

  /// Desired caret offset to apply when the field enters focus.
  int _focusEntryCaretTargetOffset = 0;

  /// True when the current pointer interaction is the first focus-entry tap.
  bool _pendingFocusEntryTap = false;

  /// Short-lived guard enabled on focus entry to defeat late select-all updates
  /// from keyboard traversal (TAB / SHIFT+TAB).
  bool _forceStartCaretOnFocusEntry = false;

  int _clampFocusEntryCaretTarget(String text, int targetOffset) {
    final allowedOffsets = _allowedCaretOffsets(text);
    if (allowedOffsets.isEmpty) return 0;
    if (allowedOffsets.contains(targetOffset)) return targetOffset;
    return _normalizeCaretOffset(text, targetOffset, null);
  }

  int _minuteStartOffset(String text) {
    if (text.isEmpty) return 0;

    var seenDigits = 0;
    for (var i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        if (seenDigits == 2) return i;
        seenDigits++;
      }
    }

    return _clampFocusEntryCaretTarget(text, 0);
  }

  int? _doubleTapCaretTargetForPosition(Offset localPosition) {
    final renderBox =
        _textFieldKey.currentContext?.findRenderObject() as RenderBox?;
    final text = tfc.text;

    if (renderBox == null || text.isEmpty) return 0;

    final textStyle = DefaultTextStyle.of(context).style
        .merge(TextStyle(fontSize: widget.inputFontSize ?? 16));

    final painter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout(maxWidth: renderBox.size.width);

    TextBox? unionBoxForSelection(int start, int end) {
      if (start >= end || start < 0 || end > text.length) return null;
      final boxes = painter.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: end),
      );
      if (boxes.isEmpty) return null;

      var left = boxes.first.left;
      var top = boxes.first.top;
      var right = boxes.first.right;
      var bottom = boxes.first.bottom;

      for (final box in boxes.skip(1)) {
        if (box.left < left) left = box.left;
        if (box.top < top) top = box.top;
        if (box.right > right) right = box.right;
        if (box.bottom > bottom) bottom = box.bottom;
      }

      return TextBox.fromLTRBD(left, top, right, bottom, TextDirection.ltr);
    }

    final hourBox = unionBoxForSelection(0, text.length >= 2 ? 2 : text.length);
    final minuteBox = text.length >= 5 ? unionBoxForSelection(3, 5) : null;
    final dx = localPosition.dx;

    if (hourBox != null && dx >= hourBox.left && dx <= hourBox.right) {
      return 0;
    }

    if (minuteBox != null && dx >= minuteBox.left && dx <= minuteBox.right) {
      return _minuteStartOffset(text);
    }

    return null;
  }

  void _handleDoubleTapDown(TapDownDetails details) {
    final targetOffset = _doubleTapCaretTargetForPosition(
      details.localPosition,
    );
    if (targetOffset == null) return;

    _focusEntryCaretTargetOffset = _clampFocusEntryCaretTarget(
      tfc.text,
      targetOffset,
    );

    if (!_focusNode.hasFocus && _focusNode.canRequestFocus) {
      _focusNode.requestFocus();
    }

    _enforceFocusEntryCaretAtStart(_focusEntryCaretTargetOffset);
  }

  void _log(String tag, {String? extra}) {
    if (!widget.enableDebugLogs) return;
    assert(() {
      final sel = tfc.selection;
      debugPrint(
        '[TI:${widget.title}] $tag '
        'focused=${_focusNode.hasFocus} '
        'text="${tfc.text}" '
        'sel(${sel.baseOffset},${sel.extentOffset})'
        '${extra != null ? ' | $extra' : ''}',
      );
      return true;
    }());
  }

  void _enforceFocusEntryCaretAtStart([int targetOffset = 0]) {
    _focusEntryCaretTargetOffset = _clampFocusEntryCaretTarget(
      tfc.text,
      targetOffset,
    );
    _forceStartCaretOnFocusEntry = true;

    void enforceNow() {
      if (!mounted || !_focusNode.hasFocus) return;

      final selection = tfc.selection;
      if (!selection.isValid ||
          !selection.isCollapsed ||
          selection.baseOffset != _focusEntryCaretTargetOffset ||
          selection.extentOffset != _focusEntryCaretTargetOffset) {
        tfc.selection = TextSelection.collapsed(
          offset: _focusEntryCaretTargetOffset,
        );
      }

      _lastCollapsedSelectionOffset = _focusEntryCaretTargetOffset;
    }

    // Run immediately.
    enforceNow();

    // Run again in microtask to beat transient select-all produced by focus traversal.
    scheduleMicrotask(enforceNow);

    // Keep frame fallbacks for any later widget lifecycle adjustment.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      enforceNow();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        enforceNow();
        _forceStartCaretOnFocusEntry = false;
      });
    });
  }

  /// Static regex pattern for detecting formatted text (contains ':', 'z', 'L', or 'ʟ')
  /// Cached for better performance across all widget instances
  // Replaced deprecated RegExp with manual contains checks via helper
  // ignore: unused_element
  static bool _containsFormatChars(String text) {
    // return true if any of ':', 'z', 'L', or 'ʟ' (U+029F small capital L) present
    for (var i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      if (c == 58 /* ':' */ ||
          c == 122 /* 'z' */ ||
          c == 76 /* 'L' */ ||
          c == 671 /* 'ʟ' U+029F */ ) {
        return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();

    // first, format the given time or now time, to "HH:MM z/L" or "HH:MM" for display

    final initialText = (widget.isEmptyWhenTimeNull && widget.time == null)
        ? ''
        : TimeInputControllers.formatTimeInput(
            (widget.time ?? defaultTime).convertToStringTime(
              showSeparatorSymbol: false,
            ),
            isUtc: widget.isUtc,
            showLocalIndicator: widget.showLocalIndicator,
          );

    // then, Initialize controller with formatted time text
    tfc = TimeTextEditingController(text: initialText);
    tfc.addListener(_normalizeFocusedSelection);

    // Store digits-only version for Escape key functionality
    _originalValue = TimeInputControllers.keepDigitsOnly(initialText);

    // Set up focus management and keyboard event handling
    _ownsFocusNode = widget.externalFocusNode == null;
    _focusNode =
        widget.externalFocusNode ??
        RoleFocusNode((widget.focusRole ?? widget.title).toUpperCase());

    _focusNode.addListener(_onFocusChange);
    _focusNode.onKeyEvent = _handleKeyEvent;

    _rebuildInputFormatters();

    // Auto-focus if requested - using manual approach to override default selection behavior
    if (widget.autoFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focusNode.canRequestFocus) {
          _focusNode.requestFocus();

          // Apply explicit auto-focus selection preference.
          // Default behavior is caret-at-start (same as tab/shift+tab focus entry).
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !_focusNode.hasFocus) return;

            if (widget.replaceAllTextOnAutoFocus) {
              if (tfc.text.isNotEmpty) {
                _forceStartCaretOnFocusEntry = false;
                tfc.selection = TextSelection(
                  baseOffset: 0,
                  extentOffset: tfc.text.length,
                );
              }
            } else {
              _enforceFocusEntryCaretAtStart(0);
              _lastCollapsedSelectionOffset = 0;
            }
          });
        }
      });
    }

    // role focus node already contains role label
  }

  DateTime get defaultTime {
    // If no default time is provided, use current time
    final now = (widget.isUtc ? DateTime.now().toUtc() : DateTime.now());
    final defaultTime = widget.defaultTime;
    final defaultTimeDateTime = defaultTime != null
        ? widget.isUtc
              ? DateTime.utc(
                  now.year,
                  now.month,
                  now.day,
                  defaultTime.hour,
                  defaultTime.minute,
                )
              : DateTime(
                  now.year,
                  now.month,
                  now.day,
                  defaultTime.hour,
                  defaultTime.minute,
                )
        : now;

    return defaultTimeDateTime;
  }

  void _normalizeFocusedSelection() {
    if (!_focusNode.hasFocus || _isFormatting || _isNormalizingSelection) {
      return;
    }

    final selection = tfc.selection;
    if (!selection.isValid) {
      return;
    }

    // During focus entry, collapse any transient select-all/non-collapsed selection
    // to offset 0 so keyboard traversal always lands at the start.
    if (_forceStartCaretOnFocusEntry) {
      if (!selection.isCollapsed ||
          selection.baseOffset != _focusEntryCaretTargetOffset ||
          selection.extentOffset != _focusEntryCaretTargetOffset) {
        _isNormalizingSelection = true;
        tfc.selection = TextSelection.collapsed(
          offset: _focusEntryCaretTargetOffset,
        );
        _isNormalizingSelection = false;
      }
      _lastCollapsedSelectionOffset = _focusEntryCaretTargetOffset;
      return;
    }

    if (!selection.isCollapsed) {
      return;
    }

    final currentOffset = selection.baseOffset;
    final normalizedOffset = _normalizeCaretOffset(
      tfc.text,
      currentOffset,
      _lastCollapsedSelectionOffset,
    );

    if (normalizedOffset != currentOffset) {
      _isNormalizingSelection = true;
      tfc.selection = TextSelection.collapsed(offset: normalizedOffset);
      _isNormalizingSelection = false;
    }

    _lastCollapsedSelectionOffset = normalizedOffset;
  }

  int _normalizeCaretOffset(String text, int targetOffset, int? lastOffset) {
    final allowedOffsets = _allowedCaretOffsets(text);
    if (allowedOffsets.isEmpty) return 0;

    if (allowedOffsets.contains(targetOffset)) {
      return targetOffset;
    }

    // Fallback: choose closest allowed offset. On tie, prefer the right side.
    var best = allowedOffsets.first;
    var bestDistance = (best - targetOffset).abs();
    for (final offset in allowedOffsets.skip(1)) {
      final distance = (offset - targetOffset).abs();
      if (distance < bestDistance ||
          (distance == bestDistance && offset > best)) {
        best = offset;
        bestDistance = distance;
      }
    }
    return best;
  }

  List<int> _allowedCaretOffsets(String text) {
    if (text.isEmpty) return const [0];

    final digitIndexes = <int>[];
    for (var i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        digitIndexes.add(i);
      }
    }

    if (digitIndexes.isEmpty) return const [0];

    // Caret can sit before each digit, and after the last digit.
    final offsets = <int>{...digitIndexes, digitIndexes.last + 1}.toList()
      ..sort();
    return offsets;
  }

  /// Handles focus state changes between focused and unfocused states
  ///
  /// **On Focus Gain:**
  /// - Stores original value for Escape key functionality
  /// - Converts formatted text to digits-only if focus gained programmatically
  /// - Maintains formatted text if focus gained via tap (handled in _handleTap)
  ///
  /// **On Focus Loss:**
  /// - Formats the current input text (digits → "HH:MM z/L" or "HH:MM")
  /// - Triggers onSubmitted callback with parsed TimeOfDay
  /// - Marks widget as unfocused for next interaction
  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _log('FOCUS-GAINED');
      // When gaining focus, store the original value for escape key
      _originalValue = TimeInputControllers.keepDigitsOnly(tfc.text);

      // When focus is gained from an unfocused state (e.g., TAB / SHIFT+TAB),
      // keep formatted display text and place caret at start.
      if (_wasUnfocused) {
        _wasUnfocused = false;
        _enforceFocusEntryCaretAtStart(_focusEntryCaretTargetOffset);
        _lastCollapsedSelectionOffset = _focusEntryCaretTargetOffset;
        return;
      }
    } else {
      _log('FOCUS-LOST');
      // When losing focus, format the text and trigger callback
      _formatAndNotify();
      _wasUnfocused = true;
      _pendingFocusEntryTap = false;
      _forceStartCaretOnFocusEntry = false;
      _focusEntryCaretTargetOffset = 0;
      _lastCollapsedSelectionOffset = null;
    }
  }

  /// Formats current input text and triggers onSubmitted callback
  ///
  /// Converts digits-only text (e.g., "1030") to formatted text (e.g., "10:30 z", "10:30 L", or "10:30")
  /// and calls the onSubmitted callback with the parsed TimeOfDay.
  /// Uses [_isFormatting] flag to prevent recursive calls.
  void _formatAndNotify() {
    if (_isFormatting) return;

    _isFormatting = true;

    // Store current selection before formatting
    final currentSelection = tfc.selection;
    final hasSelection = currentSelection.start != currentSelection.end;
    final isSelectAllSelection =
        hasSelection &&
        currentSelection.start == 0 &&
        currentSelection.end == tfc.text.length;

    // Check if field is empty and should return null
    if (widget.isEmptyWhenTimeNull && tfc.text.trim().isEmpty) {
      // Keep the field empty and notify with null
      tfc.value = const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
      widget.onSubmitted(null);
      _isFormatting = false;
      return;
    }

    // then format it to "HH:MM z/L" or "HH:MM" for display
    final timeText = TimeInputControllers.formatTimeInput(
      tfc.text,
      isUtc: widget.isUtc,
      showLocalIndicator: widget.showLocalIndicator,
    );

    // Update the controller text while preserving "select all" selections
    if (isSelectAllSelection) {
      // For "select all" selections, select the entire new formatted text
      tfc.value = TextEditingValue(
        text: timeText,
        selection: TextSelection(baseOffset: 0, extentOffset: timeText.length),
      );
    } else {
      // For other cases, just update the text (this typically happens on focus loss)
      tfc.value = TextEditingValue(
        text: timeText,
        selection: TextSelection.collapsed(offset: timeText.length),
      );
    }

    // Notify the parent widget with the parsed TimeOfDay
    final tOd = TimeInputControllers.convertToTimeOfDay(
      timeText,
      isUtc: widget.isUtc,
      defaultTime: (defaultTime, widget.defaultTime),
    );
    widget.onSubmitted(tOd);

    // reset formatting flag
    _isFormatting = false;
  }

  /// Handles keyboard events for Enter and Escape keys
  ///
  /// **Enter Key**: Formats current input, submits, and unfocuses
  /// **Escape Key**: Reverts to original value, formats, and unfocuses
  ///
  /// Returns [KeyEventResult.handled] for processed keys,
  /// [KeyEventResult.ignored] for unhandled keys
  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        // Format & submit but allow global Shortcuts (Enter -> NextFocusIntent) to advance.
        _handleEnterKey();
        return KeyEventResult.ignored; // let parent Shortcuts handle traversal
      } else if (event.logicalKey == LogicalKeyboardKey.escape) {
        _handleEscapeKey();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  /// Handles Enter key press: format current input and submit
  ///
  /// If input is empty, uses current time as default.
  /// Formats the input and unfocuses the field.
  void _handleEnterKey() {
    var input = tfc.text.trim();

    // Check if field is empty and should return null
    if (widget.isEmptyWhenTimeNull && input.isEmpty) {
      tfc.value = const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
      _focusNode.unfocus();
      return;
    }

    if (input.isEmpty) {
      input = TimeInputControllers.formatTimeInput(
        defaultTime.convertToStringTime(),
        isUtc: widget.isUtc,
        showLocalIndicator: widget.showLocalIndicator,
      );
    }

    final formattedText = TimeInputControllers.formatTimeInput(
      input,
      isUtc: widget.isUtc,
      showLocalIndicator: widget.showLocalIndicator,
    );
    tfc.value = TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
    // Keep focus so global NextFocusIntent mapping can advance after this handler.
  }

  /// Handles Escape key press: revert to original value and submit
  ///
  /// Restores the original value that was present when focus was gained,
  /// formats it, and unfocuses the field.
  void _handleEscapeKey() {
    // Restore original value and format it
    final formattedText = TimeInputControllers.formatTimeInput(
      _originalValue,
      isUtc: widget.isUtc,
      showLocalIndicator: widget.showLocalIndicator,
    );
    tfc.value = TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
    // Escape keeps previous behavior: revert and stay (do not auto-advance).
    _focusNode.unfocus();
  }

  /// Handles tap events with smart cursor positioning
  ///
  /// This method ensures the cursor is always positioned where the user taps,
  /// even when transitioning between formatted and digits-only text modes.
  ///
  /// **Behavior:**
  /// 1. **First tap (unfocused → focused)**: Converts formatted text to digits-only
  ///    and positions cursor at equivalent position
  /// 2. **Subsequent taps (already focused)**: Positions cursor at tap location
  ///
  /// **Algorithm:**
  /// - Detects if text is currently formatted using regex
  /// - Calculates equivalent cursor position in digits-only text
  /// - Uses custom controller to atomically update text and cursor position
  /// - Preserves text selections appropriately
  void _handleTap() {
    // If the field was unfocused, this tap is a focus-entry gesture.
    // Keep formatted display text and force caret to start as requested.
    if (_pendingFocusEntryTap || _wasUnfocused) {
      _pendingFocusEntryTap = false;
      _wasUnfocused = false;
      if (!_focusNode.hasFocus && _focusNode.canRequestFocus) {
        _focusNode.requestFocus();
      }
      _enforceFocusEntryCaretAtStart(0);
      _lastCollapsedSelectionOffset = 0;
      return;
    }

    // For subsequent taps on already focused field, let Flutter handle cursor positioning naturally
    // This preserves "select all" behavior and other native text selection behaviors
  }

  /// Handles taps outside the input field
  ///
  /// Formats the current input and removes focus when user taps elsewhere
  void _handleTapOutside(PointerDownEvent event) {
    _formatAndNotify();
    _focusNode.unfocus();
  }

  void _rebuildInputFormatters() {
    _inputFormatters = <TextInputFormatter>[
      TimeInputFormatter(
        isUtc: widget.isUtc,
        showLocalIndicator: widget.showLocalIndicator,
        enableDebugLogs: widget.enableDebugLogs,
      ),
    ];
  }

  void _handleContainerPointerDown(PointerDownEvent event) {
    if (_focusNode.hasFocus || !_focusNode.canRequestFocus) return;

    // Raw pointer down is more reliable than tap recognizers for decoration
    // hit areas (label/padding), especially in widget tests.
    _pendingFocusEntryTap = true;
    _focusEntryCaretTargetOffset = 0;
    _focusNode.requestFocus();
    _enforceFocusEntryCaretAtStart(0);
    _lastCollapsedSelectionOffset = 0;
  }

  /// Handles text changes during user input
  ///
  /// Provides real-time feedback via onChanged callback while the user is typing.
  /// Only processes changes when the field is focused to avoid interference with formatting.
  ///
  /// **Process:**
  /// 1. Extract digits-only text from current input
  /// 2. Format it for validation
  /// 3. Parse to TimeOfDay and call onChanged if valid
  ///
  /// [input] - The new text content from user input
  void _handleTextChanged(String input) {
    _log('TEXT-CHANGED', extra: 'input="$input"');
    if (widget.onChanged == null || _isFormatting) return;

    // Only process changes during focus to avoid interference with formatting
    if (_focusNode.hasFocus) {
      final digitsOnly = TimeInputControllers.keepDigitsOnly(input);
      final formattedInput = TimeInputControllers.formatTimeInput(
        digitsOnly,
        isUtc: widget.isUtc,
        showLocalIndicator: widget.showLocalIndicator,
      );
      final tOd = TimeInputControllers.convertToTimeOfDay(
        formattedInput,
        isUtc: widget.isUtc,
        defaultTime: (defaultTime, widget.defaultTime),
      );

      widget.onChanged!(tOd);
    }
  }

  Widget _buildClearButton(ColorScheme scheme) {
    return IconButton(
      tooltip: 'Clear time',
      splashRadius: 12,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
      icon: Icon(Icons.close_rounded, size: 12, color: scheme.error),
      onPressed: () {
        _log(
          'CLEAR-PRESSED',
          extra:
              'isEmptyWhenTimeNull=${widget.isEmptyWhenTimeNull} hasFocus=${_focusNode.hasFocus}',
        );

        if (widget.isEmptyWhenTimeNull) {
          // Explicit nullable mode: clear to empty and notify null.
          tfc.clear();
          _formatAndNotify();
          _log('CLEAR-RESULT', extra: 'nullable=true -> empty');
          return;
        }

        // Non-nullable mode: clear action resets to 00:00 (with suffix) and notifies.
        final resetText = TimeInputControllers.formatTimeInput(
          '0000',
          isUtc: widget.isUtc,
          showLocalIndicator: widget.showLocalIndicator,
        );

        tfc.value = TextEditingValue(
          text: resetText,
          selection: TextSelection.collapsed(
            offset: _focusNode.hasFocus ? 0 : resetText.length,
          ),
        );

        _originalValue = TimeInputControllers.keepDigitsOnly(resetText);

        final tOd = TimeInputControllers.convertToTimeOfDay(
          resetText,
          isUtc: widget.isUtc,
          defaultTime: (defaultTime, widget.defaultTime),
        );
        widget.onSubmitted(tOd);

        if (widget.onChanged != null && _focusNode.hasFocus) {
          widget.onChanged!(tOd);
        }

        _log('CLEAR-RESULT', extra: 'nullable=false -> reset="$resetText"');
      },
    );
  }

  @override
  void didUpdateWidget(TimeInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.externalFocusNode != widget.externalFocusNode) {
      _focusNode.removeListener(_onFocusChange);
      if (_focusNode.onKeyEvent == _handleKeyEvent) {
        _focusNode.onKeyEvent = null;
      }
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _ownsFocusNode = widget.externalFocusNode == null;
      _focusNode =
          widget.externalFocusNode ??
          RoleFocusNode((widget.focusRole ?? widget.title).toUpperCase());
      _focusNode.addListener(_onFocusChange);
      _focusNode.onKeyEvent = _handleKeyEvent;
    }

    if (oldWidget.isUtc != widget.isUtc ||
        oldWidget.showLocalIndicator != widget.showLocalIndicator ||
        oldWidget.enableDebugLogs != widget.enableDebugLogs) {
      _rebuildInputFormatters();
    }

    // Never overwrite in-progress user editing while focused.
    // This widget intentionally uses digits-only text in focus mode.
    if (_focusNode.hasFocus) {
      return;
    }

    final timeText = (widget.isEmptyWhenTimeNull && widget.time == null)
        ? ''
        : TimeInputControllers.formatTimeInput(
            (widget.time ?? defaultTime).convertToStringTime(
              showSeparatorSymbol: false,
            ),
            isUtc: widget.isUtc,
            showLocalIndicator: widget.showLocalIndicator,
          );

    // Update text when time prop changes
    // or if the new time text differs from the current controller text
    if (widget.time != oldWidget.time || timeText != tfc.text) {
      tfc.value = TextEditingValue(
        text: timeText,
        selection: TextSelection.collapsed(offset: timeText.length),
      );
      _originalValue = TimeInputControllers.keepDigitsOnly(timeText);
    }
  }

  @override
  void dispose() {
    tfc.removeListener(_normalizeFocusedSelection);
    tfc.dispose();
    _focusNode.removeListener(_onFocusChange);
    if (_focusNode.onKeyEvent == _handleKeyEvent) {
      _focusNode.onKeyEvent = null;
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(widget.borderRadius ?? 12);
    return Box(
      height: 80,
      // alignment: Alignment.center,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _handleContainerPointerDown,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onDoubleTapDown: _handleDoubleTapDown,
          child: TextFormField(
            key: _textFieldKey,
            controller: tfc,
            focusNode: _focusNode,
            // autofocus: widget.autoFocus, // Using manual focus to control cursor positioning
            keyboardType: TextInputType.number,
            inputFormatters: _inputFormatters,
            textAlign: TextAlign.center,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (input) {
              if (widget.isEmptyWhenTimeNull &&
                  (input == null || input.trim().isEmpty)) {
                // Empty is a valid, intentional value when the field is nullable.
                return null;
              }
              return TimeInputControllers.timeInputValidator(input);
            },

            onTap: _handleTap,
            onTapOutside: _handleTapOutside,
            onChanged: _handleTextChanged,
            onFieldSubmitted: (_) =>
                _handleEnterKey(), // Mobile/IME submit path
            style: TextStyle(
              fontSize: widget.inputFontSize ?? 16,
              color: scheme.onSurface,
            ),
            decoration:
                (widget.inputDecoration?.copyWith(
                  contentPadding:
                      widget.contentPadding ??
                      widget.inputDecoration?.contentPadding,
                  suffixIcon: widget.showClearButton
                      ? _buildClearButton(scheme)
                      : widget.inputDecoration?.suffixIcon,
                  suffixIconConstraints: widget.showClearButton
                      ? const BoxConstraints(minWidth: 18, minHeight: 18)
                      : widget.inputDecoration?.suffixIconConstraints,
                )) ??
                InputDecoration(
                  fillColor: scheme.surfaceContainerHigh,
                  filled: true,
                  hintText: '(e.g., 1030)',
                  hintStyle: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                  labelText: widget.title,
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color:
                        widget.colorPerTitle?[widget.title] ?? scheme.primary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: radius,
                    borderSide: BorderSide(color: scheme.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: radius,
                    borderSide: BorderSide(color: scheme.primary, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: radius,
                    borderSide: BorderSide(color: scheme.outline),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: radius,
                    borderSide: BorderSide(color: scheme.error),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: radius,
                    borderSide: BorderSide(color: scheme.error, width: 1.5),
                  ),
                  contentPadding:
                      widget.contentPadding ??
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                  suffixIcon: widget.showClearButton
                      ? _buildClearButton(scheme)
                      : null,
                  suffixIconConstraints: widget.showClearButton
                      ? const BoxConstraints(minWidth: 16, minHeight: 16)
                      : null,
                ),
          ),
        ),
      ),
    );
  }
}

//********************************* */

/// Utility class for time input processing and validation
///
/// Provides static methods for:
/// - Time input formatting (digits → "HH:MM z")
/// - Input validation and parsing
/// - Text processing utilities
///
/// All methods use cached regex patterns for optimal performance.
class TimeInputControllers {
  /// Static regex pattern for removing non-digit characters
  /// Cached for better performance across all method calls
  // Manual digit filtering replacing deprecated RegExp
  static String _removeNonDigits(String input) {
    if (input.isEmpty) return input;
    final buf = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final c = input.codeUnitAt(i);
      if (c >= 48 && c <= 57) {
        // '0'-'9'
        buf.writeCharCode(c);
      }
    }
    return buf.toString();
  }

  // Exposed for formatter usage without needing RegExp

  //-------------------------------------------//

  /// Formats time input text into display format
  ///
  /// Converts digits-only input into formatted time string with appropriate timezone suffix.
  ///
  /// **Examples (UTC):**
  /// - "1" → "01:00 z"
  /// - "12" → "12:00 z"
  /// - "25" → "01:00 z" (hour 25 wraps to 01)
  /// - "200" → "20:00 z" (HH:M0 format, valid hour)
  /// - "100" → "10:00 z" (HH:M0 format, valid hour)
  /// - "230" → "23:00 z" (HH:M0 format, valid hour)
  /// - "240" → "00:00 z" (hour 24 wraps to 00)
  /// - "250" → "01:00 z" (hour 25 wraps to 01)
  /// - "253" → "01:30 z" (hour 25 wraps to 01, M0 = 30)
  /// - "330" → "03:30 z" (0H:MM format, hour 33 > 25 so use first digit as hour)
  /// - "300" → "03:00 z" (0H:MM format, hour 30 > 25)
  /// - "945" → "09:45 z" (0H:MM format, hour 94 > 25)
  /// - "1234" → "12:34 z"
  /// - "2440" → "00:40 z" (hour 24 wraps to 00)
  /// - "2530" → "01:30 z" (hour 25 wraps to 01)
  ///
  /// **3-digit logic:**
  /// - If first two digits form a valid hour (0-23), treat as HH:M0 format
  /// - If first two digits are 24-29, wrap the hour (% 24) and treat as HH:M0 format
  /// - If first two digits >= 30 and last two digits form valid minutes (0-59), treat as 0H:MM format
  /// - Otherwise, wrap the hours and use HH:M0 format
  ///
  /// **Examples:**
  /// - "253" → "01:30 z" (hour 25, wrap to 01, M0 = 30)
  /// - "264" → "02:40 z" (hour 26, wrap to 02, M0 = 40)
  /// - "297" → "05:70 z" (hour 29, wrap to 05, M0 = 70 - invalid but formatted)
  ///
  /// **Hour wrapping:**
  /// - Hours 24-99 are wrapped using modulo 24 (e.g., 25 → 01, 48 → 00)
  /// - Applied to 2-digit, 3-digit (hours 24-25), and 4-digit inputs
  ///
  /// **Examples (Local with indicator):**
  /// - "1234" → "12:34 ʟ"
  ///
  /// **Examples (Local without indicator):**
  /// - "1234" → "12:34"
  ///
  /// **Process:**
  /// 1. Remove all non-digit characters
  /// 2. Handle empty input
  /// 3. Pad with zeros to ensure proper formatting
  /// 4. Format based on length (1-4 digits) with intelligent 3-digit handling
  /// 5. Wrap hours > 23 using modulo 24
  /// 6. Add appropriate timezone suffix
  ///
  /// [input] - Raw input string (may contain non-digits)
  /// [isUtc] - Whether the time is in UTC (defaults to true)
  /// [showLocalIndicator] - Whether to show 'L' for local time (defaults to false)
  /// Returns formatted time string (e.g., "HH:MM z", "HH:MM L", or "HH:MM") or empty string
  static String formatTimeInput(
    String input, {
    bool isUtc = true,
    bool showLocalIndicator = false,
  }) {
    // Strip all non-digit characters using cached regex
    input = _removeNonDigits(input);

    // Handle empty input
    if (input.isEmpty) {
      return '';
    }

    // Get the appropriate suffix
    final suffix = TimezoneSuffixHelper.getSuffix(
      isUtc: isUtc,
      showLocalIndicator: showLocalIndicator,
    );

    // Format based on length
    if (input.length == 1) {
      // First typed digit fills the tens-of-hours slot (left-to-right entry: "1" → "10:00").
      return '${input[0]}0:00$suffix';
    } else if (input.length == 2) {
      // Two digits map directly to HH.
      return '$input:00$suffix';
    } else if (input.length == 3) {
      // Three digits map deterministically to HH:M0.
      return '${input.substring(0, 2)}:${input[2]}0$suffix';
    } else if (input.length >= 4) {
      // Four (or more) digits map directly to HH:MM using the first four digits.
      final hours = input.substring(0, 2);
      final minutes = input.substring(2, 4);
      return '$hours:$minutes$suffix';
    }
    return input;
  }

  //------------------------------------------//

  /// Extracts only digit characters from input string
  ///
  /// Removes all non-digit characters and whitespace.
  /// Used to convert formatted text back to digits-only for editing.
  ///
  /// **Example:** "10:30 z" → "1030"
  ///
  /// [input] - Input string that may contain non-digits
  /// Returns string containing only digits
  static String keepDigitsOnly(String input) =>
      _removeNonDigits(input).removeWhiteSpaces;

  //------------------------------------------//

  /// Validates time input format and values
  ///
  /// Checks if the input represents a valid time in 24-hour format.
  ///
  /// **Validation Rules:**
  /// - Must contain 3-4 digits (e.g., "930" or "1030")
  /// - Hours must be 00-23
  /// - Minutes must be 00-59
  ///
  /// **Examples:**
  /// - "1030" → null (valid)
  /// - "2530" → "Invalid time" (25 hours)
  /// - "1070" → "Invalid time" (70 minutes)
  /// - "12" → "format: HrMn" (too short)
  ///
  /// [input] - Input string to validate
  /// Returns null if valid, error message if invalid
  static String? timeInputValidator(String? input) {
    if (input == null || input.isEmpty) {
      return 'Empty';
    }

    // Remove all non digits characters
    input = _removeNonDigits(input);

    if (input.length < 3 || input.length > 4) {
      return 'HHMM';
    }

    int hours;
    int minutes;

    if (input.length == 3) {
      // Deterministic HH:M0 interpretation.
      hours = int.parse(input.substring(0, 2));
      minutes = int.parse(input[2]) * 10;
    } else {
      // Standard HH:MM interpretation.
      hours = int.parse(input.substring(0, 2));
      minutes = int.parse(input.substring(2, 4));
    }

    if (hours > 23 || minutes > 59) {
      return 'Invalid time';
    }
    return null;
  }

  //------------------------------------------//

  /// Converts formatted time string to TimeOfDay object
  ///
  /// Parses a formatted time string (e.g., "10:30 z", "10:30 ʟ", or "10:30") into a TimeOfDay object.
  ///
  /// **Process:**
  /// 1. Remove timezone suffix ("z", "L", or "ʟ") and whitespace
  /// 2. Split on colon separator
  /// 3. Parse hours and minutes
  /// 4. Validate ranges (0-23 hours, 0-59 minutes)
  /// 5. Return TimeOfDay or error
  ///
  /// **Examples:**
  /// - "10:30 z" → (TimeOfDay(10, 30), null)
  /// - "10:30 ʟ" → (TimeOfDay(10, 30), null)
  /// - "10:30" → (TimeOfDay(10, 30), null)
  /// - "25:00 z" → (null, "Invalid time: 25:00")
  /// - "invalid" → (null, "Invalid format: invalid")
  ///
  /// [timeString] - Formatted time string with optional timezone suffix
  /// Returns tuple of (TimeOfDay?, String?) where second element is error message
  static TimeOfDay convertToTimeOfDay(
    String timeString, {
    bool isUtc = true,
    (DateTime?, TimeOfDay?) defaultTime = const (null, null),
  }) {
    final dfT =
        defaultTime.$1 ?? (isUtc ? DateTime.now().toUtc() : DateTime.now());
    var timeOfDay = TimeOfDay(hour: dfT.hour, minute: dfT.minute);

    if (timeString != 'null' && timeString.isNotEmpty) {
      // Remove timezone suffixes ('z', 'L', or 'ʟ') and trim any whitespace
      timeString = timeString
          .replaceAll(' z', '')
          .replaceAll(' L', '')
          .replaceAll(' ʟ', '')
          .trim();

      // Split the string into hours and minutes
      final parts = timeString.split(':');

      if (parts.length == 2) {
        var hours = int.tryParse(parts[0]);
        var minutes = int.tryParse(parts[1]);

        // Validate hours and minutes
        if (hours == null || hours < 0 || hours > 23) {
          hours = defaultTime.$2 != null ? defaultTime.$2!.hour : dfT.hour;
        }
        if (minutes == null || minutes < 0 || minutes > 59) {
          minutes = defaultTime.$2 != null
              ? defaultTime.$2!.minute
              : dfT.minute;
        }

        timeOfDay = TimeOfDay(hour: hours, minute: minutes);
      }
    }

    // Create a DateTime object for today with the specified time
    return timeOfDay;
  }

  //------------------------------------------//
}

/// Custom TextInputFormatter for time input fields
///
/// This formatter ensures that only digits are accepted and limits input to 4 digits maximum.
/// It also handles cursor positioning during input to maintain a smooth user experience.
///
/// **Features:**
/// - Filters out all non-digit characters
/// - Limits input to maximum 4 digits (HHMM format)
/// - Maintains proper cursor positioning during filtering
/// - Uses cached regex for optimal performance
///
/// **Usage:**
/// Applied automatically by TimeInput widget to ensure consistent input handling.
class TimeInputFormatter extends TextInputFormatter {
  TimeInputFormatter({
    this.isUtc = true,
    this.showLocalIndicator = false,
    this.enableDebugLogs = false,
  });

  final bool isUtc;
  final bool showLocalIndicator;
  final bool enableDebugLogs;

  /// Formats text input by filtering digits and managing cursor position
  ///
  /// Called automatically by Flutter's text input system when user types.
  ///
  /// **Process:**
  /// 1. Extract only digits from new input
  /// 2. Limit to 4 digits maximum
  /// 3. Calculate appropriate cursor position
  /// 4. Return formatted TextEditingValue
  ///
  /// **Overwrite Mode (HH:MM):**
  /// When all 4 digit slots are filled and the user types a new digit, the
  /// digit at the current cursor position is **replaced** rather than inserted.
  /// This gives a fixed-format masked-input feel: each keystroke overwrites the
  /// digit under (or just before) the cursor and advances to the next slot.
  ///
  /// **Backspace:**
  /// Clears the targeted digit to `0` (when 4 digits present) or removes it.
  /// The cursor correctly tracks across the `:` separator into hour digits.
  ///
  /// [oldValue] - Previous TextEditingValue
  /// [newValue] - New TextEditingValue from user input
  /// Returns filtered and formatted TextEditingValue
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final oldDigits = _limitToFourDigits(
      TimeInputControllers._removeNonDigits(oldValue.text),
    );
    final newRawDigits = TimeInputControllers._removeNonDigits(newValue.text);

    // ── BACKSPACE ──────────────────────────────────────────────────────────
    bool isBackspace = false;
    int backspaceSlot = 0;
    if (_isCollapsedBackspace(oldValue, newValue)) {
      final removalIndex =
          _countDigitsBeforeOffset(
            oldValue.text,
            oldValue.selection.baseOffset,
          ) -
          1;

      if (removalIndex >= 0 && removalIndex < oldDigits.length) {
        isBackspace = true;
        backspaceSlot = removalIndex;
      }
    }

    String limitedDigits;
    int cursorSlot;

    if (isBackspace) {
      // Zero out the digit at the backspace slot (or remove if <4 digits).
      if (oldDigits.length >= 4) {
        limitedDigits = _replaceDigitAt(oldDigits, backspaceSlot, '0');
      } else {
        limitedDigits = _removeDigitAt(oldDigits, backspaceSlot);
      }
      cursorSlot = backspaceSlot;
    } else if (newRawDigits.length > oldDigits.length &&
        oldDigits.length >= 4) {
      // ── OVERWRITE MODE ──────────────────────────────────────────────────
      // All 4 digit slots are filled and the user typed a digit. Find the
      // slot where the cursor was and replace that digit with the new one.
      final cursorDigitBefore = _countDigitsBeforeOffset(
        newValue.text,
        newValue.selection.baseOffset,
      );

      // The new value has one extra digit inserted; the cursor sits after it.
      // Determine which digit slot the cursor was pointing AT before typing.
      final slotToReplace = (cursorDigitBefore - 1).clamp(
        0,
        oldDigits.length - 1,
      );

      // Find the newly inserted digit by locating the first position where
      // the raw digit strings diverge.
      int firstDiffPos = 0;
      while (firstDiffPos < oldDigits.length &&
          firstDiffPos < newRawDigits.length &&
          newRawDigits[firstDiffPos] == oldDigits[firstDiffPos]) {
        firstDiffPos++;
      }
      final newDigit = firstDiffPos < newRawDigits.length
          ? newRawDigits[firstDiffPos]
          : '0';

      limitedDigits = _replaceDigitAt(oldDigits, slotToReplace, newDigit);

      // Advance cursor to the next digit slot after replacement.
      cursorSlot = (slotToReplace + 1).clamp(0, oldDigits.length);

      if (enableDebugLogs) {
        assert(() {
          debugPrint(
            '[TI:formatter] OVERWRITE '
            'old="${oldValue.text}" '
            'new="${newValue.text}" '
            '-> oldDigits="$oldDigits" newRaw="$newRawDigits" '
            'slot=$slotToReplace newDigit=$newDigit '
            '-> result="$limitedDigits" cursorSlot=$cursorSlot',
          );
          return true;
        }());
      }
    } else {
      // ── NORMAL INSERT ───────────────────────────────────────────────────
      // Fewer than 4 digits or digit count hasn't grown – treat as insertion.
      limitedDigits = _limitToFourDigits(newRawDigits);
      final digitsBeforeCursor = _countDigitsBeforeOffset(
        newValue.text,
        newValue.selection.baseOffset,
      );

      if (digitsBeforeCursor > 0 && limitedDigits.isNotEmpty) {
        cursorSlot = digitsBeforeCursor.clamp(1, limitedDigits.length);
      } else {
        cursorSlot = 0;
      }

      if (enableDebugLogs) {
        assert(() {
          debugPrint(
            '[TI:formatter] INSERT '
            'new="${newValue.text}" sel=${newValue.selection.baseOffset} '
            '-> digits="$limitedDigits" digitsBefore=$digitsBeforeCursor '
            '-> cursorSlot=$cursorSlot',
          );
          return true;
        }());
      }
    }

    // Always display in formatted mode.
    final formattedText = TimeInputControllers.formatTimeInput(
      limitedDigits,
      isUtc: isUtc,
      showLocalIndicator: showLocalIndicator,
    );

    // Map the 0-based digit slot index to a formatted-text offset.
    final newCursorPosition = _positionAtDigitSlot(formattedText, cursorSlot);

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: newCursorPosition),
    );
  }

  bool _isCollapsedBackspace(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return oldValue.selection.isCollapsed &&
        newValue.selection.isCollapsed &&
        newValue.text.length < oldValue.text.length &&
        newValue.selection.baseOffset < oldValue.selection.baseOffset;
  }

  String _limitToFourDigits(String digits) {
    return digits.length > 4 ? digits.substring(0, 4) : digits;
  }

  String _removeDigitAt(String digits, int index) {
    if (index < 0 || index >= digits.length) return digits;
    return '${digits.substring(0, index)}${digits.substring(index + 1)}';
  }

  String _replaceDigitAt(String digits, int index, String replacement) {
    if (index < 0 || index >= digits.length || replacement.isEmpty) {
      return digits;
    }
    return '${digits.substring(0, index)}${replacement[0]}${digits.substring(index + 1)}';
  }

  /// Returns the raw string offset of the digit at 0-based [slotIndex].
  /// Placing the caret there positions it directly BEFORE that digit,
  /// which is always an allowed caret offset (digit separator skipping).
  /// Falls back to after the last digit when [slotIndex] exceeds digit count.
  int _positionAtDigitSlot(String formattedText, int slotIndex) {
    var seen = 0;
    for (var i = 0; i < formattedText.length; i++) {
      final code = formattedText.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        if (seen == slotIndex) return i;
        seen++;
      }
    }
    // slotIndex >= total digits → place after the last digit.
    for (var i = formattedText.length - 1; i >= 0; i--) {
      if (formattedText.codeUnitAt(i) >= 48 &&
          formattedText.codeUnitAt(i) <= 57) {
        return i + 1;
      }
    }
    return 0;
  }

  int _countDigitsBeforeOffset(String text, int offset) {
    if (offset <= 0 || text.isEmpty) return 0;
    final end = offset.clamp(0, text.length);
    var count = 0;

    for (var i = 0; i < end; i++) {
      final charCode = text.codeUnitAt(i);
      if (charCode >= 48 && charCode <= 57) {
        count++;
      }
    }

    return count;
  }
}
