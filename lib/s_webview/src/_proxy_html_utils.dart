import 'dart:convert';

/// Utilities for normalizing HTML payloads returned by CORS proxies.
class SWebViewProxyHtmlUtils {
  static final RegExp _htmlSignal = RegExp(
    r'<\s*(!doctype|html|head|body|meta|title|script|style|div|span|p|a|img)\b',
    caseSensitive: false,
  );

  static final RegExp _headTag = RegExp(r'<head\b[^>]*>', caseSensitive: false);
  static final RegExp _baseTag = RegExp(r'<base\b', caseSensitive: false);
  // Matches a full <base ...> tag (including self-closing).
  static final RegExp _baseTagFull = RegExp(
    r'<base\b[^>]*>',
    caseSensitive: false,
  );
  // Matches the href attribute value inside a tag fragment.
  static final RegExp _hrefAttrValue = RegExp(
    r"""\bhref\s*=\s*("[^"]*"|'[^']*')""",
    caseSensitive: false,
  );
  static final RegExp _numericEntityPattern = RegExp(r'&#(x?[0-9A-Fa-f]+);');
  static final RegExp _namedEntityPattern = RegExp(r'&([A-Za-z0-9#]+);');
  static final RegExp _charsetPattern = RegExp(
    r'charset\s*=\s*"?([^";\s]+)"?',
    caseSensitive: false,
  );

  static final List<RegExp> _proxyIncompatiblePageSignals = [
    RegExp(r'__cf_chl_rt_tk', caseSensitive: false),
    RegExp(r'_cf_chl_opt', caseSensitive: false),
    RegExp(r'cdn-cgi/challenge-platform', caseSensitive: false),
    RegExp(r'just a moment\.\.\.', caseSensitive: false),
  ];

  static final Map<String, String> _namedHtmlEntities = {
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'nbsp': '\u00A0',
    '#39': "'",
  };

  /// Best-effort check indicating whether a string likely contains HTML markup.
  static bool looksLikeHtml(String value) {
    if (value.isEmpty) return false;
    return _htmlSignal.hasMatch(value);
  }

  /// Normalizes proxy response payloads into usable HTML:
  /// - unwraps known JSON envelopes (e.g. allorigins `{ contents: ... }`)
  /// - decodes HTML entities when payload appears escaped
  /// - removes wrapping quotes around full-document strings
  static String normalizeProxyHtml(
    String body, {
    Map<String, String>? headers,
  }) {
    if (body.trim().isEmpty) {
      return body;
    }

    var html = _extractHtmlFromPossibleJsonEnvelope(body, headers: headers);
    html = _stripWrappingQuotes(html.trim());

    if (_shouldDecodeEntities(html)) {
      // Decode up to twice for doubly escaped payloads such as &amp;lt;html...&amp;gt;
      var decoded = _decodeHtmlEntitiesOnce(html);
      if (_shouldDecodeEntities(decoded)) {
        decoded = _decodeHtmlEntitiesOnce(decoded);
      }
      if (looksLikeHtml(decoded)) {
        html = decoded;
      }
    }

    // Some proxies can return URL-encoded HTML payloads.
    if (!looksLikeHtml(html) && html.contains('%3C')) {
      try {
        final decodedUrlEncoded = Uri.decodeFull(html);
        if (looksLikeHtml(decodedUrlEncoded)) {
          html = decodedUrlEncoded;
        }
      } catch (_) {
        // Ignore malformed URI payloads.
      }
    }

    return html;
  }

