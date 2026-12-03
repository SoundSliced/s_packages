import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class WeekCalendarExampleScreen extends StatefulWidget {
  const WeekCalendarExampleScreen({super.key});

  @override
  State<WeekCalendarExampleScreen> createState() =>
      _WeekCalendarExampleScreenState();
}

class _WeekCalendarExampleScreenState extends State<WeekCalendarExampleScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _initialDate = DateTime.now();
  WeekCalendarType _calendarType = WeekCalendarType.standard;

  // Advanced state
  bool _isUtc = true;
  bool _useDateBounds = true;
  bool _showEventMarkers = true;
  final List<String> _monthNavLog = [];

  DateTime get _today => _isUtc ? DateTime.now().toUtc() : DateTime.now();

  Set<DateTime> get _eventDates {
    if (!_showEventMarkers) return const {};
    final base = _today;
    return {
      base,
      base.add(const Duration(days: 2)),
      base.add(const Duration(days: 5)),
      base.subtract(const Duration(days: 1)),
      if (_isUtc) DateTime.utc(2025, 1, 31) else DateTime(2025, 1, 31),
      if (_isUtc) DateTime.utc(2025, 2, 28) else DateTime(2025, 2, 28),
    };
  }

  /// Advances or rewinds [date] by [monthDelta] months, clamping the day
  /// to the last valid day of the target month (e.g. Jan 31 -> Feb 28/29).
  DateTime _shiftMonthClamped(DateTime date, int monthDelta) {
    final targetYear = date.year + ((date.month - 1 + monthDelta) ~/ 12);
    final rawMonth = (date.month - 1 + monthDelta) % 12;
    final targetMonth = (rawMonth < 0 ? rawMonth + 12 : rawMonth) + 1;
    final adjustedYear = rawMonth < 0 ? targetYear - 1 : targetYear;
    final lastDayOfTargetMonth = DateTime(adjustedYear, targetMonth + 1, 0).day;
    final clampedDay = date.day.clamp(1, lastDayOfTargetMonth);
    return date.isUtc
        ? DateTime.utc(adjustedYear, targetMonth, clampedDay)
        : DateTime(adjustedYear, targetMonth, clampedDay);
  }

  void _logMonthNav(String label, DateTime nextDate) {
    final ts = DateTime.now().toString().substring(11, 19);
    _monthNavLog.insert(
      0,
      '$ts • $label → ${_formatDate(nextDate)} (${nextDate.isUtc ? 'UTC' : 'Local'})',
    );
    if (_monthNavLog.length > 8) {
      _monthNavLog.removeLast();
    }
  }

  void _jumpToJan31() {
    setState(() {
      _useDateBounds = false;
      _initialDate = _isUtc ? DateTime.utc(2025, 1, 31) : DateTime(2025, 1, 31);
      _selectedDate = _initialDate;
      _logMonthNav('Jump to Jan 31', _initialDate);
    });
  }

  void _advanceMonthClampedDemo() {
    setState(() {
      final before = _initialDate;
      final after = _shiftMonthClamped(before, 1);
      _initialDate = after;
      _selectedDate = after;
      _logMonthNav(
        'Clamp ${_formatDate(before)} +1m',
        after,
      );
    });
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final minBound =
        _useDateBounds ? _today.subtract(const Duration(days: 30)) : null;
    final maxBound =
        _useDateBounds ? _today.add(const Duration(days: 60)) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WeekCalendar Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            context,
            title: 'Basic Uses',
            subtitle: 'Week date picker, visual variants & custom styling',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          // Standard interactive calendar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Interactive Week Calendar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 124,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: WeekCalendar(
                      initialDate: _initialDate,
                      selectedDate: _selectedDate,
                      calendarType: _calendarType,
                      isUtc: _isUtc,
                      minDate: minBound,
                      maxDate: maxBound,
                      eventIndicatorDates: _eventDates,
                      eventIndicatorColor: Colors.red,
                      onDateSelected: (date) {
                        setState(() {
                          _selectedDate = date;
                        });
                      },
                      onNextMonth: () {
                        setState(() {
                          _initialDate = _shiftMonthClamped(_initialDate, 1);
                          _logMonthNav('onNextMonth', _initialDate);
                        });
                      },
                      onPreviousMonth: () {
                        setState(() {
                          _initialDate = _shiftMonthClamped(_initialDate, -1);
                          _logMonthNav('onPreviousMonth', _initialDate);
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selected: ${_formatDate(_selectedDate)} (${_selectedDate.isUtc ? 'UTC' : 'Local'})',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Month anchor: ${_formatDate(_initialDate)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Calendar Type',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: WeekCalendarType.values.map((type) {
                      return ChoiceChip(
                        label: Text(type.name),
                        selected: _calendarType == type,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _calendarType = type);
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Custom styled calendar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Custom Styled Calendar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 124,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.purple.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: WeekCalendar(
                      initialDate: _initialDate,
                      selectedDate: _selectedDate,
                      isUtc: _isUtc,
                      calendarStyle: WeekCalendarStyle(
                        monthHeaderStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                        dayNameStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.deepPurple,
                        ),
                        activeDayColor: Colors.deepPurple,
                        dayIndicatorColor: Colors.purple.shade50,
                        selectedDayTextStyle: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      onDateSelected: (date) {
                        setState(() => _selectedDate = date);
                      },
                      onNextMonth: () {
                        setState(() {
                          _initialDate = _shiftMonthClamped(_initialDate, 1);
                          _logMonthNav('Styled onNextMonth', _initialDate);
                        });
                      },
                      onPreviousMonth: () {
                        setState(() {
                          _initialDate = _shiftMonthClamped(_initialDate, -1);
                          _logMonthNav('Styled onPreviousMonth', _initialDate);
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            context,
            title: 'Advanced Uses',
            subtitle:
                'UTC mode, month-end clamping, event indicators, bounds & nav log',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

          // UTC, Bounds, Event markers controls
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('isUtc: true (UTC Date Mode)'),
                    subtitle: Text(
                      _isUtc
                          ? 'Dates are normalized to UTC'
                          : 'Dates use local timezone',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _isUtc,
                    onChanged: (value) {
                      setState(() {
                        _isUtc = value;
                        _initialDate = value
                            ? DateTime.utc(
                                _initialDate.year,
                                _initialDate.month,
                                _initialDate.day,
                              )
                            : DateTime(
                                _initialDate.year,
                                _initialDate.month,
                                _initialDate.day,
                              );
                        _selectedDate = value
                            ? DateTime.utc(
                                _selectedDate.year,
                                _selectedDate.month,
                                _selectedDate.day,
                              )
                            : DateTime(
                                _selectedDate.year,
                                _selectedDate.month,
                                _selectedDate.day,
                              );
                      });
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title:
                        const Text('Enforce Date Bounds (minDate / maxDate)'),
                    subtitle: Text(
                      _useDateBounds
                          ? '${_formatDate(minBound!)} to ${_formatDate(maxBound!)}'
                          : 'Unbounded (any date selectable)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _useDateBounds,
                    onChanged: (value) {
                      setState(() => _useDateBounds = value);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('Show eventIndicatorDates markers'),
                    subtitle: Text(
                      '${_eventDates.length} marked dates (red dot)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _showEventMarkers,
                    onChanged: (value) {
                      setState(() => _showEventMarkers = value);
                    },
                  ),
                  const Divider(height: 20),
                  const Text(
                    'Month-End Day Clamping Demo',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Jump to Jan 31, then advance +1 month to verify safe clamping to Feb 28 (no overflow into March).',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _jumpToJan31,
                        icon: const Icon(Icons.event, size: 18),
                        label: const Text('Set Jan 31, 2025'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _advanceMonthClampedDemo,
                        icon: const Icon(Icons.fast_forward, size: 18),
                        label: const Text('+1 Month (Clamped)'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            final now = _today;
                            _selectedDate = now;
                            _initialDate = now;
                            _calendarType = WeekCalendarType.standard;
                            _useDateBounds = true;
                            _logMonthNav('Reset to Today', now);
                          });
                        },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // onPreviousMonth / onNextMonth Log
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Month Navigation Log',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _monthNavLog.clear()),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (_monthNavLog.isEmpty)
                    const Text(
                      'Tap the month arrows or clamping buttons to log onPreviousMonth / onNextMonth callbacks.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  else
                    ..._monthNavLog.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          entry,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
