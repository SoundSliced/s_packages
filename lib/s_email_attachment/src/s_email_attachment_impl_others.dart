import 'dart:typed_data';

/// Non-web: clipboard images are not supported here.
bool canCopyImage() => false;

/// Non-web: no-op.
Future<bool> composeWithImage(Uri mailto, Uint8List pngBytes) =>
    Future.value(false);
