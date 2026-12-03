// Copyright 2019 terrier989@gmail.com
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:s_packages/s_universal_html/src/html.dart';
import 'package:web/web.dart' as web;

import 'window_controller.dart';

Document newDocument({
  required Window window,
  required String contentType,
  required bool filled,
}) {
  final normalizedContentType = contentType.trim().toLowerCase();
  final isHtml =
      normalizedContentType.isEmpty ||
      normalizedContentType.contains('html') ||
      normalizedContentType == 'application/xhtml+xml';

  if (isHtml) {
    return HtmlDocument.internal(
      window: window,
      contentType: contentType,
      filled: filled,
    );
  }

  return XmlDocument.internal(window: window, contentType: contentType);
}

HtmlDocument newHtmlDocument({required Window window, String? contentType}) {
  return HtmlDocument.internal(
    window: window,
    contentType: contentType ?? 'text/html',
    filled: true,
  );
}

Navigator newNavigator({required Window window}) {
  // Read navigator properties through typed js_interop instead of `dynamic`.
  // Dynamic member access on JS values works under dart2js/DDC but throws
  // `NoSuchMethodError` under dart2wasm (skwasm), and non-standard properties
  // such as `deviceMemory` or `doNotTrack` may be missing in some browsers.
  final JSObject nav = web.window.navigator;

  JSAny? prop(String name) {
    try {
      final value = nav.getProperty<JSAny?>(name.toJS);
      return value.isUndefinedOrNull ? null : value;
    } catch (_) {
      return null;
    }
  }

  String? readRawString(String name) {
    final value = prop(name);
    if (value == null) return null;
    if (value.isA<JSString>()) return (value as JSString).toDart;
    return value.dartify()?.toString();
  }

  String readString(String name, String fallback) {
    final s = readRawString(name) ?? '';
    return s.isEmpty ? fallback : s;
  }

  bool? readBool(String name) {
    final value = prop(name);
    if (value == null) return null;
    if (value.isA<JSBoolean>()) return (value as JSBoolean).toDart;
    final s = value.dartify()?.toString().toLowerCase();
    if (s == 'true') return true;
    if (s == 'false') return false;
    return null;
  }

  num? readNum(String name) {
    final value = prop(name);
    if (value == null) return null;
    if (value.isA<JSNumber>()) return (value as JSNumber).toDartDouble;
    return num.tryParse(value.dartify()?.toString() ?? '');
  }

  int? readInt(String name) => readNum(name)?.toInt();

  List<String> readLanguages() {
    final value = prop('languages');
    if (value == null) return const <String>[];
    if (value.isA<JSArray>()) {
      return (value as JSArray<JSAny?>).toDart
          .map((e) => e.dartify()?.toString() ?? '')
          .where((e) => e.trim().isNotEmpty)
          .toList();
    }
    final raw = value.dartify()?.toString().trim() ?? '';
    if (raw.isEmpty) return const <String>[];
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  return Navigator.internal(
    internalWindow: window,
    deviceMemory: readNum('deviceMemory'),
    appCodeName: readString('appCodeName', ''),
    appName: readString('appName', 'Netscape'),
    appVersion: readString('appVersion', '5.0'),
    platform: readString('platform', 'Win32'),
    product: readString('product', 'Gecko'),
    productSub: readString('productSub', '20030107'),
    cookieEnabled: readBool('cookieEnabled'),
    languages: readLanguages(),
    onLine: readBool('onLine'),
    userAgent: readString('userAgent', '-'),
    vendor: readString('vendor', '-'),
    vendorSub: readString('vendorSub', ''),
    doNotTrack: readRawString('doNotTrack'),
    maxTouchPoints: readInt('maxTouchPoints'),
  );
}

Window newWindow({required WindowController windowController}) {
  Location.configureBrowserBindings(
    reload: () {
      web.window.location.reload();
      return true;
    },
    replace: (url) {
      web.window.location.replace(url);
      return true;
    },
    assign: (url) {
      web.window.location.assign(url);
      return true;
    },
    currentHref: () => web.window.location.href,
  );

  return Window.internal(
    internalWindowController: windowController,
    href: web.window.location.href,
  );
}
