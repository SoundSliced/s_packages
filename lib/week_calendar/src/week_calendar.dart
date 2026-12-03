// ignore: unused_import
import 'dart:developer';

import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:dart_helper_utils/dart_helper_utils.dart';

import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

/// Defines visual variations of the horizontal calendar
enum WeekCalendarType {
  /// Default circular day indicators
  standard,

  /// Outlined containers with border
  outlined,

  /// Simplified text-based display
  minimal,

  /// Material-elevated containers
  elevated,
}

/// Represents days of the week with ISO 8601 numbering (Monday = 1)
enum Weekday {
  /// Sets the first day of the week to monday
  monday(1),

  /// Sets the first day of the week to Tuesday
  tuesday(2),

  /// Sets the first day of the week to Wednesday
  wednesday(3),

  /// Sets the first day of the week to Thursday
  thursday(4),

  /// Sets the first day of the week to Friday
  friday(5),

  /// Sets the first day of the week to Saturday
  saturday(6),

  /// Sets the first day of the week to Sunday
  sunday(7);

  /// Gets the value of the day
  final int value;
  const Weekday(this.value);

  /// Converts DateTime.weekday (1-7) to Weekday enum
  static Weekday fromDateTime(int weekday) {
    return Weekday.values.firstWhere((w) => w.value == weekday);
  }
}

/// Contains all visual styling parameters for the calendar
class WeekCalendarStyle {
  /// Style for month/year header text
  final TextStyle monthHeaderStyle;

  /// Style for weekday abbreviation labels
  final TextStyle dayNameStyle;

  /// Base style for day numbers
  final TextStyle dayNumberStyle;

  /// Style for selected day numbers
  final TextStyle selectedDayTextStyle;

  /// Style for non-selected days in current month
  final TextStyle inactiveDayTextStyle;

  /// Primary color for selected states
  final Color activeDayColor;

  /// Background color for day indicators
  final Color dayIndicatorColor;

  /// Diameter of day indicator circles
  final double dayIndicatorSize;

  /// Custom border for day indicators
  final Border? dayIndicatorBorder;

  /// Shadow effect for elevated variants
  final BoxShadow? dayIndicatorShadow;

  /// Enables particle effects on selection (if implemented)
  final bool showParticles;

  /// Duration for selection animations
  final Duration selectionAnimationDuration;

  /// Curve for selection animations
  final Curve selectionAnimationCurve;

  /// Creates a style configuration for the calendar
  const WeekCalendarStyle({
    this.monthHeaderStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
    this.dayNameStyle = const TextStyle(fontSize: 12),
    this.dayNumberStyle = const TextStyle(fontSize: 16),
    this.activeDayColor = Colors.blueAccent,
    this.dayIndicatorColor = Colors.transparent,
    this.dayIndicatorSize = 28,
    this.dayIndicatorBorder,
    this.dayIndicatorShadow,
    this.selectedDayTextStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
    this.inactiveDayTextStyle = const TextStyle(fontSize: 16),
    this.showParticles = false,
    this.selectionAnimationDuration = const Duration(milliseconds: 300),
    this.selectionAnimationCurve = Curves.easeOutBack,
  });
}

/// A horizontally scrollable weekly calendar widget with multiple visual styles
class WeekCalendar extends StatefulWidget {
  /// Initial displayed month
  final DateTime initialDate;

  /// Currently selected date
  final DateTime selectedDate;

  /// Callback when user selects a date
  final ValueChanged<DateTime> onDateSelected;

  /// Callback when calendar advances to next month
  final VoidCallback? onNextMonth;

  /// Callback when calendar returns to previous month
  final VoidCallback? onPreviousMonth;

  /// Callback when calendar returns to previous week
  final VoidCallback? onPreviousWeek;

  /// Callback when calendar advances to next week
  final VoidCallback? onNextWeek;

  /// Visual variant of the calendar
  final WeekCalendarType calendarType;

  /// Complete styling configuration
  final WeekCalendarStyle calendarStyle;

  /// Custom duration for month transition animations
  final Duration? animationDuration;

  /// Custom curve for month transition animations
  final Curve? animationCurve;

  /// Toggles month header visibility
  final bool showMonthHeader;

  /// Custom icon for previous month navigation
  final IconData? previousMonthIcon;

  /// Custom icon for next month navigation
  final IconData? nextMonthIcon;

  /// Color for navigation icons
  final Color? iconColor;

