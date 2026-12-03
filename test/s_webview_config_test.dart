import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_webview/s_webview.dart';
import 'package:s_packages/s_webview/src/_proxy_html_utils.dart';

void main() {
  group('SWebViewConfig', () {
    test('defaults corsProxyUrls to empty list', () {
      const config = SWebViewConfig();
      expect(config.corsProxyUrls, isEmpty);
    });
  });

  group('SWebViewProxyHtmlUtils', () {
    test('buildProxiedUrl handles query, path, and template styles', () {
      expect(
        SWebViewProxyHtmlUtils.buildProxiedUrl(
          'https://worker.example.workers.dev/?url=',
          'https://pub.dev/packages',
        ),
        'https://worker.example.workers.dev/?url=https%3A%2F%2Fpub.dev%2Fpackages',
      );
      expect(
        SWebViewProxyHtmlUtils.buildProxiedUrl(
          'https://proxy.example.com/{url}',
          'https://pub.dev',
        ),
        'https://proxy.example.com/https%3A%2F%2Fpub.dev',
      );
      expect(
        SWebViewProxyHtmlUtils.buildProxiedUrl(
          'https://proxy.example.com/',
          'https://pub.dev',
        ),
        'https://proxy.example.com/https://pub.dev',
      );
    });

    test('isKnownRestrictedDomain matches exact and subdomains only', () {
      const domains = {'google.com', 'pub.dev'};
      expect(
        SWebViewProxyHtmlUtils.isKnownRestrictedDomain('google.com', domains),
        isTrue,
      );
      expect(
        SWebViewProxyHtmlUtils.isKnownRestrictedDomain(
          'www.google.com',
          domains,
        ),
        isTrue,
      );
      expect(
        SWebViewProxyHtmlUtils.isKnownRestrictedDomain(
          'notgoogle.com',
          domains,
        ),
        isFalse,
      );
      expect(
        SWebViewProxyHtmlUtils.isKnownRestrictedDomain('mypub.dev', domains),
        isFalse,
      );
    });

    test('isCspFrameAncestorsRestricted parses frame-ancestors accurately', () {
      expect(
        SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(
          'frame-ancestors *',
        ),
        isFalse,
      );
      expect(
        SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(
          "frame-ancestors 'none'",
        ),
        isTrue,
      );
      expect(
        SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(
          "frame-ancestors 'self'",
        ),
        isTrue,
      );
      expect(
        SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(
          "frame-ancestors 'self' *.windy.com:*",
        ),
        isTrue,
      );
      expect(
        SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(
          'frame-ancestors https://trusted.example',
        ),
        isTrue,
      );
      expect(
        SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(
          "default-src 'self'; script-src 'unsafe-inline'",
        ),
        isFalse,
      );
      expect(
        SWebViewProxyHtmlUtils.isCspFrameAncestorsRestricted(
          "default-src 'none'; img-src *",
        ),
        isFalse,
      );
    });

    test('decodeResponseBody defaults to UTF-8 without charset header', () {
      const sample = 'Café — 日本語 🚀';
      final bytes = utf8.encode(sample);
      expect(
        SWebViewProxyHtmlUtils.decodeResponseBody(bytes, const {
          'content-type': 'text/html',
        }),
        sample,
      );
      expect(
        SWebViewProxyHtmlUtils.decodeResponseBody(bytes, const {}),
        sample,
      );
    });

    test('injectProxyCompatibilityScript has balanced braces and parens', () {
      final out = SWebViewProxyHtmlUtils.injectProxyCompatibilityScript(
        '<html><head></head><body></body></html>',
        proxyBase: 'https://worker.example/?url=',
      );
      final match = RegExp(
        r'<script data-swebview-proxy-compat="1">([\s\S]*?)</script>',
      ).firstMatch(out);
      expect(match, isNotNull);
      final script = match!.group(1)!;

      var braces = 0;
      var parens = 0;
      String? quote;
      var escaped = false;
      for (var i = 0; i < script.length; i++) {
        final ch = script[i];
        if (escaped) {
          escaped = false;
          continue;
        }
        if (ch == r'\' && quote != null) {
          escaped = true;
          continue;
        }
        if (quote != null) {
          if (ch == quote) quote = null;
          continue;
        }
        if (ch == '"' || ch == "'") {
          quote = ch;
          continue;
        }
        if (ch == '{') braces++;
        if (ch == '}') braces--;
        if (ch == '(') parens++;
        if (ch == ')') parens--;
        expect(braces, greaterThanOrEqualTo(0), reason: 'Unbalanced } at $i');
        expect(parens, greaterThanOrEqualTo(0), reason: 'Unbalanced ) at $i');
      }
      expect(braces, 0);
      expect(parens, 0);
    });

    test('injectProxyCompatibilityScript forwards messages before patches that '
        'throw in a sandboxed opaque origin', () {
      final out = SWebViewProxyHtmlUtils.injectProxyCompatibilityScript(
        '<html><head></head><body></body></html>',
      );
      final navigateIdx = out.indexOf('swebview_navigate');
      final titleIdx = out.indexOf('swebview_title');
      // Reading these throws SecurityError in a sandboxed srcdoc.
      for (final api in [
        'navigator.serviceWorker',
        'window.indexedDB',
        'history.replaceState',
      ]) {
        final apiIdx = out.indexOf(api);
        expect(apiIdx, greaterThan(navigateIdx), reason: api);
        expect(apiIdx, greaterThan(titleIdx), reason: api);
      }
      // The service-worker patch must sit in its own try block.
      expect(
        out,
        contains(
          'try{if(typeof navigator!=="undefined"&&"serviceWorker" in navigator)',
        ),
      );
    });
  });
}
