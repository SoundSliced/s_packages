import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class STimeExampleScreen extends StatefulWidget {
  const STimeExampleScreen({super.key});

  @override
  State<STimeExampleScreen> createState() => _STimeExampleScreenState();
}

class _STimeExampleScreenState extends State<STimeExampleScreen> {
  TimeOfDay? _spinnerTime = const TimeOfDay(hour: 10, minute: 30);
  TimeOfDay? _textFieldTime = const TimeOfDay(hour: 9, minute: 15);
  TimeOfDay? _advancedInputTime = const TimeOfDay(hour: 14, minute: 45);
  bool _is24HourFormat = false;
  bool _applyDiscardedValues = true;
  bool _useUtcInput = true;
  bool _showLocalIndicator = true;

  // External FocusNode swap state (verifies safe handoff & no crash on dispose)
  late final RoleFocusNode _focusNodeA = RoleFocusNode('time_input_node_a');
  late final RoleFocusNode _focusNodeB = RoleFocusNode('time_input_node_b');
  int _focusMode = 0; // 0 = Node A, 1 = Node B, 2 = Internal (null)
  String _focusStatus = 'Attached: External Node A';

  RoleFocusNode? get _activeFocusNode => switch (_focusMode) {
        0 => _focusNodeA,
        1 => _focusNodeB,
        _ => null,
      };

  @override
  void dispose() {
    _focusNodeA.dispose();
    _focusNodeB.dispose();
    super.dispose();
  }

  void _cycleFocusNode() {
    setState(() {
      _focusMode = (_focusMode + 1) % 3;
      _focusStatus = switch (_focusMode) {
        0 => 'Attached: External Node A',
        1 => 'Attached: External Node B',
        _ => 'Attached: Internal (null externalFocusNode)',
      };
    });
  }

  String _formatTime(TimeOfDay? time, {required bool is24h}) {
    if (time == null) return 'Not selected';
    final mm = time.minute.toString().padLeft(2, '0');
    if (is24h) {
      final hh = time.hour.toString().padLeft(2, '0');
      return '$hh:$mm (24h)';
    }
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final h12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    return '${h12.toString().padLeft(2, '0')}:$mm $period (12h)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('STime Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'TimeSpinner & TimeInput with live formatted output',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          // Basic TimeSpinner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'TimeSpinner',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('12-Hour'),
                      const SizedBox(width: 8),
                      Switch(
                        value: _is24HourFormat,
                        onChanged: (value) {
                          setState(() => _is24HourFormat = value);
                        },
                      ),
                      const SizedBox(width: 8),
                      const Text('24-Hour'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TimeSpinner(
                    initTime: _spinnerTime,
                    is24HourFormat: _is24HourFormat,
                    spinnerBgColor: const Color(0xFFF5F5F5),
                    selectedTextStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                    nonSelectedTextStyle: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFFBDBDBD),
                    ),
                    onChangedSelectedTime: (time) {
                      setState(() => _spinnerTime = time);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildResultDisplay(
                    'Spinner Output',
                    _formatTime(_spinnerTime, is24h: _is24HourFormat),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Basic TimeInput
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'TimeInput',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Type digits like "1030" and press Enter or unfocus',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 170,
                    child: TimeInput(
                      title: 'Start Time',
                      time: _textFieldTime?.toDateTime(DateTime.now().toUtc()),
                      onChanged: (time) {
                        if (time != null) {
                          setState(() => _textFieldTime = time);
                        }
                      },
                      onSubmitted: (time) {
                        setState(() => _textFieldTime = time);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildResultDisplay(
                    'Live Output',
                    _formatTime(_textFieldTime, is24h: true),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'External FocusNode swap, discardedValues & timezone indicators',
            color: Colors.teal,
          ),
          const SizedBox(height: 12),

          // Discarded values in TimeSpinner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'TimeSpinner with discardedValues',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _applyDiscardedValues
                        ? 'Discarding hours [0, 1, 2, 13, 14] & mins [0, 15, 30, 45]'
                        : 'All hours and minutes enabled',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text(
                        'Apply discardedHrValues & discardedMinValues'),
                    value: _applyDiscardedValues,
                    onChanged: (value) {
                      setState(() => _applyDiscardedValues = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  TimeSpinner(
                    initTime: _spinnerTime,
                    is24HourFormat: _is24HourFormat,
                    discardedHrValues: _applyDiscardedValues
                        ? const [0, 1, 2, 13, 14]
                        : const [],
                    discardedMinValues: _applyDiscardedValues
                        ? const [0, 15, 30, 45]
                        : const [],
                    spinnerBgColor: Colors.teal.shade50,
                    selectedTextStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                    nonSelectedTextStyle: TextStyle(
                      fontSize: 16,
                      color: Colors.teal.shade200,
                    ),
                    onChangedSelectedTime: (time) {
                      setState(() => _spinnerTime = time);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // External FocusNode swap + timezone options
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'External FocusNode Swap & Timezone Options',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _focusStatus,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: SizedBox(
                      width: 180,
                      child: TimeInput(
                        title: 'End Time',
                        time: _advancedInputTime?.toDateTime(
                          _useUtcInput
                              ? DateTime.now().toUtc()
                              : DateTime.now(),
                          isUtc: _useUtcInput,
                        ),
                        isUtc: _useUtcInput,
                        showLocalIndicator: _showLocalIndicator,
                        showClearButton: true,
                        externalFocusNode: _activeFocusNode,
                        colorPerTitle: const {'End Time': Colors.teal},
                        inputFontSize: 18,
                        borderRadius: 14,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 14,
                        ),
                        onChanged: (time) {
                          if (time != null) {
                            setState(() => _advancedInputTime = time);
                          }
                        },
                        onSubmitted: (time) {
                          setState(() => _advancedInputTime = time);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _cycleFocusNode,
                        icon: const Icon(Icons.swap_horiz, size: 18),
                        label: const Text('Swap FocusNode'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _activeFocusNode == null
                            ? null
                            : () => _activeFocusNode!.requestFocus(),
                        icon: const Icon(Icons.center_focus_strong, size: 18),
                        label: const Text('Focus Active Node'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('isUtc (shows "z" suffix)'),
                    value: _useUtcInput,
                    onChanged: (v) => setState(() => _useUtcInput = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('showLocalIndicator ("ʟ" when local)'),
                    value: _showLocalIndicator,
                    onChanged: _useUtcInput
                        ? null
                        : (v) => setState(() => _showLocalIndicator = v),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: _buildResultDisplay(
                      'Advanced Output',
                      '${_formatTime(_advancedInputTime, is24h: true)} • ${_useUtcInput ? 'UTC' : 'Local'}',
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

  Widget _buildResultDisplay(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.blue.shade700,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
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