  /// Override default week starting day
  final Weekday? startingDay;

  /// Global toggle for all animations
  final bool enableAnimations;

  /// Callback when the header date is tapped
  final Function(Offset widgetPosition)? onHeaderDateTapped;

  /// Callback when the header today's date is tapped
  final Function(Offset widgetPosition)? onHeaderTodayDate;

  /// Indicates if the calendar is in UTC mode
  final bool isUtc;

  /// Toggles the display of the calendar popup on header tap
  final bool showCalendarPopupOnHeaderTap;

  /// Earliest selectable date. Days before this are disabled.
  final DateTime? minDate;

  /// Latest selectable date. Days after this are disabled.
  final DateTime? maxDate;

  /// Set of dates that should display an event indicator dot.
  final Set<DateTime>? eventIndicatorDates;

  /// Color of the event indicator dot. Defaults to the theme's primary color.
  final Color? eventIndicatorColor;

  /// Default constructor for standard calendar
  const WeekCalendar({
    super.key,
    required this.initialDate,
    required this.selectedDate,
    required this.onDateSelected,
    this.onNextMonth,
    this.onPreviousMonth,
    this.onPreviousWeek,
    this.onNextWeek,
    this.calendarType = WeekCalendarType.standard,
    this.calendarStyle = const WeekCalendarStyle(),
    this.animationDuration,
    this.animationCurve,
    this.showMonthHeader = true,
    this.previousMonthIcon = Icons.chevron_left,
    this.nextMonthIcon = Icons.chevron_right,
    this.iconColor,
    this.startingDay,
    this.enableAnimations = true,
    this.onHeaderDateTapped,
    this.onHeaderTodayDate,
    this.isUtc = true,
    this.showCalendarPopupOnHeaderTap = true,
    this.minDate,
    this.maxDate,
    this.eventIndicatorDates,
    this.eventIndicatorColor,
  });

  /// Preconfigured constructor for outlined variant
  const WeekCalendar.outlined({
    super.key,
    required this.initialDate,
    required this.selectedDate,
    required this.onDateSelected,
    this.onNextMonth,
    this.onPreviousMonth,
    this.onPreviousWeek,
    this.onNextWeek,
    this.calendarStyle = const WeekCalendarStyle(),
    this.animationDuration,
    this.animationCurve,
    this.showMonthHeader = true,
    this.previousMonthIcon = Icons.chevron_left,
    this.nextMonthIcon = Icons.chevron_right,
    this.iconColor,
    this.startingDay,
    this.enableAnimations = true,
    this.onHeaderDateTapped,
    this.onHeaderTodayDate,
    this.isUtc = true,
    this.showCalendarPopupOnHeaderTap = true,
    this.minDate,
    this.maxDate,
    this.eventIndicatorDates,
    this.eventIndicatorColor,
  }) : calendarType = WeekCalendarType.outlined;

  /// Preconfigured constructor for minimal variant
  const WeekCalendar.minimal({
    super.key,
    required this.initialDate,
    required this.selectedDate,
    required this.onDateSelected,
    this.onNextMonth,
    this.onPreviousMonth,
    this.onPreviousWeek,
    this.onNextWeek,
    this.calendarStyle = const WeekCalendarStyle(
      dayIndicatorSize: 32,
      monthHeaderStyle: TextStyle(fontSize: 14),
      selectedDayTextStyle: TextStyle(fontWeight: FontWeight.bold),
    ),
    this.animationDuration,
    this.animationCurve,
    this.showMonthHeader = true,
    this.previousMonthIcon = Icons.chevron_left,
    this.nextMonthIcon = Icons.chevron_right,
    this.iconColor,
    this.startingDay,
    this.enableAnimations = true,
    this.onHeaderDateTapped,
    this.onHeaderTodayDate,
    this.isUtc = true,
    this.showCalendarPopupOnHeaderTap = true,
    this.minDate,
    this.maxDate,
    this.eventIndicatorDates,
    this.eventIndicatorColor,
  }) : calendarType = WeekCalendarType.minimal;

  /// Clock used for the current day; overridable for deterministic widget tests.
  @visibleForTesting
  @protected
  DateTime get currentDateTime => DateTime.now();

  @override
  State<WeekCalendar> createState() => _WeekCalendarState();
}

