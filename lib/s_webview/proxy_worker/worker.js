/**
 * Minimal CORS proxy for SWebView on Cloudflare Workers.
 *
 * Usage with SWebView:
 *   SWebViewConfig(
 *     corsProxyUrls: ['https://<your-worker>.workers.dev/?url='],
 *   )
 *
 * Optional environment variable (in wrangler.toml or Cloudflare dashboard):
 *   ALLOWED_ORIGINS - comma-separated origins allowed to call this worker
 *                     (defaults to '*' when unset; set this in production).
 */
export default {
  async fetch(request, env) {
    const requestOrigin = request.headers.get('Origin');
    const reqUrl = new URL(request.url);
    const renderMode = reqUrl.searchParams.get('render');
    const { allowed: isOriginAllowed, corsOrigin } = evaluateOrigin(
      requestOrigin,
      request.headers.get('Referer'),
      renderMode === 'html',
      env?.ALLOWED_ORIGINS,
    );

    if (!isOriginAllowed) {
      return jsonError(403, 'Origin is not allowed', corsOrigin);
    }

    if (request.method === 'OPTIONS') {
      return new Response(null, {
        status: 204,
        headers: corsHeaders(corsOrigin),
      });
    }

    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return jsonError(405, 'Method not allowed', corsOrigin);
    }

    const targetRaw = reqUrl.searchParams.get('url');
    if (!targetRaw) {
      return jsonError(400, 'Missing ?url= query parameter', corsOrigin);
    }

    let targetUrl;
    try {
      targetUrl = new URL(targetRaw);
    } catch {
      return jsonError(400, 'Invalid target URL', corsOrigin);
    }

    if (targetUrl.protocol !== 'http:' && targetUrl.protocol !== 'https:') {
      return jsonError(400, 'Only http and https URLs are supported', corsOrigin);
    }

    if (isBlockedHost(targetUrl.hostname)) {
      return jsonError(403, 'Target host is not allowed', corsOrigin);
    }

    const upstreamHeaders = new Headers();
    const accept = request.headers.get('Accept');
    if (accept) upstreamHeaders.set('Accept', accept);
    upstreamHeaders.set(
      'User-Agent',
      request.headers.get('User-Agent') ||
        'Mozilla/5.0 (compatible; SWebViewProxy/1.0)',
    );

    try {
      const upstream = await fetch(targetUrl.toString(), {
        method: request.method,
        headers: upstreamHeaders,
        redirect: 'follow',
      });

      const responseHeaders = new Headers(upstream.headers);
      // Remove hop-by-hop / encoding headers that Workers re-frame automatically.
      responseHeaders.delete('content-encoding');
      responseHeaders.delete('content-length');
      responseHeaders.delete('transfer-encoding');

      for (const [k, v] of Object.entries(corsHeaders(corsOrigin))) {
        responseHeaders.set(k, v);
      }
      responseHeaders.set('Cross-Origin-Resource-Policy', 'cross-origin');
      responseHeaders.set('X-Final-Url', upstream.url || targetUrl.toString());

      const contentType = (upstream.headers.get('content-type') || '').toLowerCase();
      if (
        renderMode === 'html' &&
        request.method === 'GET' &&
        contentType.includes('text/html') &&
        typeof HTMLRewriter !== 'undefined'
      ) {
        // Strip framing restrictions so the iframe can render the worker URL directly.
        responseHeaders.delete('x-frame-options');
        responseHeaders.delete('content-security-policy');
        const finalUrl = upstream.url || targetUrl.toString();
        const rawResponse = new Response(upstream.body, {
          status: upstream.status,
          statusText: upstream.statusText,
          headers: responseHeaders,
        });
        return new HTMLRewriter()
          .on('head', {
            element(el) {
              el.prepend(`<base href="${escapeHtmlAttr(finalUrl)}">`, {
                html: true,
              });
            },
          })
          .transform(rawResponse);
      }

      return new Response(upstream.body, {
        status: upstream.status,
        statusText: upstream.statusText,
        headers: responseHeaders,
      });
    } catch (err) {
      return jsonError(
        502,
        `Upstream fetch failed: ${err?.message || 'unknown error'}`,
        corsOrigin,
      );
    }
  },
};

function escapeHtmlAttr(value) {
  return String(value)
    .replace(/&/g, '&amp;')
    .replace(/"/g, '&quot;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

function evaluateOrigin(requestOrigin, referer, isHtmlRender, allowedEnv) {
  if (!allowedEnv || allowedEnv.trim() === '*') {
    return { allowed: true, corsOrigin: '*' };
  }
  const allowed = allowedEnv
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  if (allowed.length === 0) {
    return { allowed: true, corsOrigin: '*' };
  }
  if (requestOrigin) {
    return {
      allowed: allowed.includes(requestOrigin),
      corsOrigin: allowed.includes(requestOrigin) ? requestOrigin : allowed[0],
    };
  }
  if (isHtmlRender && referer) {
    try {
      const refOrigin = new URL(referer).origin;
      if (allowed.includes(refOrigin)) {
        return { allowed: true, corsOrigin: refOrigin };
      }
    } catch {
      // Ignore malformed Referer
    }
  }
  return { allowed: false, corsOrigin: allowed[0] };
}

function corsHeaders(origin) {
  return {
    'Access-Control-Allow-Origin': origin,
    'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Accept, User-Agent',
    // Expose framing headers and X-Final-Url so SWebView can inspect them.
    'Access-Control-Expose-Headers':
      'X-Frame-Options, Content-Security-Policy, Content-Type, X-Final-Url',
    'Cross-Origin-Resource-Policy': 'cross-origin',
    'Vary': 'Origin',
  };
}

function isBlockedHost(hostname) {
  const host = hostname.toLowerCase();
  if (
    host === 'localhost' ||
    host.endsWith('.localhost') ||
    host.endsWith('.local') ||
    host === '0.0.0.0' ||
    host === '::1' ||
    host === '[::1]'
  ) {
    return true;
  }
  // Block private IPv4 ranges (10.0.0.0/8, 127.0.0.0/8, 169.254.0.0/16,
  // 172.16.0.0/12, 192.168.0.0/16).
  const ipv4 = host.match(/^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/);
  if (!ipv4) return false;
  const [, a, b] = ipv4.map(Number);
  return (
    a === 10 ||
    a === 127 ||
    (a === 169 && b === 254) ||
    (a === 172 && b >= 16 && b <= 31) ||
    (a === 192 && b === 168)
  );
}

function jsonError(status, message, origin) {
  return new Response(JSON.stringify({ error: message }), {
    status,
    headers: {
      'Content-Type': 'application/json',
      ...corsHeaders(origin),
    },
  });
}
