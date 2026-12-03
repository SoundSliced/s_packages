import 'dart:convert';
import 'dart:math' as math;

import 'dart:io' if (dart.library.js_interop) 'file_stub.dart' show File;

import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'save_screenshot.dart';

part 'tools.dart';

class SScreenshot {
  /// Renders complete, non-scrolling content independently of the screen.
  ///
  /// [logicalSize] must contain the entire widget, including all export rows
  /// and columns. Lazy scrollables must first be replaced with a static layout
  /// (for example SSpreadsheet.buildExport). Themes, localization, direction and
  /// media settings are copied from [context]; custom providers must be supplied
  /// in [child]. Output is proportionally shrunk to the pixel limits, never cropped.
  /// Async assets should be preloaded; [settleDelay] is not an asset-loading API.
  static Future<Uint8List> captureWidget({
    required BuildContext context,
    required Widget child,
    required Size logicalSize,
    double pixelRatio = 2,
    int maxPixelDimension = 8192,
    int maxPixels = 16000000,
    Duration settleDelay = const Duration(milliseconds: 100),
  }) async {
    if (!logicalSize.width.isFinite ||
        !logicalSize.height.isFinite ||
        logicalSize.width <= 0 ||
        logicalSize.height <= 0 ||
        !pixelRatio.isFinite ||
        pixelRatio <= 0 ||
        maxPixelDimension <= 0 ||
        maxPixels <= 0 ||
        settleDelay.isNegative) {
      throw ArgumentError(
        'Capture dimensions, ratio and limits must be positive.',
      );
    }
    final ratio = math.min(
      pixelRatio,
      math.min(
        maxPixelDimension / math.max(logicalSize.width, logicalSize.height),
        math.sqrt(maxPixels / (logicalSize.width * logicalSize.height)),
      ),
    );
    final boundary = RenderRepaintBoundary();
    final flutterView =
        View.maybeOf(context) ??
        WidgetsBinding.instance.platformDispatcher.implicitView ??
        WidgetsBinding.instance.platformDispatcher.views.first;
    final view = RenderView(
      view: flutterView,
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(logicalSize),
        physicalConstraints: BoxConstraints.tight(logicalSize),
        devicePixelRatio: 1,
      ),
      child: boundary,
    );
    final pipeline = PipelineOwner()..rootNode = view;
    final focusManager = FocusManager();
    final owner = BuildOwner(focusManager: focusManager);
    RenderObjectToWidgetElement<RenderBox>? element;
    try {
      view.prepareInitialFrame();
      final mediaQueryData =
          MediaQuery.maybeOf(context)?.copyWith(size: logicalSize) ??
          MediaQueryData.fromView(flutterView).copyWith(
            size: logicalSize,
            devicePixelRatio:
                MediaQuery.maybeDevicePixelRatioOf(context) ??
                flutterView.devicePixelRatio,
          );
      final content = InheritedTheme.captureAll(
        context,
        MediaQuery(
          data: mediaQueryData,
          child: Localizations.override(
            context: context,
            child: Directionality(
              textDirection: Directionality.of(context),
              child: TickerMode(enabled: false, child: child),
            ),
          ),
        ),
      );
      element = RenderObjectToWidgetAdapter<RenderBox>(
        container: boundary,
        child: content,
      ).attachToRenderTree(owner);
      void paint() {
        owner.buildScope(element!);
        pipeline.flushLayout();
        pipeline.flushCompositingBits();
        pipeline.flushPaint();
      }

      paint();
      if (settleDelay > Duration.zero) await Future<void>.delayed(settleDelay);
      paint();
      final image = await boundary.toImage(pixelRatio: ratio);
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw ScreenshotException('PNG encoding failed');
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        image.dispose();
      }
    } finally {
      if (element != null) {
        RenderObjectToWidgetAdapter<RenderBox>(container: boundary)
            .attachToRenderTree(owner, element);
        owner.buildScope(element);
        owner.finalizeTree();
      }
      pipeline.rootNode = null;
      view.child = null;
      boundary.dispose();
      view.dispose();
      pipeline.dispose();
      focusManager.dispose();
    }
  }

  /// Captures a widget screenshot using the provided [key].
  ///
  /// Returns String (base64), Uint8List (bytes), or File based on [config].
  /// Throws [ScreenshotException] on failure.
  static Future<dynamic> capture(
    GlobalKey key, {
    ScreenshotConfig config = const ScreenshotConfig(),
  }) async {
    try {
      if (config.resultType == ScreenshotResultType.download &&
          (config.fileName == null || config.fileName!.isEmpty)) {
        throw ScreenshotException(
          'fileName is required when resultType is download',
        );
      }

      // Get render object before any async operations to avoid BuildContext issues
      final context = key.currentContext;
      if (context == null) {
        throw ScreenshotException(
          'Widget is not yet rendered. Make sure the GlobalKey is attached to a widget in the tree.',
        );
      }

      final renderObject = context.findRenderObject();
      if (renderObject == null) {
        throw ScreenshotException(
          'RenderObject not found. Make sure the widget is visible.',
        );
      }

      if (renderObject is! RenderRepaintBoundary) {
        throw ScreenshotException(
          'The widget must be wrapped in a RepaintBoundary.',
        );
      }

      if (config.captureDelay != null) {
        await Future.delayed(config.captureDelay!);
      }

      // Wait for the rendering pipeline to fully complete
      final boundary = renderObject;
      await WidgetsBinding.instance.endOfFrame;

      if (!boundary.attached) {
        throw ScreenshotException(
          'Widget was unmounted before screenshot could be captured.',
        );
      }

      // Capture and immediately extract byte data, then dispose the native image
      final image = await boundary.toImage(pixelRatio: config.pixelRatio);
      final ByteData? byteData;
      try {
        byteData = await image.toByteData(
          format: config.format == ScreenshotFormat.png
              ? ui.ImageByteFormat.png
              : ui.ImageByteFormat.rawRgba,
        );
      } finally {
        image.dispose();
      }

      if (byteData == null) {
        throw ScreenshotException('Failed to convert image to byte data');
      }

      // Use precise offset and length to avoid reading beyond actual data
      final buffer = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      if (kDebugMode && config.shouldShowDebugLogs) {
        debugPrint('Screenshot captured: ${buffer.length} bytes');
      }
      switch (config.resultType) {
        case ScreenshotResultType.base64:
          // Offload base64 encoding to a separate isolate on native platforms;
          // on web, isolates aren't supported so we chunk-encode to avoid
          // blocking the main thread (which would freeze animations).
          final base64String = kIsWeb
              ? await _chunkedBase64Encode(buffer)
              : await compute(base64Encode, buffer);
          if (kDebugMode && config.shouldShowDebugLogs) {
            debugPrint('Base64 length: ${base64String.length}');
          }
          return base64String;

        case ScreenshotResultType.bytes:
          return buffer;

        case ScreenshotResultType.download:
          // For download type, return bytes and let downloadScreenshot handle the file saving
          return buffer;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Screenshot capture failed: $e');
      }
      if (e is ScreenshotException) {
        rethrow;
      }
      throw ScreenshotException('Failed to capture screenshot', e);
    }
  }

  /// Downloads a screenshot file cross-platform.
  ///
  /// **Platform-specific behavior:**
  /// - **Web**: Triggers a browser download using a generated blob URL
  /// - **Native**: Saves to the application documents directory
  ///
  /// **Parameters:**
  /// - [bytes]: The image bytes to save
  /// - [fileName]: The name of the file (e.g., 'screenshot.png')
  /// - [fileSaverCallback]: Optional override for web downloads
  /// - [pathProviderCallback]: Optional override for native saves
  ///
  /// **Returns:**
  /// - On web: Returns the [fileName] as a String
  /// - On native: Returns a File instance pointing to the saved file
  ///
  /// **Throws:** [ScreenshotException] on failure
  ///
  /// **Example:**
  /// ```dart
  /// await SScreenshot.downloadScreenshot(
  ///   bytes,
  ///   fileName: 'screenshot.png',
  /// );
  /// ```
  static Future<dynamic> downloadScreenshot(
    List<int> bytes, {
    required String fileName,
    Future<void> Function(List<int>, String)? fileSaverCallback,
    Future<File> Function(List<int>, String)? pathProviderCallback,
  }) async {
    try {
      if (fileName.isEmpty) {
        throw ScreenshotException('fileName cannot be empty');
      }

      if (kIsWeb) {
        if (fileSaverCallback != null) {
          await fileSaverCallback(bytes, fileName);
          return fileName;
        }

        return await saveScreenshot(bytes, fileName);
      }

      if (pathProviderCallback != null) {
        return await pathProviderCallback(bytes, fileName);
      }

      return await saveScreenshot(bytes, fileName);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Screenshot download failed: $e');
      }
      if (e is ScreenshotException) {
        rethrow;
      }
      throw ScreenshotException('Failed to download screenshot', e);
    }
  }

  /// Captures and downloads a screenshot in one step.
  ///
  /// This is a convenience method that combines [capture] and [downloadScreenshot].
  ///
  /// **Parameters:**
  /// - [key]: The GlobalKey of the widget to capture
  /// - [fileName]: Optional custom file name. Defaults to 'screenshot_[timestamp].png'
  /// - [pixelRatio]: The pixel ratio for capture quality. Defaults to 3.0
  /// - [captureDelay]: Optional delay before capturing to allow animations to complete
  /// - [shouldShowDebugLogs]: Enable debug logging. Defaults to false
  /// - [fileSaverCallback]: Optional web override for file saving
  /// - [pathProviderCallback]: Optional native override for file saving
  ///
  /// **Returns:** The result of [downloadScreenshot]
  ///
  /// **Example:**
  /// ```dart
  /// await SScreenshot.captureAndDownload(
  ///   _screenshotKey,
  ///   fileName: 'my_screenshot.png',
  /// );
  /// ```
  static Future<dynamic> captureAndDownload(
    GlobalKey key, {
    String? fileName,
    double pixelRatio = 3.0,
    Duration? captureDelay,
    bool shouldShowDebugLogs = false,
    Future<void> Function(List<int>, String)? fileSaverCallback,
    Future<File> Function(List<int>, String)? pathProviderCallback,
  }) async {
    try {
      final fileName_ =
          fileName ?? 'screenshot_${DateTime.now().millisecondsSinceEpoch}.png';

      // First capture as bytes
      final bytes = await capture(
        key,
        config: ScreenshotConfig(
          pixelRatio: pixelRatio,
          resultType: ScreenshotResultType.bytes,
          captureDelay: captureDelay,
          shouldShowDebugLogs: shouldShowDebugLogs,
        ),
      ) as List<int>;

      // Then download
      return await downloadScreenshot(
        bytes,
        fileName: fileName_,
        fileSaverCallback: fileSaverCallback,
        pathProviderCallback: pathProviderCallback,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Capture and download failed: $e');
      }
      if (e is ScreenshotException) {
        rethrow;
      }
      throw ScreenshotException('Failed to capture and download screenshot', e);
    }
  }

  /// Encodes bytes to base64 in chunks, yielding to the event loop between
  /// chunks so that UI animations (e.g. progress indicators) keep running.
  /// This is used on web where isolates are not available.
  static Future<String> _chunkedBase64Encode(Uint8List bytes) async {
    // Process in ~192 KB raw-byte chunks (produces 256 KB base64 per chunk).
    // 192 KB ≈ 196608 bytes; must be a multiple of 3 so base64 chunks align.
    const chunkSize = 196608; // 192 * 1024, divisible by 3

    if (bytes.length <= chunkSize) {
      return base64Encode(bytes);
    }

    final buffer = StringBuffer();
    for (var offset = 0; offset < bytes.length; offset += chunkSize) {
      final end = (offset + chunkSize < bytes.length)
          ? offset + chunkSize
          : bytes.length;
      buffer.write(base64Encode(Uint8List.sublistView(bytes, offset, end)));

      // Yield to the event loop so the UI can paint a frame
      await Future<void>.delayed(Duration.zero);
    }

    return buffer.toString();
  }
}

// Platform-specific implementations
// These functions are kept as helpers for potential future use
// Users should provide callbacks directly to downloadScreenshot and captureAndDownload