/// State class for calendar widget handling layout and interactions
class _WeekCalendarState extends State<WeekCalendar> {
  static final DateFormat _weekdayFormat = DateFormat('E');
  static final DateFormat _headerWeekdayFormat = DateFormat('E  ');
  static final DateFormat _minimalSameMonthFormat = DateFormat('d MMM y');
  static final DateFormat _minimalOtherMonthFormat = DateFormat(' MMM y');
  static final DateFormat _standardSameMonthFormat = DateFormat('dd MMMM y');
  static final DateFormat _standardOtherMonthFormat = DateFormat(' MMMM y');

  late PageController _pageController;
  late List<List<DateTime>> _weeks;
  late DateTime _headerDate;
  Set<(int, int, int)> _normalizedEventDates = const <(int, int, int)>{};

  void _rebuildEventDates() {
    final dates = widget.eventIndicatorDates;
    if (dates == null || dates.isEmpty) {
      _normalizedEventDates = const <(int, int, int)>{};
      return;
    }
    _normalizedEventDates = {for (final d in dates) (d.year, d.month, d.day)};
  }

  DateTime _headerDisplayDate() {
    final lastDayOfMonth = _calendarDate(
      _headerDate.year,
      _headerDate.month + 1,
      0,
    ).day;
    final clampedDay = widget.selectedDate.day.clamp(1, lastDayOfMonth);
    return _calendarDate(_headerDate.year, _headerDate.month, clampedDay);
  }

  DateTime _calendarDate(int year, int month, [int day = 1]) => widget.isUtc
      ? DateTime.utc(year, month, day)
      : DateTime(year, month, day);

  DateTime _today() {
    final now = widget.isUtc
        ? widget.currentDateTime.toUtc()
        : widget.currentDateTime;
    return _calendarDate(now.year, now.month, now.day);
  }