  /// Ensures a `<base href="...">` tag exists with an **absolute** URL.
  ///
  /// - If no `<base>` tag exists: injects one pointing to [baseUrl].
  /// - If a `<base>` tag exists but its `href` is relative (e.g. `href="/"`),
  ///   rewrites it to absolute by resolving against [baseUrl].
  /// - If a `<base>` tag already has an absolute `href`: leaves it unchanged.
  static String injectBaseTagIfMissing(String html, String baseUrl) {
    if (html.isEmpty) return html;

    final parsed = Uri.tryParse(baseUrl);
    if (parsed == null) return html;
    final safeBaseUrl = parsed.hasFragment
        ? parsed.toString().split('#').first
        : parsed.toString();

    if (_baseTag.hasMatch(html)) {
      // A <base> tag already exists – ensure its href is absolute.
      return html.replaceFirstMapped(_baseTagFull, (tagMatch) {
        final wholeTag = tagMatch.group(0)!;
        final hrefMatch = _hrefAttrValue.firstMatch(wholeTag);
        if (hrefMatch == null) return wholeTag; // no href attr – leave as-is

        final hrefToken = hrefMatch.group(1)!;
        final quote = hrefToken[0];
        final href = hrefToken.substring(1, hrefToken.length - 1);

        // Already absolute – nothing to change.
        if (href.startsWith('http://') || href.startsWith('https://')) {
          return wholeTag;
        }

        // Resolve relative href to absolute.
        final absolute = parsed.resolve(href).toString();
        final safeAbsolute = absolute.contains('#')
            ? absolute.split('#').first
            : absolute;
        // Replace only the quoted value inside the existing tag.
        return wholeTag.replaceFirst(hrefToken, '$quote$safeAbsolute$quote');
      });
    }

    // No <base> tag at all – inject one after <head>.
    final baseTagStr = '<base href="$safeBaseUrl">';
    if (_headTag.hasMatch(html)) {
      return html.replaceFirstMapped(_headTag, (match) {
        return '${match.group(0)}$baseTagStr';
      });
    }

    return '$baseTagStr$html';
  }

  /// Returns `true` when the proxy base is query-parameter style
  /// (e.g. `...proxy?url=`) instead of path-prefix style.
  static bool isQueryStyleProxyBase(String proxyBase) {
    return proxyBase.contains('?');
  }

  /// Returns `true` when [host] matches any domain in [knownDomains] either
  /// exactly or as a subdomain (`host == d || host.endsWith('.$d')`).
  static bool isKnownRestrictedDomain(String host, Set<String> knownDomains) {
    final normalizedHost = host.trim().toLowerCase();
    if (normalizedHost.isEmpty) return false;
    return knownDomains.any((domain) {
      final d = domain.trim().toLowerCase();
      if (d.isEmpty) return false;
      return normalizedHost == d || normalizedHost.endsWith('.$d');
    });
  }

  /// Parses the `frame-ancestors` directive of a `Content-Security-Policy`
  /// header. Returns `true` if the directive is present and its source list
  /// does not contain `*`.
  static bool isCspFrameAncestorsRestricted(String cspHeader) {
    if (cspHeader.trim().isEmpty) return false;
    for (final rawDirective in cspHeader.split(';')) {
      final directive = rawDirective.trim().toLowerCase();
      if (directive == 'frame-ancestors') {
        return true;
      }
      if (directive.startsWith('frame-ancestors') &&
          directive.length > 'frame-ancestors'.length &&
          directive['frame-ancestors'.length].trim().isEmpty) {
        final sources = directive
            .substring('frame-ancestors'.length)
            .trim()
            .split(RegExp(r'\s+'))
            .where((s) => s.isNotEmpty)
            .toList();
        if (sources.isEmpty) return true;
        return !sources.contains('*');
      }
    }
    return false;
  }

