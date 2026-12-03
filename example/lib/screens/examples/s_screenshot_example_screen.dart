import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SScreenshotExampleScreen extends StatefulWidget {
  const SScreenshotExampleScreen({super.key});

  @override
  State<SScreenshotExampleScreen> createState() =>
      _SScreenshotExampleScreenState();
}

class _SScreenshotExampleScreenState extends State<SScreenshotExampleScreen> {
  final GlobalKey _screenshotKey = GlobalKey();
  String _status = 'Ready to capture';
  Uint8List? _capturedBytes;
  String? _base64Snippet;
  bool _isCapturing = false;

  // Advanced controls
  double _pixelRatio = 2.0;
  int _delaySeconds = 2;

  Future<void> _captureBasicBytes() async {
    setState(() {
      _isCapturing = true;
      _status = 'Capturing widget as PNG bytes...';
    });

    try {
      final result = await SScreenshot.capture(
        _screenshotKey,
        config: const ScreenshotConfig(
          pixelRatio: 2.0,
          resultType: ScreenshotResultType.bytes,
        ),
      );

      final bytes = result as Uint8List;
      if (!mounted) return;
      setState(() {
        _capturedBytes = bytes;
        _base64Snippet = null;
        _status = 'Basic capture complete (${bytes.length} bytes, 2.0x)';
      });
    } on ScreenshotException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Error: ${e.message}');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _captureBasicBase64() async {
    setState(() {
      _isCapturing = true;
      _status = 'Capturing widget as Base64...';
    });

    try {
      final result = await SScreenshot.capture(
        _screenshotKey,
        config: const ScreenshotConfig(
          pixelRatio: 2.0,
          resultType: ScreenshotResultType.base64,
        ),
      );

      final base64 = result as String;
      final bytes =
          Uri.parse('data:image/png;base64,$base64').data!.contentAsBytes();
      if (!mounted) return;
      setState(() {
        _capturedBytes = bytes;
        _base64Snippet =
            base64.length > 48 ? '${base64.substring(0, 48)}...' : base64;
        _status = 'Base64 captured (${base64.length} chars)';
      });
    } on ScreenshotException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Error: ${e.message}');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _captureAdvancedDelayed() async {
    setState(() {
      _isCapturing = true;
      _status =
          'Waiting ${_delaySeconds}s before capturing at ${_pixelRatio.toStringAsFixed(1)}x...';
    });

    try {
      final result = await SScreenshot.capture(
        _screenshotKey,
        config: ScreenshotConfig(
          pixelRatio: _pixelRatio,
          resultType: ScreenshotResultType.bytes,
          captureDelay: Duration(seconds: _delaySeconds),
        ),
      );

      final bytes = result as Uint8List;
      if (!mounted) return;
      setState(() {
        _capturedBytes = bytes;
        _base64Snippet = null;
        _status =
            'Delayed capture complete (${bytes.length} bytes @ ${_pixelRatio.toStringAsFixed(1)}x)';
      });
    } on ScreenshotException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Error: ${e.message}');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _saveScreenshot() async {
    if (_capturedBytes == null) {
      await _captureBasicBytes();
      if (_capturedBytes == null || !mounted) return;
    }

    setState(() {
      _isCapturing = true;
      _status = kIsWeb
          ? 'Triggering browser download...'
          : 'Saving to application documents directory...';
    });

    try {
      final fileName =
          's_screenshot_${DateTime.now().millisecondsSinceEpoch}.png';
      final saved = await SScreenshot.downloadScreenshot(
        _capturedBytes!,
        fileName: fileName,
      );
      if (!mounted) return;
      setState(() {
        _status = kIsWeb
            ? 'Web download triggered: $saved'
            : 'Saved natively: $saved';
      });
    } on ScreenshotException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Save failed: ${e.message}');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  void _openPreviewDialog() {
    final bytes = _capturedBytes;
    if (bytes == null) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Screenshot Preview'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
              const SizedBox(height: 8),
              Text(
                '${bytes.length} bytes • ${(bytes.length / 1024).toStringAsFixed(1)} KB',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _saveScreenshot();
              },
              icon: const Icon(Icons.download, size: 18),
              label: const Text(kIsWeb ? 'Download' : 'Save File'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('s_screenshot Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Target widget to capture
          RepaintBoundary(
            key: _screenshotKey,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.purple.shade400,
                    Colors.blue.shade400,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.camera_alt,
                    size: 52,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Capture This Card!',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateTime.now().toString().split('.')[0],
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimary
                          .withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Status bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              children: [
                Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
                if (_base64Snippet != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Base64: $_base64Snippet',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'Capture a RepaintBoundary as PNG bytes or Base64',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isCapturing ? null : _captureBasicBytes,
                      icon: const Icon(Icons.memory, size: 18),
                      label: const Text('Bytes'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isCapturing ? null : _captureBasicBase64,
                      icon: const Icon(Icons.text_fields, size: 18),
                      label: const Text('Base64'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'captureDelay, custom pixelRatio, preview dialog & Web/Native save',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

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
                        'pixelRatio',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${_pixelRatio.toStringAsFixed(1)}x',
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                  Slider(
                    value: _pixelRatio,
                    min: 1.0,
                    max: 4.0,
                    divisions: 6,
                    label: '${_pixelRatio.toStringAsFixed(1)}x',
                    onChanged: (v) => setState(() => _pixelRatio = v),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'captureDelay',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Wrap(
                        spacing: 6,
                        children: [1, 2, 3].map((sec) {
                          return ChoiceChip(
                            label: Text('${sec}s'),
                            selected: _delaySeconds == sec,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _delaySeconds = sec);
                              }
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isCapturing ? null : _captureAdvancedDelayed,
                    icon: const Icon(Icons.timer, size: 18),
                    label: Text(
                      'Delayed Capture (${_delaySeconds}s @ ${_pixelRatio.toStringAsFixed(1)}x)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _capturedBytes == null
                              ? null
                              : _openPreviewDialog,
                          icon: const Icon(Icons.preview, size: 18),
                          label: const Text('Preview Dialog'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isCapturing ? null : _saveScreenshot,
                          icon: const Icon(Icons.save_alt, size: 18),
                          label: const Text(
                              kIsWeb ? 'Web Download' : 'Save Native'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (_capturedBytes != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Inline Preview',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        _capturedBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