  /// Generates week lists based on current month and starting day
  List<List<DateTime>> _generateWeeks(DateTime date) {
    final firstDayOfMonth = _calendarDate(date.year, date.month);
    final lastDayOfMonth = _calendarDate(date.year, date.month + 1, 0);

    if (widget.startingDay != null) {
      // Custom week start logic. Days are built by calendar date, not by
      // adding Durations: in local mode a 24-hour step across a daylight
      // saving change lands an hour off midnight (e.g. 25 Oct 23:00 instead
      // of 26 Oct 00:00), which shifts the cell's date.
      int daysToSubtract =
          (firstDayOfMonth.weekday - widget.startingDay!.value) % 7;

      int daysToAdd =
          (widget.startingDay!.value + 6 - lastDayOfMonth.weekday) % 7;

      final totalDays = daysToSubtract + lastDayOfMonth.day + daysToAdd;
      final numberOfWeeks = (totalDays / 7).ceil();

      return List.generate(numberOfWeeks, (weekIndex) {
        return List.generate(7, (dayIndex) {
          return _calendarDate(
            date.year,
            date.month,
            1 - daysToSubtract + (weekIndex * 7) + dayIndex,
          );
        });
      });
    } else {
      // Default month week generation
      final int totalDays = lastDayOfMonth.day;
      final int numberOfWeeks = (totalDays + 6) ~/ 7;
      List<List<DateTime>> weeks = [];

      for (int weekIndex = 0; weekIndex < numberOfWeeks; weekIndex++) {
        List<DateTime> week = [];
        for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
          final dayNumber = (weekIndex * 7) + dayOffset + 1;
          if (dayNumber > totalDays) break;
          week.add(_calendarDate(date.year, date.month, dayNumber));
        }
        weeks.add(week);
      }
      return weeks;
    }
  }

  /// Finds the week index containing a specific date
  int _findWeekIndex(List<List<DateTime>> weeks, DateTime date) {
    for (int i = 0; i < weeks.length; i++) {
      if (weeks[i].any((day) => _isSameDay(day, date))) return i;
    }
    return 0;
  }

  /// Date comparison helper
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void initState() {
    super.initState();
    _headerDate = _calendarDate(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _rebuildEventDates();
    _weeks = _generateWeeks(_headerDate);
    _pageController = PageController(
      initialPage: _findWeekIndex(_weeks, widget.selectedDate),
      viewportFraction: 1,
    );
  }

  @override
  void didUpdateWidget(WeekCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.eventIndicatorDates, widget.eventIndicatorDates)) {
      _rebuildEventDates();
    }

    final bool isUtcChanged = oldWidget.isUtc != widget.isUtc;
    final bool startingDayChanged = oldWidget.startingDay != widget.startingDay;
    final bool selectedDateChanged =
        oldWidget.selectedDate != widget.selectedDate;
    final bool initialDateChanged = oldWidget.initialDate != widget.initialDate;

    if (isUtcChanged) {
      _headerDate = _calendarDate(
        _headerDate.year,
        _headerDate.month,
        _headerDate.day,
      );
    }

    if (selectedDateChanged) {
      final selectedMonth = _calendarDate(
        widget.selectedDate.year,
        widget.selectedDate.month,
      );
      final currentMonth = _calendarDate(_headerDate.year, _headerDate.month);
      if (selectedMonth != currentMonth) {
        _headerDate = selectedMonth;
      }
    } else if (initialDateChanged) {
      _headerDate = _calendarDate(
        widget.initialDate.year,
        widget.initialDate.month,
        widget.initialDate.day,
      );
    }

    if (isUtcChanged ||
        startingDayChanged ||
        selectedDateChanged ||
        initialDateChanged) {
      _weeks = _generateWeeks(_headerDate);
      final targetDate = selectedDateChanged
          ? widget.selectedDate
          : (initialDateChanged ? widget.initialDate : widget.selectedDate);
      final newPage = _findWeekIndex(_weeks, targetDate);
      if (_pageController.hasClients) {
        _pageController.jumpToPage(newPage);
      }
    }
  }

  /// Builds individual day indicator based on current style
  Widget _buildDayIndicator(DateTime day, bool isSelected) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMinimal = widget.calendarType == WeekCalendarType.minimal;
    final isDisabled = day.isAfter(_today()) || _isDayDisabled(day);
    final textStyle = isSelected
        ? widget.calendarStyle.selectedDayTextStyle
        : widget.calendarStyle.inactiveDayTextStyle;
    final selectedFg =
        ThemeData.estimateBrightnessForColor(
              widget.calendarStyle.activeDayColor,
            ) ==
            Brightness.dark
        ? Colors.white
        : const Color(0xFF0F172A);
    final baseInactiveFg = textStyle.color ?? colorScheme.onSurface;
    final inactiveFg = isDisabled
        ? baseInactiveFg.withValues(alpha: 0.35)
        : baseInactiveFg;

    Widget content = Text(
      day.day.toString(),
      style: isMinimal
          ? textStyle.copyWith(
              color: isSelected
                  ? widget.calendarStyle.activeDayColor
                  : inactiveFg,
              fontWeight: isSelected ? FontWeight.bold : null,
              fontSize: isSelected ? 16 : 10,
            )
          : textStyle.copyWith(
              color: isSelected ? selectedFg : inactiveFg,
              fontWeight: isSelected ? FontWeight.bold : null,
              fontSize: isSelected ? 15 : 12,
            ),
    );

    if (isMinimal) {
      return AnimatedContainer(
        duration: widget.calendarStyle.selectionAnimationDuration,
        decoration: BoxDecoration(
          border: isSelected
              ? Border(
                  bottom: BorderSide(
                    color: widget.calendarStyle.activeDayColor,
                    width: 2,
                  ),
                )
              : null,
        ),
        child: content,
      );
    }

    switch (widget.calendarType) {
      case WeekCalendarType.outlined:
        if (widget.calendarStyle.dayIndicatorBorder != null) {
          return AnimatedContainer(
            duration: widget.calendarStyle.selectionAnimationDuration,
            curve: widget.calendarStyle.selectionAnimationCurve,
            width: widget.calendarStyle.dayIndicatorSize,
            height: widget.calendarStyle.dayIndicatorSize,
            decoration: BoxDecoration(
              color: isSelected
                  ? widget.calendarStyle.activeDayColor
                  : Colors.transparent,
              border: widget.calendarStyle.dayIndicatorBorder,
              boxShadow: widget.calendarStyle.dayIndicatorShadow != null
                  ? [widget.calendarStyle.dayIndicatorShadow!]
                  : null,
            ),
            child: Center(child: content),
          );
        }
        return AnimatedContainer(
          duration: widget.calendarStyle.selectionAnimationDuration,
          curve: widget.calendarStyle.selectionAnimationCurve,
          width: widget.calendarStyle.dayIndicatorSize,
          height: widget.calendarStyle.dayIndicatorSize,
          decoration: ShapeDecoration(
            color: isSelected
                ? widget.calendarStyle.activeDayColor
                : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                widget.calendarStyle.dayIndicatorSize,
              ),
              side: BorderSide(
                color: isSelected
                    ? widget.calendarStyle.activeDayColor
                    : colorScheme.outlineVariant,
                width: 1.5,
              ),
            ),
            shadows: widget.calendarStyle.dayIndicatorShadow != null
                ? [widget.calendarStyle.dayIndicatorShadow!]
                : null,
          ),
          child: Center(child: content),
        );

      case WeekCalendarType.elevated:
        return Material(
          elevation: isSelected ? 8 : 1,
          borderRadius: BorderRadius.circular(
            widget.calendarStyle.dayIndicatorSize,
          ),
          child: AnimatedContainer(
            duration: widget.calendarStyle.selectionAnimationDuration,
            curve: widget.calendarStyle.selectionAnimationCurve,
            width: widget.calendarStyle.dayIndicatorSize,
            height: widget.calendarStyle.dayIndicatorSize,
            decoration: BoxDecoration(
              color: isSelected
                  ? widget.calendarStyle.activeDayColor
                  : colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(
                widget.calendarStyle.dayIndicatorSize,
              ),
            ),
            child: Center(child: content),
          ),
        );

      default:
        return AnimatedContainer(
          duration: widget.calendarStyle.selectionAnimationDuration,
          curve: widget.calendarStyle.selectionAnimationCurve,
          width: widget.calendarStyle.dayIndicatorSize,
          height: widget.calendarStyle.dayIndicatorSize,
          decoration: BoxDecoration(
            color: isSelected
                ? widget.calendarStyle.activeDayColor
                : widget.calendarStyle.dayIndicatorColor,
            shape: BoxShape.circle,
          ),
          child: Center(child: content),
        );
    }
  }

  /// Returns true if the day is outside the min/max date boundaries
  bool _isDayDisabled(DateTime day) {
    if (widget.minDate != null) {
      final min = _calendarDate(
        widget.minDate!.year,
        widget.minDate!.month,
        widget.minDate!.day,
      );
      if (day.isBefore(min)) return true;
    }
    if (widget.maxDate != null) {
      final max = _calendarDate(
        widget.maxDate!.year,
        widget.maxDate!.month,
        widget.maxDate!.day,
      );
      if (day.isAfter(max)) return true;
    }
    return false;
  }

  /// Returns true if the day has an event indicator
  bool _hasEvent(DateTime day) {
    if (_normalizedEventDates.isEmpty) return false;
    return _normalizedEventDates.contains((day.year, day.month, day.day));
  }

  /// Handles date selection logic and month transitions
  /// Shows the header date picker as a Modal dialog so it stacks with other
  /// modoverlay layers. Same picker config and dialog frame as before.
  void _showHeaderDatePicker() {
    final String id =
        'week_calendar_date_picker_${DateTime.now().microsecondsSinceEpoch}';
    List<DateTime?> picked = <DateTime?>[];

    Modal.show(
      context: context,
      id: id,
      modalType: ModalType.dialog,
      isDismissable: true,
      blockBackgroundInteraction: true,
      barrierColor: Colors.black54,
      builder: ([_]) => Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 24.0,
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 325,
          // Same height the calendar_date_picker2 dialog renders with
          // (max(400, 410) when dayMaxWidth is unset).
          height: 410,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CalendarDatePicker2WithActionButtons(
                value: [widget.selectedDate],
                config: CalendarDatePicker2WithActionButtonsConfig(
                  calendarType: CalendarDatePicker2Type.single,
                  selectedDayHighlightColor:
                      widget.calendarStyle.activeDayColor,
                  firstDate: DateTime(2000),
                  lastDate: widget.isUtc ? _today() : DateTime.now(),
                  currentDate: widget.selectedDate,
                ),
                onValueChanged: (values) => picked = values,
                onOkTapped: () {
                  Modal.dismissById(id);
                  if (picked.isNotEmpty && picked.first != null) {
                    _handleDaySelection(picked.first!);
                  }
                },
                onCancelTapped: () => Modal.dismissById(id),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleDaySelection(DateTime day) {
    if (_isDayDisabled(day)) return;
    widget.onDateSelected(day);
    final selectedMonth = _calendarDate(day.year, day.month);
    final previousMonth = _calendarDate(_headerDate.year, _headerDate.month);
    if (selectedMonth != previousMonth) {
      final isPreviousMonth = selectedMonth.isBefore(previousMonth);
      setState(() {
        _headerDate = selectedMonth;
        _weeks = _generateWeeks(_headerDate);
        final newPage = _findWeekIndex(_weeks, day);
        if (widget.enableAnimations) {
          _pageController.animateToPage(
            newPage,
            duration:
                widget.animationDuration ?? const Duration(milliseconds: 300),
            curve: widget.animationCurve ?? Curves.easeInOut,
          );
        } else {
          _pageController.jumpToPage(newPage);
        }
      });
      if (isPreviousMonth) {
        widget.onPreviousMonth?.call();
      } else {
        widget.onNextMonth?.call();
      }
    }
    // AnimatedContainer automatically handles selection animation
  }

  /// Builds the month header with navigation controls
  Widget _buildMonthHeader() {
    final colorScheme = Theme.of(context).colorScheme;
    final isMinimal = widget.calendarType == WeekCalendarType.minimal;
    final navIconColor = widget.iconColor ?? colorScheme.onSurface;
    final headerTextColor =
        widget.calendarStyle.monthHeaderStyle.color ?? colorScheme.onSurface;

    return Padding(
      padding: isMinimal
          ? const EdgeInsets.symmetric(horizontal: 8)
          : const EdgeInsets.symmetric(horizontal: 8),
      child: Box(
        height: isMinimal ? 24 : 36,
        // color: Colors.yellow,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: const Pad(horizontal: 5.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Previous Month Button
                    SInkButton(
                      color: colorScheme.primary,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          widget.previousMonthIcon,
                          color: navIconColor,
                          size: isMinimal ? 20 : 24,
                        ),
                      ),
                      onTap: (pos) {
                        setState(() {
                          _headerDate = _calendarDate(
                            _headerDate.year,
                            _headerDate.month - 1,
                          );
                          _weeks = _generateWeeks(_headerDate);
                          final newPage = _findWeekIndex(_weeks, _headerDate);
                          if (widget.enableAnimations) {
                            _pageController.animateToPage(
                              newPage,
                              duration:
                                  widget.animationDuration ??
                                  const Duration(milliseconds: 300),
                              curve: widget.animationCurve ?? Curves.easeInOut,
                            );
                          } else {
                            _pageController.jumpToPage(newPage);
                          }
                        });
                        widget.onPreviousMonth?.call();
                      },
                    ),

                    // Next Month Button and Today Button
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Date in Text format Header/button
                          SInkButton(
                            color: colorScheme.primary,
                            onTap: (pos) async {
                              widget.onHeaderDateTapped?.call(pos);

                              if (widget.showCalendarPopupOnHeaderTap) {
                                _showHeaderDatePicker();
                              }
                            },
                            child: Padding(
                              padding: const Pad(horizontal: 8.0),
                              child: Builder(
                                builder: (_) {
                                  final headerDisplayDate =
                                      _headerDisplayDate();
                                  final isSameMonthAndYear =
                                      _headerDate.month ==
                                          widget.selectedDate.month &&
                                      _headerDate.year ==
                                          widget.selectedDate.year;
                                  final monthFormat = isMinimal
                                      ? (isSameMonthAndYear
                                            ? _minimalSameMonthFormat
                                            : _minimalOtherMonthFormat)
                                      : (isSameMonthAndYear
                                            ? _standardSameMonthFormat
                                            : _standardOtherMonthFormat);
                                  return Text.rich(
                                    TextSpan(
                                      children: [
                                        if (!isMinimal)
                                          TextSpan(
                                            text: _headerWeekdayFormat.format(
                                              headerDisplayDate,
                                            ),
                                            style: widget
                                                .calendarStyle
                                                .monthHeaderStyle
                                                .copyWith(
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                          ),
                                        TextSpan(
                                          text: monthFormat.format(
                                            headerDisplayDate,
                                          ),
                                          style: widget
                                              .calendarStyle
                                              .monthHeaderStyle
                                              .copyWith(
                                                color: headerTextColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          // Today Button
                          if (!(widget.isUtc
                                  ? _isSameDay(widget.selectedDate, _today())
                                  : widget.selectedDate.isToday) ||
                              (widget.selectedDate.month != _headerDate.month ||
                                  widget.selectedDate.year != _headerDate.year))
                            SInkButton(
                              color: colorScheme.primary,
                              onTap: (pos) {
                                // Select today's date and navigate to it
                                final today = _today();

                                // Select today's date
                                widget.onDateSelected(today);

                                // Update header date to today's month if different
                                final todayMonth = widget.isUtc
                                    ? DateTime.utc(today.year, today.month)
                                    : DateTime(today.year, today.month);

                                if (todayMonth.month != _headerDate.month ||
                                    todayMonth.year != _headerDate.year) {
                                  setState(() {
                                    _headerDate = todayMonth;
                                    _weeks = _generateWeeks(_headerDate);
                                    final newPage = _findWeekIndex(
                                      _weeks,
                                      today,
                                    );
                                    if (widget.enableAnimations) {
                                      _pageController.animateToPage(
                                        newPage,
                                        duration:
                                            widget.animationDuration ??
                                            const Duration(milliseconds: 300),
                                        curve:
                                            widget.animationCurve ??
                                            Curves.easeInOut,
                                      );
                                    } else {
                                      _pageController.jumpToPage(newPage);
                                    }
                                  });
                                } else {
                                  // Same month, just animate to today's week
                                  final newPage = _findWeekIndex(_weeks, today);
                                  if (widget.enableAnimations) {
                                    _pageController.animateToPage(
                                      newPage,
                                      duration:
                                          widget.animationDuration ??
                                          const Duration(milliseconds: 300),
                                      curve:
                                          widget.animationCurve ??
                                          Curves.easeInOut,
                                    );
                                  } else {
                                    _pageController.jumpToPage(newPage);
                                  }
                                }

                                widget.onHeaderTodayDate?.call(pos);
                              },
                              child: SizedBox(
                                height: 35,
                                //width: 22,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Icon(
                                        TablerIcons.calendarWeek,
                                        color: colorScheme.primary,
                                        size: 14,
                                      ),
                                    ),
                                    Text(
                                      "Today",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Next Month Button
                    SInkButton(
                      color: colorScheme.primary,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          widget.nextMonthIcon,
                          color: navIconColor,
                          size: isMinimal ? 20 : 24,
                        ),
                      ),
                      onTap: (pos) {
                        setState(() {
                          _headerDate = widget.isUtc
                              ? DateTime.utc(
                                  _headerDate.year,
                                  _headerDate.month + 1,
                                )
                              : DateTime(
                                  _headerDate.year,
                                  _headerDate.month + 1,
                                );
                          _weeks = _generateWeeks(_headerDate);
                          final newPage = _findWeekIndex(_weeks, _headerDate);
                          if (widget.enableAnimations) {
                            _pageController.animateToPage(
                              newPage,
                              duration:
                                  widget.animationDuration ??
                                  const Duration(milliseconds: 300),
                              curve: widget.animationCurve ?? Curves.easeInOut,
                            );
                          } else {
                            _pageController.jumpToPage(newPage);
                          }
                        });
                        widget.onNextMonth?.call();
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Prev/Next Month Labels
            if (!isMinimal)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Prev Month",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    "Next Month",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = _today();
    final colorScheme = Theme.of(context).colorScheme;
    final navIconColor = widget.iconColor ?? colorScheme.onSurfaceVariant;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        // Month Header
        if (widget.showMonthHeader) _buildMonthHeader(),

        // the Calendar Days
        SizedBox(
          height: widget.calendarStyle.dayIndicatorSize * 2,
          child: Row(
            children: [
              // previous week button
              SInkButton(
                color: colorScheme.primary,
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Icon(
                    Icons.skip_previous_outlined,
                    color: navIconColor,
                    size: 16,
                  ),
                ),
                onTap: (pos) {
                  setState(() {
                    // Jump to previous week
                    final currentPage = _pageController.page?.round() ?? 0;
                    if (currentPage == 0) {
                      // At start of month, jump to previous month
                      _headerDate = widget.isUtc
                          ? DateTime.utc(
                              _headerDate.year,
                              _headerDate.month - 1,
                            )
                          : DateTime(_headerDate.year, _headerDate.month - 1);
                      _weeks = _generateWeeks(_headerDate);
                      final newPage =
                          _weeks.length - 1; // Last week of previous month
                      if (widget.enableAnimations) {
                        _pageController.animateToPage(
                          newPage,
                          duration:
                              widget.animationDuration ??
                              const Duration(milliseconds: 300),
                          curve: widget.animationCurve ?? Curves.easeInOut,
                        );
                      } else {
                        _pageController.jumpToPage(newPage);
                      }
                      widget.onPreviousMonth?.call();
                    } else {
                      final previousPage = (currentPage - 1).clamp(
                        0,
                        _weeks.length - 1,
                      );
                      if (widget.enableAnimations) {
                        _pageController.animateToPage(
                          previousPage,
                          duration:
                              widget.animationDuration ??
                              const Duration(milliseconds: 300),
                          curve: widget.animationCurve ?? Curves.easeInOut,
                        );
                      } else {
                        _pageController.jumpToPage(previousPage);
                      }
                    }
                  });
                  widget.onPreviousWeek?.call();
                },
              ),

              // the Calendar Days
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _weeks.length,
                  itemBuilder: (context, index) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final dayWidth = constraints.maxWidth / 7;
                        return AnimatedSwitcher(
                          duration:
                              widget.animationDuration ??
                              const Duration(milliseconds: 300),
                          switchInCurve:
                              widget.animationCurve ?? Curves.easeInOut,
                          child: Row(
                            key: ValueKey(_weeks[index]),
                            mainAxisAlignment: MainAxisAlignment.start,
                            children:
                                // Day Indicators
                                _weeks[index].map((day) {
                                  final isSelected = _isSameDay(
                                    day,
                                    widget.selectedDate,
                                  );

                                  return Flexible(
                                    child: SizedBox(
                                      width: dayWidth,
                                      child: SDisabled(
                                        isDisabled:
                                            day.isAfter(today) ||
                                            _isDayDisabled(day),
                                        child: SInkButton(
                                          color: Colors.blueAccent,
                                          onTap: (pos) {
                                            _handleDaySelection(day);
                                          },
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            spacing: 0,
                                            children: [
                                              if (widget.calendarType !=
                                                  WeekCalendarType.minimal)
                                                Text(
                                                  _weekdayFormat
                                                      .format(day)
                                                      .substring(0, 2),
                                                  style: widget
                                                      .calendarStyle
                                                      .dayNameStyle
                                                      .copyWith(
                                                        fontWeight: isSelected
                                                            ? FontWeight.bold
                                                            : null,
                                                        color: isSelected
                                                            ? colorScheme
                                                                  .primary
                                                            : (widget
                                                                      .calendarStyle
                                                                      .dayNameStyle
                                                                      .color ??
                                                                  colorScheme
                                                                      .onSurfaceVariant),
                                                      ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              Flexible(
                                                child: _buildDayIndicator(
                                                  day,
                                                  isSelected,
                                                ),
                                              ),
                                              if (_hasEvent(day))
                                                Container(
                                                  width: 5,
                                                  height: 5,
                                                  margin: const EdgeInsets.only(
                                                    top: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color:
                                                        widget
                                                            .eventIndicatorColor ??
                                                        Theme.of(context)
                                                            .primaryColor,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // next week button
              SInkButton(
                color: colorScheme.primary,
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Icon(
                    Icons.skip_next_outlined,
                    color: navIconColor,
                    size: 16,
                  ),
                ),
                onTap: (pos) {
                  setState(() {
                    // Jump to next week
                    final currentPage = _pageController.page?.round() ?? 0;
                    if (currentPage == _weeks.length - 1) {
                      // At end of month, jump to next month
                      _headerDate = widget.isUtc
                          ? DateTime.utc(
                              _headerDate.year,
                              _headerDate.month + 1,
                            )
                          : DateTime(_headerDate.year, _headerDate.month + 1);
                      _weeks = _generateWeeks(_headerDate);
                      final newPage = 0; // First week of next month
                      if (widget.enableAnimations) {
                        _pageController.animateToPage(
                          newPage,
                          duration:
                              widget.animationDuration ??
                              const Duration(milliseconds: 300),
                          curve: widget.animationCurve ?? Curves.easeInOut,
                        );
                      } else {
                        _pageController.jumpToPage(newPage);
                      }
                      widget.onNextMonth?.call();
                    } else {
                      final nextPage = (currentPage + 1).clamp(
                        0,
                        _weeks.length - 1,
                      );
                      if (widget.enableAnimations) {
                        _pageController.animateToPage(
                          nextPage,
                          duration:
                              widget.animationDuration ??
                              const Duration(milliseconds: 300),
                          curve: widget.animationCurve ?? Curves.easeInOut,
                        );
                      } else {
                        _pageController.jumpToPage(nextPage);
                      }
                    }
                  });
                  widget.onNextWeek?.call();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

//**************************** */
