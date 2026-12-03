import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';
import 'package:s_packages/soundsliced_dart_extensions/soundsliced_dart_extensions.dart'
    show TimeOfDayExtension;

class SoundslicedDartExtensionsExampleScreen extends StatefulWidget {
  const SoundslicedDartExtensionsExampleScreen({super.key});

  @override
  State<SoundslicedDartExtensionsExampleScreen> createState() =>
      _SoundslicedDartExtensionsExampleScreenState();
}

class _SoundslicedDartExtensionsExampleScreenState
    extends State<SoundslicedDartExtensionsExampleScreen> {
  final List<int> _numbers = [1, 2, 3, 4, 5, 6, 7];
  final String _basicText = 'hello world. how are you?';

  // Advanced interactive state
  final TextEditingController _diacriticsController = TextEditingController(
    text: 'Crème brûlée, naïve résumé, São Paulo & Łódź',
  );
  bool _atcFormat = true;
  int _chunkSize = 2;
  int _roundIntervalMinutes = 15;
  final TimeOfDay _sampleTime = const TimeOfDay(hour: 14, minute: 38);
  final Offset _pointA = const Offset(3, 4);
  final Offset _pointB = const Offset(6, 8);

  @override
  void dispose() {
    _diacriticsController.dispose();
    super.dispose();
  }

  String _formatTod(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final roundedDateTime = now.toNearestMinute(nearestMinute: 15);
    final roundedTod = _sampleTime.roundDown(
      durationToRoundDown: Duration(minutes: _roundIntervalMinutes),
    );
    final distance = _pointA.distanceTo(_pointB);

    return Scaffold(
      appBar: AppBar(
        title: const Text('soundsliced_dart_extensions Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle:
                'Duration/number shortcuts, string & DateTime helpers, safe lists & EdgeInsets',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          // Duration & number shortcuts
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Number & Duration Shortcuts',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '5.sec = ${5.sec}\n2.min = ${2.min}\n1.hr  = ${1.hr}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Easy read: ${(5.sec + 2.min + 1.hr).convertToEasyReadString()}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Basic String & DateTime
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Basic String & DateTime Extensions',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Original: "$_basicText"',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    'Capitalized: "${_basicText.capitalizeFirstLetterOfEverySentence()}"',
                    style: const TextStyle(fontSize: 13, color: Colors.green),
                  ),
                  Text(
                    'Truncated(15): "${_basicText.truncate(15)}"',
                    style: const TextStyle(fontSize: 13, color: Colors.orange),
                  ),
                  Text(
                    '"true".parseBool() = ${"true".parseBool()} | "false".parseBool() = ${"false".parseBool()}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const Divider(height: 18),
                  Text(
                    'Now: ${now.convertToStringTime(showSeconds: true)} (${now.convertToMonthString()})',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  Text(
                    'toNearestMinute(15): ${roundedDateTime.convertToStringTime(showSeconds: true)}',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Safe List & EdgeInsets
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Safe List Access & EdgeInsets Helpers',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'numbers.safe[2] = ${_numbers.safe[2]}  |  numbers.safe[99] = ${_numbers.safe[99]}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'groupBy: ${_numbers.groupBy((n) => n.isOdd ? 'odd' : 'even')}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Colors.purple,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: 12.leftPad,
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          border: Border.all(color: Colors.blue),
                        ),
                        child: const Text('12.leftPad'),
                      ),
                      Container(
                        padding: (8, 16).leftPad.rightPad,
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          border: Border.all(color: Colors.green),
                        ),
                        child: const Text('(8,16).leftPad.rightPad'),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.1),
                          border: Border.all(color: Colors.purple),
                          borderRadius: 8.topRad,
                        ),
                        child: const Text('8.topRad'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'removeDiacritics, toAtcDateString/getDayName, splitInChunks, convertToListInt, TimeOfDay.roundDown & Offset.distanceTo',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

          // 1. removeDiacritics()
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'String.removeDiacritics()',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _diacriticsController,
                    decoration: const InputDecoration(
                      labelText: 'Accented input',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Result: ${_diacriticsController.text.removeDiacritics()}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. toAtcDateString & getDayName
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'DateTime.toAtcDateString() & getDayName()',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      _atcFormat
                          ? 'atcFormat: true (yyyy/MM/dd)'
                          : 'atcFormat: false (dd/MM/yyyy)',
                    ),
                    value: _atcFormat,
                    onChanged: (v) => setState(() => _atcFormat = v),
                  ),
                  Text(
                    'toAtcDateString(): ${now.toAtcDateString(atcFormat: _atcFormat)}\n'
                    'With "-" sep:      ${now.toAtcDateString(atcFormat: _atcFormat, separator: "-")}\n'
                    'getDayName():      ${now.getDayName()}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 3. splitInChunks & convertToListInt
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'List.splitInChunks() & String.convertToListInt()',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [1, 2, 3, 4].map((size) {
                      return ChoiceChip(
                        label: Text('Chunk $size'),
                        selected: _chunkSize == size,
                        onSelected: (selected) {
                          if (selected) setState(() => _chunkSize = size);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_numbers.splitInChunks($_chunkSize)\n=> ${_numbers.splitInChunks(_chunkSize)}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const Divider(height: 18),
                  Text(
                    '"[43, 168, 248, 193]".convertToListInt()\n=> ${"[43, 168, 248, 193]".convertToListInt()}\n'
                    '"[]".convertToListInt() => ${"[]".convertToListInt()}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 4. TimeOfDay.roundDown & Offset.distanceTo
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'TimeOfDay.roundDown() & Offset.distanceTo()',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [5, 10, 15, 30].map((mins) {
                      return ChoiceChip(
                        label: Text('${mins}m'),
                        selected: _roundIntervalMinutes == mins,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _roundIntervalMinutes = mins);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'TimeOfDay(${_formatTod(_sampleTime)}).roundDown(${_roundIntervalMinutes}m) => ${_formatTod(roundedTod)}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  const Divider(height: 18),
                  Text(
                    '$_pointA.distanceTo($_pointB) => ${distance.toStringAsFixed(2)}',
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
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
