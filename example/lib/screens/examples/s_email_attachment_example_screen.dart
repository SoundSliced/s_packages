import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SEmailAttachmentExampleScreen extends StatefulWidget {
  const SEmailAttachmentExampleScreen({super.key});

  @override
  State<SEmailAttachmentExampleScreen> createState() =>
      _SEmailAttachmentExampleScreenState();
}

class _SEmailAttachmentExampleScreenState
    extends State<SEmailAttachmentExampleScreen> {
  final GlobalKey _imageKey = GlobalKey();
  final TextEditingController _to = TextEditingController();
  Uint8List? _png;
  String _status = 'Capture the card, then tap Compose.';

  @override
  void dispose() {
    _to.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    final bytes = await SScreenshot.capture(
      _imageKey,
      config: const ScreenshotConfig(resultType: ScreenshotResultType.bytes),
    );
    if (!mounted) return;
    setState(() {
      _png = bytes as Uint8List;
      _status = 'Captured ${_png!.length} bytes. Now tap Compose.';
    });
  }

  // Not async before composeWithImage: the clipboard write must run inside
  // the tap's user gesture.
  void _compose() {
    final png = _png;
    if (png == null) return;
    SEmailAttachment.composeWithImage(
      to: _to.text,
      pngBytes: png,
      subject: 'Image from s_email_attachment',
      body: 'Paste the image here (Cmd+V / Ctrl+V).',
    ).then((copied) {
      if (!mounted) return;
      setState(() => _status = copied
          ? 'Image copied. Paste it into the draft that opened.'
          : 'Could not copy the image (unsupported here).');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SEmailAttachment Example')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('canCopyImage: ${SEmailAttachment.canCopyImage}'),
          const SizedBox(height: 12),
          RepaintBoundary(
            key: _imageKey,
            child: Container(
              height: 120,
              color: Colors.indigo,
              alignment: Alignment.center,
              child: const Text(
                'Seating plan',
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _to,
            decoration: const InputDecoration(labelText: 'Recipient'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton(
                onPressed: _capture,
                child: const Text('Capture'),
              ),
              ElevatedButton(
                onPressed: _png == null ? null : _compose,
                child: const Text('Compose'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(_status),
        ],
      ),
    );
  }
}