  /// Decodes HTTP response bytes using UTF-8 by default (to avoid `http`'s
  /// latin1 fallback when `Content-Type` omits `charset`), honoring explicit
  /// `latin1`/`iso-8859-1` or `ascii` charsets when specified.
  static String decodeResponseBody(
    List<int> bodyBytes,
    Map<String, String> headers,
  ) {
    String? contentType;
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'content-type') {
        contentType = entry.value;
        break;
      }
    }
    final charset = contentType == null
        ? null
        : _charsetPattern.firstMatch(contentType)?.group(1)?.toLowerCase();
    if (charset == 'iso-8859-1' ||
        charset == 'latin1' ||
        charset == 'latin-1') {
      return latin1.decode(bodyBytes, allowInvalid: true);
    }
    if (charset == 'us-ascii' || charset == 'ascii') {
      return ascii.decode(bodyBytes, allowInvalid: true);
    }
    return utf8.decode(bodyBytes, allowMalformed: true);
  }

  /// Builds a proxied URL for a target absolute URL.
  ///
  /// Supported proxy patterns:
  /// - query style: `https://proxy.example/?url=`
  /// - path style: `https://proxy.example/`
  /// - template style: `https://proxy.example/{url}`
  static String buildProxiedUrl(String proxyBase, String targetAbsoluteUrl) {
    if (proxyBase.contains('{url}')) {
      return proxyBase.replaceAll(
        '{url}',
        Uri.encodeComponent(targetAbsoluteUrl),
      );
    }
    if (isQueryStyleProxyBase(proxyBase)) {
      return '$proxyBase${Uri.encodeComponent(targetAbsoluteUrl)}';
    }
    return '$proxyBase$targetAbsoluteUrl';
  }

  /// Injects a small compatibility patch for proxied documents rendered in
  /// `srcdoc` (opaque origin), preventing hard failures on unsupported APIs
  /// and forwarding link clicks / titles / JS messages via `postMessage`.
  static String injectProxyCompatibilityScript(
    String html, {
    String? proxyBase,
  }) {
    if (html.isEmpty) return html;

    const marker = 'data-swebview-proxy-compat';
    if (html.contains(marker)) return html;

    final encodedProxyBase = jsonEncode(proxyBase ?? '');

    final script =
        '<script $marker="1">(function(){try{'
        'var _proxyBase=$encodedProxyBase;'
        // Each patch below has its own try/catch: in a sandboxed opaque-origin
        // srcdoc, merely reading navigator.serviceWorker, indexedDB, history
        // or localStorage throws SecurityError, which must not abort the rest.
        // 1. Forward link clicks, title updates, and Toaster JS messages to
        //    the parent (first, so nothing else can prevent it).
        'try{'
        'if(window.parent&&window.parent!==window){'
        'if(!window.Toaster){window.Toaster={postMessage:function(m){'
        'window.parent.postMessage({type:"swebview_js_message",message:String(m||"")},"*");}};};'
        'var _sendTitle=function(){try{if(document.title){'
        'window.parent.postMessage({type:"swebview_title",title:document.title},"*");}}catch(e){}};'
        'if(document.readyState==="loading"){'
        'document.addEventListener("DOMContentLoaded",_sendTitle);'
        '}else{_sendTitle();}'
        'window.addEventListener("load",_sendTitle);'
        'document.addEventListener("click",function(ev){'
        'if(ev.defaultPrevented||ev.button!==0||ev.metaKey||ev.ctrlKey||ev.shiftKey||ev.altKey)return;'
        'var el=ev.target&&ev.target.closest?ev.target.closest("a[href]"):null;'
        'if(!el)return;'
        'var target=(el.getAttribute("target")||"").toLowerCase();'
        'if(target==="_blank")return;'
        'var href=el.href;'
        'if(!href||(href.indexOf("http://")!==0&&href.indexOf("https://")!==0))return;'
        'ev.preventDefault();'
        'window.parent.postMessage({type:"swebview_navigate",url:href},"*");'
        '});'
        '}'
        '}catch(e){}'
        // 2. Service workers
        'try{'
        'if(typeof navigator!=="undefined"&&"serviceWorker" in navigator){'
        'navigator.serviceWorker.register=function(){'
        'return Promise.reject(new Error("sw-disabled-proxy"));};}'
        '}catch(e){}'
        // 3. IndexedDB
        'try{'
        'if(typeof IDBFactory!=="undefined"&&window.indexedDB){'
        'var _o=IDBFactory.prototype.open;'
        'var _dbMem={};'
        'var _mkReq=function(result,error){'
        'var r={readyState:"pending",result:undefined,error:error||null,'
        'onsuccess:null,onerror:null,onblocked:null,onupgradeneeded:null};'
        'setTimeout(function(){'
        'r.readyState="done";'
        'if(error){if(typeof r.onerror==="function")r.onerror({target:r,type:"error"});return;}'
        'r.result=result;'
        'if(typeof r.onsuccess==="function")r.onsuccess({target:r,type:"success"});'
        '},0);'
        'return r;};'
        'var _mkStore=function(name){'
        'if(!_dbMem[name])_dbMem[name]={};'
        'var s=_dbMem[name];'
        'return {'
        'get:function(k){return _mkReq(s[String(k)]);},'
        'put:function(v,k){if(typeof k==="undefined"&&v&&typeof v==="object"&&("id" in v))k=v.id;'
        's[String(k)]=v;return _mkReq(k);},'
        'add:function(v,k){if(typeof k==="undefined"&&v&&typeof v==="object"&&("id" in v))k=v.id;'
        'if(s.hasOwnProperty(String(k)))return _mkReq(undefined,new Error("ConstraintError"));'
        's[String(k)]=v;return _mkReq(k);},'
        'delete:function(k){delete s[String(k)];return _mkReq(undefined);},'
        'clear:function(){for(var p in s){if(Object.prototype.hasOwnProperty.call(s,p))delete s[p];}return _mkReq(undefined);}'
        '};};'
        'var _storeNames=[];'
        'var _ensureStore=function(n){'
        'n=String(n);'
        'if(_storeNames.indexOf(n)===-1)_storeNames.push(n);'
        'if(!_dbMem[n])_dbMem[n]={};'
        '};'
        'var _dropStore=function(n){'
        'n=String(n);'
        'delete _dbMem[n];'
        'var i=_storeNames.indexOf(n);'
        'if(i!==-1)_storeNames.splice(i,1);'
        '};'
        'var _mkStoreNamesObj=function(){return {'
        'contains:function(n){return _storeNames.indexOf(String(n))!==-1;},'
        'item:function(i){return _storeNames[i]||null;},'
        'get length(){return _storeNames.length;}'
        '};};'
        'var _mkDb=function(){return {'
        'close:function(){},'
        'get objectStoreNames(){return _mkStoreNamesObj();},'
        'createObjectStore:function(n){_ensureStore(n);return _mkStore(n);},'
        'deleteObjectStore:function(n){_dropStore(n);},'
        'transaction:function(names){'
        'var list=Array.isArray(names)?names:[names];'
        'for(var i=0;i<list.length;i++){_ensureStore(list[i]);}'
        'return {'
        'oncomplete:null,onerror:null,onabort:null,'
        'objectStore:function(n){_ensureStore(n);if(list.indexOf(n)===-1)list.push(n);return _mkStore(n);}'
        '};'
        '}'
        '};};'
        'IDBFactory.prototype.open=function(){'
        'try{return _o.apply(this,arguments);}catch(e){'
        'var req=_mkReq(_mkDb());'
        'setTimeout(function(){if(typeof req.onupgradeneeded==="function")req.onupgradeneeded({target:req,type:"upgradeneeded"});},0);'
        'return req;}};}'
        '}catch(e){}'
        // 4. history
        'try{'
        'if(typeof history!=="undefined"){'
        'var _rs=history.replaceState;'
        'history.replaceState=function(s,t,u){try{_rs.call(history,s,t,u);}catch(e){}};'
        'var _ps=history.pushState;'
        'history.pushState=function(s,t,u){try{_ps.call(history,s,t,u);}catch(e){}};}'
        '}catch(e){}'
        // 5. Keep windy "unlegal-embed" overlay hidden even if script toggles it
        'var _hideUE=function(){try{var n=document.getElementById("unlegal-embed");'
        'if(n){n.style.setProperty("display","none","important");'
        'n.setAttribute("aria-hidden","true");}}catch(e){}};'
        '_hideUE();setInterval(_hideUE,500);'
        // 6. API proxy rewriting for cross-origin API calls (Axios/fetch)
        'try{'
        'if(_proxyBase){'
        'var _rewriteApiUrl=function(u){try{u=String(u||"");'
        'if((u.indexOf("dir.aviapages.com")!==-1||u.indexOf("api.aviapages.com")!==-1)'
        '&&(u.indexOf("http://")===0||u.indexOf("https://")===0)){'
        'return _proxyBase+encodeURIComponent(u);'
        '}}catch(e){}return u;};'
        'if(typeof window.fetch==="function"){'
        'var _origFetch=window.fetch;'
        'window.fetch=function(r){if(typeof r==="string")r=_rewriteApiUrl(r);'
        'return _origFetch.apply(this,arguments);};'
        '}'
        'if(typeof XMLHttpRequest!=="undefined"){'
        'var _origOpen=XMLHttpRequest.prototype.open;'
        'XMLHttpRequest.prototype.open=function(method,url){'
        'if(typeof url==="string")url=_rewriteApiUrl(url);'
        'return _origOpen.apply(this,arguments);};'
        '}'
        'if(typeof window.axios!=="undefined"&&window.axios){'
        'var _origRequest=window.axios.request;'
        'if(typeof _origRequest==="function"){'
        'window.axios.request=function(cfg){if(cfg&&cfg.url)cfg.url=_rewriteApiUrl(cfg.url);'
        'return _origRequest.apply(this,arguments);};'
        '}'
        '}'
        '}'
        '}catch(e){}'
        // 7. Reduce known noisy errors in proxied opaque-origin mode
        'try{'
        'var _swallow=function(msg){msg=String(msg||"");'
        'return msg.indexOf("Unlegal embed")!==-1||'
        'msg.indexOf("IDBFactory")!==-1||'
        'msg.indexOf("gl-particles")!==-1;};'
        'var _prevOnError=window.onerror;'
        'window.onerror=function(m,s,l,c,e){'
        'if(_swallow(m)||(e&&_swallow(e.message))){return true;}'
        'if(typeof _prevOnError==="function"){return _prevOnError.apply(this,arguments);}'
        'return false;};'
        'window.addEventListener("unhandledrejection",function(ev){'
        'var r=ev&&ev.reason;var m=(r&&r.message)||r;'
        'if(_swallow(m)){ev.preventDefault();}});'
        '}catch(e){}'
        '}catch(_){}})();</script>'
        '<style $marker="1">#unlegal-embed{display:none!important}</style>';

    if (_headTag.hasMatch(html)) {
      return html.replaceFirstMapped(_headTag, (m) => '${m.group(0)}$script');
    }

    return '$script$html';
  }

  /// Detects HTML payloads that are known to break when rendered from a
  /// `data:` URL origin (for example Cloudflare challenge pages).
  ///
  /// Such pages generally require first-party origin semantics and should be
  /// opened directly in a browser tab/window instead of proxy-injected mode.
  static bool isLikelyProxyIncompatibleDocument(String html) {
    if (html.isEmpty) return false;
    return _proxyIncompatiblePageSignals.any(
      (pattern) => pattern.hasMatch(html),
    );
  }

  static String _extractHtmlFromPossibleJsonEnvelope(
    String rawBody, {
    Map<String, String>? headers,
  }) {
    final trimmed = rawBody.trim();
    final contentType =
        headers?['content-type']?.toLowerCase() ??
        headers?['Content-Type']?.toLowerCase() ??
        '';
    final isLikelyJson =
        contentType.contains('application/json') ||
        contentType.contains('text/json') ||
        trimmed.startsWith('{') ||
        trimmed.startsWith('[');

    if (!isLikelyJson) {
      return rawBody;
    }

    try {
      final decoded = json.decode(trimmed);
      final extracted = _extractHtmlCandidate(decoded);
      if (extracted != null && extracted.trim().isNotEmpty) {
        return extracted;
      }
    } catch (_) {
      // Not valid JSON envelope; keep original body.
    }

    return rawBody;
  }

  static String? _extractHtmlCandidate(dynamic payload) {
    if (payload is String) {
      return payload;
    }

    if (payload is Map) {
      const preferredKeys = [
        'contents',
        'content',
        'body',
        'html',
        'document',
        'response',
      ];

      for (final key in preferredKeys) {
        final value = payload[key];
        if (value is String && value.trim().isNotEmpty) {
          return value;
        }
      }

      final data = payload['data'];
      if (data is String && data.trim().isNotEmpty) {
        return data;
      }
      if (data is Map) {
        for (final key in preferredKeys) {
          final value = data[key];
          if (value is String && value.trim().isNotEmpty) {
            return value;
          }
        }
      }
    }

    return null;
  }

  static bool _shouldDecodeEntities(String value) {
    if (!value.contains('&')) return false;

    if (value.contains('&lt;html') ||
        value.contains('&lt;head') ||
        value.contains('&lt;body') ||
        value.contains('&#60;html') ||
        value.contains('&amp;lt;html')) {
      return true;
    }

    return !looksLikeHtml(value) &&
        (value.contains('&lt;') ||
            value.contains('&#60;') ||
            value.contains('&amp;lt;'));
  }

  static String _stripWrappingQuotes(String value) {
    if (value.length < 2) return value;
    final startsAndEndsWithDoubleQuote =
        value.startsWith('"') && value.endsWith('"');
    final startsAndEndsWithSingleQuote =
        value.startsWith("'") && value.endsWith("'");

    if (startsAndEndsWithDoubleQuote || startsAndEndsWithSingleQuote) {
      return value.substring(1, value.length - 1);
    }
    return value;
  }

  static String _decodeHtmlEntitiesOnce(String input) {
    if (!input.contains('&')) {
      return input;
    }

    final numericDecoded = input.replaceAllMapped(_numericEntityPattern, (
      match,
    ) {
      final token = match.group(1);
      if (token == null) return match.group(0)!;

      int? codePoint;
      if (token.toLowerCase().startsWith('x')) {
        codePoint = int.tryParse(token.substring(1), radix: 16);
      } else {
        codePoint = int.tryParse(token, radix: 10);
      }
      if (codePoint == null) return match.group(0)!;
      return String.fromCharCode(codePoint);
    });

    return numericDecoded.replaceAllMapped(_namedEntityPattern, (match) {
      final key = match.group(1);
      if (key == null) return match.group(0)!;
      return _namedHtmlEntities[key] ?? match.group(0)!;
    });
  }
}
