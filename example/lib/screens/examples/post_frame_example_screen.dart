import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class PostFrameExampleScreen extends StatefulWidget {
  const PostFrameExampleScreen({super.key});

  @override
  State<PostFrameExampleScreen> createState() => _PostFrameExampleScreenState();
}

class _PostFrameExampleScreenState extends State<PostFrameExampleScreen> {
  String _basicMessage = 'Waiting for first frame...';
  int _postFrameCount = 0;
  int _debouncedCount = 0;

  // Advanced: PostFrame.repeat + cancel
  PostFrameRepeater? _repeater;
  int _repeatTicks = 0;
  String _repeatStatus = 'Idle';

  // Advanced: timeout handling & context.postFrame
  String _timeoutStatus = 'Not run yet';
  int _contextPostFrameCount = 0;
  final List<String> _log = [];

  @override
  void initState() {
    super.initState();
    PostFrame.postFrame(() {
      if (!mounted) return;
      setState(() {
        _basicMessage = 'Initial PostFrame.postFrame() completed!';
        _addLog('initState: PostFrame.postFrame ran');
      });
    });
  }

  @override
  void dispose() {
    _repeater?.cancel();
    super.dispose();
  }

  void _addLog(String entry) {
    final ts = DateTime.now().toString().substring(11, 19);
    _log.insert(0, '$ts • $entry');
    if (_log.length > 8) _log.removeLast();
  }

  void _runBasicPostFrame() {
    PostFrame.postFrame(() {
      if (!mounted) return;
      setState(() {
        _postFrameCount++;
        _basicMessage =
            'PostFrame.postFrame() executed (count: $_postFrameCount)';
        _addLog('PostFrame.postFrame #$_postFrameCount');
      });
    });
  }

  void _spamDebounced() {
    for (var i = 0; i < 10; i++) {
      PostFrame.debounced(() {
        if (!mounted) return;
        setState(() {
          _debouncedCount++;
          _basicMessage =
              'Debounced 10 calls -> ran once (count: $_debouncedCount)';
          _addLog('PostFrame.debounced #$_debouncedCount');
        });
      }, debounceKey: 'demo_spam');
    }
  }

  void _startRepeater() {
    _repeater?.cancel();
    setState(() {
      _repeatTicks = 0;
      _repeatStatus = 'Running (every 400ms, max 20)...';
      _addLog('PostFrame.repeat started');
    });

    final repeater = PostFrame.repeat(
      (iteration) {
        if (!mounted) return;
        setState(() {
          _repeatTicks = iteration + 1;
          _repeatStatus = 'Running: iteration #$_repeatTicks / 20';
        });
      },
      maxIterations: 20,
      interval: const Duration(milliseconds: 400),
    );
    _repeater = repeater;

    repeater.done.then((_) {
      if (!mounted) return;
      setState(() {
        _repeatStatus = repeater.isCanceled
            ? 'Canceled cleanly at tick $_repeatTicks'
            : 'Completed all $_repeatTicks iterations';
        _addLog(_repeatStatus);
      });
    });
  }

  void _cancelRepeater() {
    if (_repeater == null || _repeater!.isCanceled) return;
    _repeater!.cancel();
    setState(() {
      _repeatStatus = 'Cancel requested at tick $_repeatTicks';
    });
  }

  Future<void> _runTimeoutDemo() async {
    setState(() {
      _timeoutStatus = 'Running with 20ms timeout (waiting 10 frames)...';
    });

    final task = PostFrame.run<String>(
      () async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        return 'Completed';
      },
      maxWaitFrames: 10,
      endOfFramePasses: 10,
      timeout: const Duration(milliseconds: 20),
    );

    final result = await task.future;
    if (!mounted) return;

    setState(() {
      _timeoutStatus = result.hasError
          ? 'Timed out cleanly (canceled=${result.canceled}, no double-completion): ${result.error}'
          : 'Completed value=${result.value} (frames=${result.totalFramesWaited})';
      _addLog('PostFrame.run timeout result: canceled=${result.canceled}');
    });
  }

  void _runContextPostFrame() {
    context.postFrame(() {
      // Mounted check is performed automatically by context.postFrame
      setState(() {
        _contextPostFrameCount++;
        _addLog('context.postFrame() mounted-safe #$_contextPostFrameCount');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRepeating =
        _repeater != null && !_repeater!.isCanceled && _repeatTicks < 20;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PostFrame Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'PostFrame.postFrame & debounced frame scheduling',
            color: Colors.indigo,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _basicMessage,
                      style: const TextStyle(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _runBasicPostFrame,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Run PostFrame.postFrame()'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _spamDebounced,
                    icon: const Icon(Icons.filter_list),
                    label: const Text('Debounced Spam (10 calls -> 1 run)'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'PostFrame.repeat + cancel, timeout handling & context.postFrame',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

          // Repeater card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'PostFrame.repeat & PostFrameRepeater.cancel()',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _repeatStatus,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.deepPurple.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _repeatTicks / 20,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _startRepeater,
                          icon: const Icon(Icons.repeat, size: 18),
                          label: const Text('Start Repeat'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isRepeating ? _cancelRepeater : null,
                          icon: const Icon(Icons.stop, size: 18),
                          label: const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Timeout card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Timeout Handling (No Double-Completion)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _timeoutStatus,
                    style:
                        const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _runTimeoutDemo,
                    icon: const Icon(Icons.timer_off, size: 18),
                    label: const Text('Trigger PostFrame.run() Timeout'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // context.postFrame mounted-safe extension
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'context.postFrame (Mounted-Safe Extension)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Automatically guards against unmounted BuildContext • Runs: $_contextPostFrameCount',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _runContextPostFrame,
                    icon: const Icon(Icons.verified_user, size: 18),
                    label: const Text('Call context.postFrame()'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Event Log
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
                        'Execution Log',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _log.clear()),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  if (_log.isEmpty)
                    const Text(
                      'No events yet.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  else
                    ..._log.map(
                      (line) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          line,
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
