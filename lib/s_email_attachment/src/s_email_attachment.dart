import 'dart:typed_data';

import 's_email_attachment_impl.dart' as impl;

/// Opens a draft in the user's own mail app with a PNG ready to paste.
///
/// No web page can attach a file to a native mail draft by itself: `mailto:`
/// has no attachment field (RFC 6068). On web this copies the PNG to the
/// clipboard and opens a `mailto:` draft in the same user gesture; the user
/// presses ⌘V / Ctrl+V in the draft body, which inserts the image as a real
/// `image/png` part of the message.
abstract final class SEmailAttachment {
  /// Builds a `mailto:` URI. Spaces are encoded as `%20` and line breaks as
  /// `%0D%0A` (RFC 6068), so mail apps do not show `+` signs.
  static Uri mailtoUri({required String to, String? subject, String? body}) {
    final query = <String>[
      if (subject != null && subject.isNotEmpty)
        'subject=${Uri.encodeComponent(subject)}',
      if (body != null && body.isNotEmpty)
        'body=${Uri.encodeComponent(body.replaceAll('\r\n', '\n').replaceAll('\n', '\r\n'))}',
    ];
    final address = Uri.encodeComponent(to.trim());
    return Uri.parse(
      query.isEmpty ? 'mailto:$address' : 'mailto:$address?${query.join('&')}',
    );
  }

  /// Whether this platform can put a PNG on the clipboard (web only, secure
  /// context, `ClipboardItem` available).
  static bool get canCopyImage => impl.canCopyImage();

  /// Copies [pngBytes] to the clipboard, then opens a mail draft addressed to
  /// [to].
  ///
  /// Call it directly from the tap handler, before any `await`: browsers
  /// allow the clipboard write only during the user gesture (about 5 s in
  /// Chrome). The draft opens synchronously; the returned future completes
  /// with `true` once the image is on the clipboard, or `false` if it could
  /// not be copied (the draft still opens on web).
  ///
  /// On non-web platforms this does nothing and returns `false`.
  static Future<bool> composeWithImage({
    required String to,
    required Uint8List pngBytes,
    String? subject,
    String? body,
  }) {
    return impl.composeWithImage(
      mailtoUri(to: to, subject: subject, body: body),
      pngBytes,
    );
  }
}
