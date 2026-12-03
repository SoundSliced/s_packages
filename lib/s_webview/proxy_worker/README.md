# SWebView Self-Hosted CORS Proxy (Cloudflare Worker)

Public CORS proxies rate-limit or shut down over time. Deploying this worker on Cloudflare's free tier gives `SWebView` a fast, reliable proxy under your control.

## Run locally (no Cloudflare account required)

```bash
cd lib/s_webview/proxy_worker
npx wrangler dev
```

Wrangler serves the worker at `http://localhost:8787`. Run the example app against it:

```bash
cd example
flutter run -d chrome --wasm \
  --dart-define=SWEBVIEW_PROXY_URL=http://localhost:8787/?url=
```

## Deploy to Cloudflare in 3 steps

```bash
cd lib/s_webview/proxy_worker
npx wrangler login
npx wrangler deploy
```

Wrangler prints your worker URL, e.g. `https://swebview-cors-proxy.<subdomain>.workers.dev`.

> **Important:** `ALLOWED_ORIGINS` defaults to `*` when unset, which makes the deployed worker an open proxy. Set `ALLOWED_ORIGINS` in `wrangler.toml` or the Cloudflare dashboard to a comma-separated list of your app's origins (for example `https://app.example.com,http://localhost:8080`) before deploying to production. Requests from unlisted origins are rejected with HTTP 403.

## Use in Flutter

Pass the worker URL (with `/?url=`) to `SWebViewConfig`:

```dart
SWebView(
  url: 'https://pub.dev',
  config: const SWebViewConfig(
    corsProxyUrls: [
      'https://swebview-cors-proxy.<subdomain>.workers.dev/?url=',
    ],
  ),
)
```

For worker-rendered mode (`iframe.src` pointing directly at the worker with `HTMLRewriter` injecting `<base>`), enable `useWorkerRenderedMode: true` on `SWebViewConfig` and pass `&render=html` or let `SWebView` append `render=html`.

## Example app

```bash
flutter run -d chrome --wasm \
  --dart-define=SWEBVIEW_PROXY_URL=https://swebview-cors-proxy.<subdomain>.workers.dev/?url=
```
