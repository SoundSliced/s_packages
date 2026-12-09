# S Packages

[![pub package](https://img.shields.io/pub/v/s_packages.svg?label=s_packages&color=blue)](https://pub.dev/packages/s_packages)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A comprehensive collection of **42 Flutter packages** designed to accelerate development with reusable UI components, utilities, and tools. Built for modern Flutter applications with Material Design 3 support.

![S Packages Example App](https://raw.githubusercontent.com/SoundSliced/s_packages/main/example/assets/example.gif)

If you want to see a better GIF for each of these sub packages, then find their individual package in pub.dev (eg. search for `s_button` and you will see it in more detail and clearer). 

NOTE: this `s_packages` package is the grouping of all of these, as a main repo  

## Core vs Full companion

- `s_packages` (this package): **lean/core-first** for better `flutter pub get`, hot reload, and IDE performance.
- `s_packages_full`: **convenience companion** that re-exports `s_packages` plus optional third-party ecosystem packages.

Choose `s_packages` for performance-sensitive apps, and `s_packages_full` when one-line convenience is preferred.

## 📦 What's Included

This unified package brings together 42 carefully crafted packages organized into 11 categories:

### 🎨 UI Components (19 packages)
- **[bubble_label](https://pub.dev/packages/bubble_label)** - Bubble-style labels for tags and badges
- **[s_animated_tabs](https://pub.dev/packages/s_animated_tabs)** - Smooth animated tab bars
- **[s_banner](https://pub.dev/packages/s_banner)** - Customizable notification banners
- **[s_button](https://pub.dev/packages/s_button)** - Advanced custom buttons
- **[s_context_menu](https://pub.dev/packages/s_context_menu)** - Right-click context menus
- **[s_disabled](https://pub.dev/packages/s_disabled)** - Disabled state management
- **[s_dropdown](https://pub.dev/packages/s_dropdown)** - Feature-rich dropdowns
- **[s_error_widget](https://pub.dev/packages/s_error_widget)** - Beautiful error displays
- **[s_expendable_menu](https://pub.dev/packages/s_expendable_menu)** - Expandable hierarchical menus
- **[s_future_button](https://pub.dev/packages/s_future_button)** - Async operation buttons
- **[s_ink_button](https://pub.dev/packages/s_ink_button)** - Ink ripple effect buttons
- **[s_liquid_pull_to_refresh](https://pub.dev/packages/s_liquid_pull_to_refresh)** - Liquid-style pull-to-refresh
- **[s_maintenance_button](https://pub.dev/packages/s_maintenance_button)** - Maintenance mode buttons
- **[s_modal](https://pub.dev/packages/s_modal)** - Modal dialog, sheet, custom, and snackbar system (interleaved with `pop_overlay` via `s_modoverlay` with activation-order layering, per-layer barrier handoff, and Escape key dismissal)
- **[s_standby](https://pub.dev/packages/s_standby)** - Loading state widgets
- **[s_toggle](https://pub.dev/packages/s_toggle)** - Toggle switches
- **[s_widgets](https://pub.dev/packages/s_widgets)** - Widget collection
- **[settings_item](https://pub.dev/packages/settings_item)** - Settings screen items
- **[ticker_free_circular_progress_indicator](https://pub.dev/packages/ticker_free_circular_progress_indicator)** - Ticker-free progress indicators

### 📋 Lists & Collections
- **[indexscroll_listview_builder](https://pub.dev/packages/indexscroll_listview_builder)** - Index-scrollable lists
- **[s_gridview](https://pub.dev/packages/s_gridview)** - Enhanced grid views

### ✨ Animations
- **[s_bounceable](https://pub.dev/packages/s_bounceable)** - Bounceable interactions
- **[s_glow](https://pub.dev/packages/s_glow)** - Glow effects
- **[shaker](https://pub.dev/packages/shaker)** - Shake animations
- **[soundsliced_tween_animation_builder](https://pub.dev/packages/soundsliced_tween_animation_builder)** - Custom tween builders

### 🧭 Navigation
- **[pop_overlay](https://pub.dev/packages/pop_overlay)** - Overlay management
- **[pop_this](https://pub.dev/packages/pop_this)** - Navigation utilities
- **[s_sidebar](https://pub.dev/packages/s_sidebar)** - Sidebar navigation


### 🌐 Networking
- **[s_client](https://pub.dev/packages/s_client)** - HTTP client utilities
- **[s_connectivity](https://pub.dev/packages/s_connectivity)** - Connectivity monitoring
- **[s_metar](https://pub.dev/packages/s_metar)** - METAR & TAF aviation weather parser and fetcher

### 🔄 State Management
- **[signals_watch](https://pub.dev/packages/signals_watch)** - Reactive signal watching
- **[states_rebuilder_extended](https://pub.dev/packages/states_rebuilder_extended)** - Extended state management

### ⌨️ Input & Interaction
- **[keystroke_listener](https://pub.dev/packages/keystroke_listener)** - Keyboard event handling

### 📐 Layout
- **[s_offstage](https://pub.dev/packages/s_offstage)** - Conditional rendering utilities

### 📱 Platform Integration
- **[s_webview](https://pub.dev/packages/s_webview)** - WebView integration

### 🛠️ Utilities
- **[post_frame](https://pub.dev/packages/post_frame)** - Post-frame callbacks
- **[s_screenshot](https://pub.dev/packages/s_screenshot)** - Screenshot capture
- **s_email_attachment** - Open a draft in the user's own mail app with an image ready to paste (web)
- **[s_time](https://pub.dev/packages/s_time)** - Time utilities
- **[soundsliced_dart_extensions](https://pub.dev/packages/soundsliced_dart_extensions)** - Dart extensions

### 📅 Calendar
- **[week_calendar](https://pub.dev/packages/week_calendar)** - Week-based calendars

## 🚀 Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  s_packages: ^9.2.1
```

Then run:

```bash
flutter pub get
```

### Dependency policy (v3+)

`s_packages` now focuses on shipping its own components and their required internals.

- It **does not** aim to re-export every third-party ecosystem package anymore.
- If your app directly uses a third-party package API (for example `google_fonts`, `toastification`, `webview_flutter`, etc.), add that package explicitly to your app's `pubspec.yaml`.

This keeps dependency graphs smaller and improves `flutter pub get`, hot reload, hot restart, and IDE analysis performance.

### Spreadsheet row groups

Pass `rowGroups` to opt in to full-width sticky group banners. Group IDs must
be unique and stable, and `rowGroupsStartIndex` plus the group row counts must
sum to `rowCount`; empty
groups can use `rowCount: 0`. Row and cell builders continue to receive
original data-row indices. Indexed navigation to a collapsed row targets its
group banner. When upcoming banners cannot fit below the current banner, they
move into a bounded, independently scrollable footer, leaving room for rows.
Set `rowGroupsStartIndex` to leave leading rows ungrouped, and
`collapsibleRowGroups: false` for non-interactive banners without collapse icons.

```dart
SSpreadsheet(
  rowCount: 23,
  columnCount: 1,
  cellBuilder: (context, row, column) => Text('Row $row'),
  rowGroups: const [
    SSpreadsheetRowGroup(id: 'atco', title: 'ATCO', rowCount: 20),
    SSpreadsheetRowGroup(id: 'atsa', title: 'ATSA', rowCount: 3),
    SSpreadsheetRowGroup(id: 'other', title: 'Other', rowCount: 0),
  ],
  // Load this set from application storage before building the sheet.
  collapsedRowGroupIds: collapsedIds,
  onRowGroupToggled: (id, collapsed) {
    setState(() {
      collapsedIds = {...collapsedIds};
      if (collapsed) {
        collapsedIds.add(id);
      } else {
        collapsedIds.remove(id);
      }
    });
    saveCollapsedIds(collapsedIds);
  },
)
```

Omit `collapsedRowGroupIds` for locally managed state and use each group's
`initiallyCollapsed` to choose its initial value. Controlled state takes
precedence over that initial value; persist IDs in the application, not the
spreadsheet.

### Material UI (v7+)

`s_packages` is built on [`package:material_ui`](https://pub.dev/packages/material_ui), which replaces the deprecated `package:flutter/material.dart`, and no longer re-exports Material. Import it yourself.

- **App on `package:material_ui`:** nothing else to do.
- **App still on `package:flutter/material.dart`:** the two libraries are separate class sets, so `s_packages` widgets cannot see your app's theme, `MaterialLocalizations` or `ScaffoldMessenger`. Wrap the app once with `SMaterialUiBridge` in `MaterialApp.builder`:

```dart
MaterialApp(
  theme: myTheme,
  builder: (context, child) => SMaterialUiBridge(child: child!),
  home: const HomePage(),
);
```

It maps your theme (colours, text, density and the common component themes) and provides `material_ui` localizations and a messenger for snack bars. Values that `s_packages` APIs take, such as `TimeOfDay` and `InputDecoration`, are `material_ui` types: `SMaterialUiBridge.mapInputDecoration` converts a decoration, and an app can take `TimeOfDay` from `material_ui` (`export 'package:flutter/material.dart' hide TimeOfDay;` plus `export 'package:material_ui/material_ui.dart' show TimeOfDay;`).

## 💡 Basic Usage

### Example 1: Using S Modal

```dart
import 'package:material_ui/material_ui.dart';
import 'package:s_modal/s_modal.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
      // Wrap your app with Modal builder
      builder: (context, child) => Modal.appBuilder(
        context,
        child,
        backgroundColor: Colors.black54,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('S Modal Example')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Modal.show(
              context: context,
              builder: (context) => Container(
                padding: EdgeInsets.all(24),
                child: Text('Hello from S Modal!'),
              ),
            );
          },
          child: Text('Show Modal'),
        ),
      ),
    );
  }
}
```

### Example 2: Using S Button

```dart
import 'package:material_ui/material_ui.dart';
import 'package:s_button/s_button.dart';

class ButtonExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SButton(
          onPressed: () {
            print('Button pressed!');
          },
          child: Text('Custom Button'),
          backgroundColor: Colors.blue,
          borderRadius: 12,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
    );
  }
}
```

**Bubble labels on hover:** a `BubbleLabelContent` passed to `SButton.bubbleLabelContent` also appears when the mouse hovers over the button for `showOnHoverAfter` (1 second by default). Pass `null` to turn hover off. The bubble leaves with the usual dismiss animation when the mouse exits. Hover works on web and desktop; long press still works everywhere.

### Example 3: Using Keystroke Listener

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:keystroke_listener/keystroke_listener.dart';

class KeyboardExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return KeystrokeListener(
      onKeyPressed: (KeyEvent event) {
        if (event is KeyDownEvent) {
          print('Key pressed: ${event.logicalKey.keyLabel}');
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Keystroke Listener')),
        body: Center(
          child: Text('Press any key'),
        ),
      ),
    );
  }
}
```

## 🎯 Advanced Usage

### Example 4: Combining Multiple Packages

```dart
import 'package:material_ui/material_ui.dart';
import 'package:s_modal/s_modal.dart';
import 'package:s_connectivity/s_connectivity.dart';
import 'package:s_future_button/s_future_button.dart';

class AdvancedExample extends StatelessWidget {
  Future<void> _submitData() async {
    // Simulate API call
    await Future.delayed(Duration(seconds: 2));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Advanced Example')),
      body: Column(
        children: [
          // Connectivity monitoring
          SConnectivity(
            onConnected: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Connected to internet')),
              );
            },
            onDisconnected: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('No internet connection')),
              );
            },
            child: Container(),
          ),
          
          // Future button with loading state
          SFutureButton(
            onPressed: _submitData,
            builder: (context, isLoading) {
              return ElevatedButton(
                onPressed: isLoading ? null : null,
                child: isLoading
                    ? CircularProgressIndicator()
                    : Text('Submit'),
              );
            },
          ),
        ],
      ),
    );
  }
}
```

### Example 5: Creating Animated UI

```dart
import 'package:material_ui/material_ui.dart';
import 'package:s_bounceable/s_bounceable.dart';
import 'package:s_glow/s_glow.dart';
import 'package:shaker/shaker.dart';

class AnimatedUIExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Animations')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Bounceable widget
            SBounceable(
              onTap: () => print('Bounced!'),
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Tap me!'),
              ),
            ),
            
            SizedBox(height: 24),
            
            // Glow effect
            SGlow(
              color: Colors.purple,
              child: Icon(Icons.star, size: 48),
            ),
            
            SizedBox(height: 24),
            
            // Shake animation
            Shaker(
              duration: Duration(milliseconds: 500),
              child: Text('Shake on error!'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## 📱 Running the Example App

This package includes a comprehensive example app with 47 interactive demos:

```bash
cd example
flutter pub get
flutter run -d chrome --wasm   # web: skwasm renderer (recommended)
flutter run                    # mobile / desktop
```

The example app features:
- 🔍 Search functionality to find packages
- 📂 Category-based organization
- 🎨 Material Design 3 UI
- 🌓 Light and dark theme support
- 📱 Interactive demos for each package

## 🌐 Web: use the skwasm renderer

On the web, `s_packages` runs noticeably smoother with Flutter's **skwasm**
(WebAssembly) renderer than with CanvasKit, especially `SSpreadsheet`,
`SGlow` and stacked overlays. Build or run with `--wasm`:

```bash
flutter run -d chrome --wasm
flutter build web --wasm
```

In debug web builds that use CanvasKit, `s_packages` prints a one-time
console tip recommending skwasm. It never runs in release, on mobile/desktop,
or under skwasm. To silence it:

```dart
void main() {
  SPackagesWebRenderer.adviseSkwasm = false;
  runApp(const MyApp());
}
```

`SPackagesWebRenderer.isSkwasm` and `SPackagesWebRenderer.isCanvasKit` are
also available if you want to branch on the active renderer.

### SWebView on Web

Browsers enforce `X-Frame-Options` and CSP `frame-ancestors` headers and
cannot bypass them from client code. `SWebView` ships with **no built-in
CORS proxy** (`SWebViewConfig.corsProxyUrls` defaults to `const []`). Sites
that allow framing load directly; sites that forbid framing require a
self-hosted proxy or opening in a new tab.

> **WASM (`skwasm`) vs. CanvasKit renderer limitation:** Multi-threaded
> `--wasm` (`skwasm`) deployments require **cross-origin isolation**
> (`COOP` + `COEP` headers), which restricts cross-origin `<iframe>`
> embedding more strictly than CanvasKit. `SWebView` marks iframes as
> `credentialless` (allowing uncredentialed loads in Chromium-based
> browsers) and falls back to `corsProxyUrls` on browsers without
> `credentialless` support (such as Safari and Firefox). Because
> `credentialless` omits cookies/auth and some sites or browsers still block
> embedded frames under `COOP` + `COEP`, users may need to open certain URLs
> in a **new browser tab** (via `SWebView`'s new-tab action) rather than
> embedding them inside `SWebView`.

A Cloudflare Worker is included in `lib/s_webview/proxy_worker/`:

```bash
cd lib/s_webview/proxy_worker
npx wrangler dev          # local dev on http://localhost:8787
# or deploy to your Cloudflare account:
npx wrangler login && npx wrangler deploy
```

Pass the worker URL to `SWebViewConfig(corsProxyUrls: ['https://<worker>/?url='])`
(or `--dart-define=SWEBVIEW_PROXY_URL=http://localhost:8787/?url=` for the
example app). See [lib/s_webview/proxy_worker/README.md](lib/s_webview/proxy_worker/README.md)
for production `ALLOWED_ORIGINS` setup.

## 🏗️ Project Structure

```
s_packages/
├── lib/                          # Main library exports
├── example/                      # Example application
│   ├── assets/
│   │   └── example.gif          # Demo GIF
│   └── lib/
│       ├── main.dart            # App entry point
│       ├── models/              # Data models
│       ├── screens/             # UI screens
│       └── widgets/             # Reusable widgets
├── bubble_label/                # Individual packages...
├── s_modal/
├── s_button/
└── ... (38 more packages)
```

## 🛠️ Development

### Prerequisites
- Flutter SDK >=3.0.0
- Dart SDK >=3.0.0

### Running Tests

```bash
flutter test
```

### Code Analysis

```bash
flutter analyze
```

### Formatting

```bash
dart format .
```

## 📚 Documentation

Each package includes its own documentation. Visit the individual package directories for detailed API documentation and usage examples.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Links

- [GitHub Repository](https://github.com/SoundSliced/s_packages)
- [Issue Tracker](https://github.com/SoundSliced/s_packages/issues)
- [pub.dev Package](https://pub.dev/packages/s_packages)

## ✨ Features

- ✅ 41 production-ready packages
- ✅ Material Design 3 support
- ✅ Light and dark theme compatibility
- ✅ Cross-platform (iOS, Android, Web, Desktop)
- ✅ Comprehensive example app
- ✅ Extensive documentation
- ✅ Active maintenance
- ✅ MIT licensed

## 📊 Package Stats

- **Total Packages**: 41
- **Categories**: 11
- **Example Demos**: 41+
- **Minimum Flutter Version**: 3.0.0
- **Minimum Dart Version**: 3.0.0

## 🙏 Acknowledgments

Developed and maintained by [SoundSliced](https://github.com/SoundSliced).

---

Made with ❤️ for the Flutter community
