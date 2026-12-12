## 9.2.2

### Performance (`indexscroll_listview_builder`)

- The index registry no longer sizes itself to the highest index ever built. Built rows are stored in a sorted map with a reverse key lookup, so scrolling a 100k-row list costs the same memory as a 10-row list, unregistering a row that leaves the viewport is O(1) instead of a scan over every built index, and resolving an index for an unbuilt row is O(log n) instead of walking the registry.
- `IndexScrollListViewBuilder` drops a row's cached widget when the row is disposed. The cache previously kept every widget it had ever built, growing with the number of distinct indices visited rather than with the viewport.
- The builder no longer imports the `s_packages` barrel, removing a self-import cycle (it only needed `Timer` and `IndexedScrollTag`).
- Scrolling to a row that is not built yet animates to the estimated offset with a short hop (at most 150 ms), then plays the single alignment animation instead of two full-length ones. Up to three hops are attempted, aligned animations are skipped when the offset already matches, and offset estimates are no longer re-animated when they land where the list already is.

### Fixes (`indexscroll_listview_builder`)

- Scrolling to an unbuilt index no longer snaps back to the nearest built row when the estimate does not reveal the target: the list stays at the estimated offset instead of animating backwards.
- Row changes that arrive while a staggered removal or delayed insertion is in flight are replayed when that diff settles instead of being dropped, so the list no longer shows stale rows until the next `itemCount` change.
- `IndexedScrollTag` re-registers when its `scrollKey` changes; previously the widget kept the key it was created with.
- `onScrolledTo` (and `IndexedScrollController.programmaticScrollIndex`) is no longer emitted for an index that `setIndexMapping` maps to no list slot, so callers are not told a position was reached when nothing scrolled.
- An empty list no longer requests index `-1` from `indexToScrollTo`/`numberOfOffsetedItemsPriorToSelectedItem`, and scrolling through a controller that has been disposed is a no-op instead of touching a disposed notifier.

### Enhancements (`indexscroll_listview_builder`)

- `IndexedScrollController.alignmentPolicy` and `scrollToIndex(alignmentPolicyOverride:)` now work. As in Flutter's `ScrollPosition.ensureVisible`, `explicit` always aligns the row, `keepVisibleAtStart` only scrolls when the row's leading edge is before the viewport start, and `keepVisibleAtEnd` only when its trailing edge is past the viewport end. The default remains alignment-always (`explicit`), which preserved the previous behaviour of every existing controller.
- `IndexedScrollTag` gained an optional `onDisposed` callback (used internally by the builder's cache).
- Corrected documented defaults: controller `duration` is 500 ms, `endOfFramePasses` 6 and `maxFramePasses` 12; `scrollToIndex`'s `maxFrameDelay`/`endOfFrameDelay` defaults are 12 and 6.

## 9.2.1

- `SEmailAttachment.composeWithImage` no longer hangs when the browser leaves the clipboard write unsettled - measured on Safari 27.2 with the document unfocused, where the promise neither resolved nor rejected. The wait is now bounded at 3 seconds and a timeout returns `false`, so the caller's fallback runs instead of waiting forever. Chromium rejects immediately in the same situation; both browsers copy normally when the page is focused.

## 9.2.0

### New (`s_email_attachment`)

- `SEmailAttachment.composeWithImage` copies a PNG to the clipboard and opens a `mailto:` draft in the user's own mail app in the same tap; the user pastes the image (⌘V / Ctrl+V) into the draft, where it becomes a real `image/png` part. Returns `false` when the image could not be copied so the app can fall back (for example to a download). Call it from the tap handler before any `await`. Web only; a no-op elsewhere.
- `SEmailAttachment.mailtoUri` builds RFC 6068 `mailto:` URIs (`%20` for spaces, `%0D%0A` for line breaks).
- `SEmailAttachment.canCopyImage` reports whether image clipboard writes are available.

## 9.1.1

- `SSpreadsheet.rowGroupsStartIndex` allows ungrouped leading rows before the first sticky banner, preserving original row indices and existing grouping behavior.

## 9.1.0

### Enhancements and fixes

- `SSpreadsheet` supports optional sticky, collapsible row groups, including empty groups. Stable group IDs and controlled collapse state let applications persist their choices; row builders and indexed navigation retain data-row indices. Upcoming banners use a scrollable footer when they cannot fit in the viewport.
- `SDropdown` displays the selected item's `customItemsNamesDisplayed` label in its closed header, falling back to the value when no label is supplied.

## 9.0.1

### Fixes (`SDropdown`)

- Prevented a `RenderFlex` right-overflow in `SDropdown`'s header when rendered inside narrow constraints with an active selection and `showClearButton: true`. Compact headers (`maxWidth < 80`) now scale down the trailing clear button + divider + chevron cluster via `FittedBox(fit: BoxFit.scaleDown)` instead of overflowing.

## 9.0.0

### Breaking & Behaviour Changes (`s_webview`)

- **Removed dead public CORS proxies**: `SWebViewConfig.corsProxyUrls` now defaults to `const []` (no built-in proxy), and `corsproxy.io` key helpers / `isJsonEnvelopeProxyBase` were removed. Configure `corsProxyUrls` with your own proxy (see `lib/s_webview/proxy_worker/`) when embedding sites that forbid framing.
- **`srcdoc` loading & document-only proxying**: Proxied pages on web now load via `iframe.srcdoc` with a restricted `sandbox` (omitting `allow-same-origin`) instead of base64 `data:` URLs, and sub-resources resolve directly via `<base href>` without rewriting resource URLs through the proxy.
- **Compatibility script & detection fixes**: Fixed the syntax error in `injectProxyCompatibilityScript`, removed `history.replaceState` from incompatible-page detection, matched `knownRestrictedDomains` by exact/subdomain host, parsed CSP `frame-ancestors` directly, decoded proxy responses as UTF-8 by default, merged probe + fetch into a single request, and added `X-Final-Url` / `Cross-Origin-Resource-Policy` support to `proxy_worker/worker.js`.
- **Reliability & Phase 2/3 enhancements**: Added stale-load token guards, abortable parallel proxy racing (8 s default timeout), iframe `load` progress/finished events on web, `Wrap` toolbar layout to prevent narrow-width overflow, `postMessage` link interception for proxied pages, and optional `useWorkerRenderedMode` (`HTMLRewriter`).
- **WASM (`skwasm`) cross-origin isolation & iframe embedding limits**: Flutter Web's `--wasm` (`skwasm`) renderer requires `COOP` + `COEP` cross-origin isolation, which restricts cross-origin `<iframe>` embedding more strictly than the CanvasKit renderer. `SWebView` sets the `credentialless` attribute on iframes (supported in Chromium, though without cookies/credentials) and routes through `corsProxyUrls` on browsers without `credentialless` support (such as Safari/Firefox); sites that still refuse framing or require credentials under `--wasm` may need to be opened in a new browser tab rather than embedded in `SWebView`.

### Enhancements & Fixes (`s_modoverlay`, `STweenAnimationBuilder`, `SDropdown`, `BubbleLabel`, Web)

- **Synchronized `s_modoverlay` barrier, blur & content animations**: Replaced `TweenAnimationBuilder` / `addPostFrameCallback` entry delays in `PopOverlay` (`_DismissBarrier`, `_FramedPopupEntryTransition`) and `Modal` (`_InterleavedModalBarrier`, `DialogModal`) with `STweenAnimationBuilder` so barrier color, optional `BackdropFilter` blur, and popup/dialog content all start on VSync frame 0 and animate in lockstep (`320 ms` `Curves.easeOutCubic` in / `280 ms` `Curves.easeOut` out for pops and dialogs; `200 ms` `easeOutCubic` in / `fastEaseInToSlowEaseOut` out for sheets), with stable widget trees so toggling tap ownership never aborts an active fade.
- **VSync-locked `STweenAnimationBuilder` & `TweenAnimationBuilder` migration**: Upgraded `STweenAnimationBuilder` to drive frames via `SchedulerBinding.scheduleFrameCallback` (native display refresh rate including 120 Hz, no `TickerProvider` assertions), respect `TickerMode.valuesOf(context).enabled` for auto-pause/resume, support smooth `end`-only retargeting, and skip idle frames when `begin == end`. Replaced all remaining `TweenAnimationBuilder` usages in `s_packages` with `STweenAnimationBuilder`.
- **`SDropdown` alignment & header UX**: Expanded dropdown items now default to `Alignment.centerLeft` (`itemAlignment`, with `TextAlign.left` resolved automatically even under centered `DefaultTextStyle` ancestors). The header trailing area now always keeps the animated dropdown chevron visible alongside the compact clear (`×`) button when a selection is active so the widget remains unmistakably a dropdown.
- **`BubbleLabel` animation polish**: Smoother default show/dismiss animation: the bubble now fades, scales (from 0.9, anchored at its tip) and rises into place, and the dismiss animation mirrors it, with all effects running together instead of a delayed fade. Default `showCurve` is now `Curves.easeOutCubic` and `dismissCurve` is `Curves.easeInCubic`, with matching `animationDuration` on the background overlay fade.
- **Web `skwasm` renderer advisor & example app updates**: Added `SPackagesWebRenderer` (`adviseSkwasm`, `isSkwasm`, `isCanvasKit`) to recommend `--wasm` on CanvasKit debug web builds, plus new example screens (`s_material_ui_bridge`, `s_switcher`, `s_sync_scroll_controller`) and expanded regression tests across subpackages.
- **Additional subpackage fixes & performance improvements**:
  - `pop_this`: Guarded overlay calls against detached widget trees (`WidgetsBinding.instance.isRootWidgetAttached`), ensured `OverlayInterleaveManager` installation, and hardened timer/controller lifecycle cleanup.
  - `s_offstage`: Fixed transition/loading timer cancellation and callback lifecycle handling on state updates and disposal.
  - `s_gridview`: Cached chunked rows (`_rebuildChunks`) and handled empty-list states cleanly without rebuilding chunks on every frame.
  - `s_switcher` & `s_time`: `SSwitcher` now derives surface/border colors from `Theme.of(context).colorScheme`; `TimeInput` properly tracks externally-provided `FocusNode` ownership and `TextInputFormatter`s; `TimeSpinner` derives default colors/styles cleanly.
  - `s_sync_scroll_controller`: Added `_topologyVersion` tracking and safe attached-position offset syncing across dynamically added/removed scroll controllers.
  - `s_connectivity` & `s_client`: Fixed `SConnectivity` custom snackbar / notifier lifecycle; `SClient` closes previous HTTP client instances on re-init and strips body-specific headers on redirects/bodyless requests.
  - `s_universal_html` & `s_screenshot`: Migrated `window_behavior_impl_browser.dart` to `dart:js_interop` / `package:web` (`dart2wasm`-compatible) and updated web screenshot helpers.
  - `s_glow`, `s_liquid_pull_to_refresh`, `s_animated_tabs`, `s_banner`, `s_bounceable`, `s_button`, `s_context_menu`, `s_disabled`, `s_error_widget`, `s_expendable_menu`, `s_future_button`, `s_ink_button`, `s_maintenance_button`, `s_material_ui_bridge`, `s_sidebar`, `s_spreadsheet`, `s_standby`, `s_toggle`, `s_widgets`, `settings_item`, `shaker`, `signals_watch`, `ticker_free_circular_progress_indicator`, `keystroke_listener`, `post_frame`, `indexscroll_listview_builder`, `states_rebuilder_extended`, `week_calendar`, and `soundsliced_dart_extensions`: Theme-aware color/style fallbacks, timer/listener disposal fixes, `DateFormat` caching (`week_calendar`), empty-list handling (`states_rebuilder_extended`), and `dart2wasm`/analyzer cleanups.

## 8.0.9

### Fixes & Enhancements (`s_modoverlay`)

- **Non-destructive interleaved restacking**: `OverlayInterleaveManager` now uses minimal positional `OverlayState.insert(..., below: ...)` updates instead of detaching and re-inserting every `OverlayEntry` when a new layer is added or removed. Lower `PopOverlay` and `Modal` subtrees keep their mounted `State` (focus, scroll offsets, animations, local timers), permanently removed entries are properly disposed, `BuildContext.mounted` is checked before overlay lookup, and `markNeedsBuild()` only runs on affected entries.
- **Individual per-layer dismiss barriers with smooth cross-fade handoff**: Each `PopOverlay` and `Modal` (dialog, sheet, custom) keeps its own dismiss barrier directly behind its content and registers `hasBarrier`, `isVisible`, and `isExiting` metadata with `OverlayInterleaveManager`. Single-active-dimming ownership (`visualBarrierOwnerLayerId` / `tapBarrierOwnerLayerId`) immediately hands off visual dimming to the next eligible layer below when the topmost layer begins exiting, smoothly fading out the exiting barrier while fading in the lower barrier. Non-barrier external layers (`s_dropdown`, `s_context_menu`, `bubble_label`, `pop_this`, `s_widgets`) and hidden pops no longer steal barrier ownership.
- **Unified activation-order layering**: `PopOverlay.addPop` refreshes `activationOrder` at show time (including when re-showing hidden pops), `bringToFront` / `sendToBack` update `activationOrder` for both `PopOverlay` and `Modal`, `_sortPopList` and `_sortDialogStack` align with interleaved activation order, `Modal.latestActivationOrder` includes stacked sheets and custom modals, and `ModalLifecycleEvent` forwards `activationOrder` to `ModOverlayLifecycleEvent`.
- **Interleaved Escape key support**: `EscapeKeyHandler` (and `PopOverlay._overlayAreaKey`) are now active in interleaved mode, and pressing Escape dismisses whichever dismissible `PopOverlay` or `Modal` is topmost in activation order without leaking to lower layers or swallowing Escape when no overlay is open.
- **Scoped cleanup & state isolation**: `Modal.dismissAll()` now clears `_sheetStackNotifier`, `_sideSheetController`, and dismissing-ID notifiers and unregisters only modal-owned interleaved layers instead of tearing down active `PopOverlay` or external layers. Idle cleanup in `Modal` and `PopOverlay` is similarly scoped to modoverlay prefixes.

## 8.0.8

### Fixes

- `SSpreadsheetZoomControls` no longer overflows in a slot narrower than its controls. The row is scaled down to fit (`FittedBox`), as the scroll buttons are in 8.0.7. This removes the 106 px RenderFlex overflow in the scheduler's zoom controls at a 200 px width.

## 8.0.7

### Fixes

- `SSpreadsheetHorizontalScrollButtons` no longer overflows when its slot is narrower than the two default buttons (about 60 px). The pair is scaled down to fit (`FittedBox`). Slots wide enough keep the spread-out layout, and a custom `buttonBuilder` keeps its original layout. This removes a 31 px RenderFlex overflow in the scheduler grid at a 320 px phone width.

## 8.0.6

### Enhancements

- `SSideBarItem` accepts an optional `identifier`. It is exposed as the semantics `identifier` of the item, so automation and agent tooling can address a sidebar item by a stable name. It has no visual effect when omitted.

## 8.0.5

### Enhancements

- `BubbleLabelContent` now accepts optional `borderColor`, `borderWidth`, `borderRadius`, and `contentPadding` parameters. When `borderColor` is provided, `BubbleLabel` paints the rounded bubble body and its bottom-center pointy tip as a single continuous filled and stroked speech-bubble path so the border wraps seamlessly around both the bubble and its tip.

## 8.0.4

### Fixes

- `PopOverlay` `FrameDesign` containers, header/bottom bars, cancel/success/info/close buttons, and non-template popup wrappers read `Theme.of(context).colorScheme` (`surface`, `surfaceContainer`, `surfaceContainerHigh`, `outlineVariant`, `onSurface`, `onSurfaceVariant`) instead of hardcoded light colours, while still honouring explicit `frameColor`, `titleBarColor`, and `bottomBarColor` overrides.
- `WeekCalendar` day numbers, weekday headers, month navigation buttons, `"Today"`, `"Prev Month"`, `"Next Month"`, and the header date picker dialog read `Theme.of(context).colorScheme` so dark and light themes remain legible without changing the public API.
- `SDropdown` defaults (`SDropdownDecoration.defaultFor`) derive `closedFillColor`, `expandedFillColor`, borders, chevrons, clear icon, and header/hint/item text styles from `Theme.of(context).colorScheme` when not explicitly overridden.

## 8.0.3

### Fixes

- `PopThis` toasts and popups, `BubbleLabel` (background and bubble), the `SContextMenu` menu, and the keyboard "Done" accessory (`KeyboardOverlay`) register their layers with `OverlayInterleaveManager` instead of inserting bare `OverlayEntry`s into the root overlay. They are ordered with modoverlay layers, so they can no longer be drawn underneath them. The public API is unchanged.

## 8.0.2

### Fixes

- The `WeekCalendar` header date picker opens as a `Modal` dialog instead of a Flutter route, so it stacks above an open modoverlay popup. Picking a day selects it; Cancel and a tap outside close it.
- `SMaintenanceButton`'s confirmation is a `Modal` dialog instead of a Flutter route. Confirm runs `onTap`; Cancel does not.
- `SDropdown` registers its menu with `OverlayInterleaveManager` instead of inserting a bare `OverlayEntry`. A menu opened inside a modoverlay dialog or pop could end up under a later modoverlay layer, and a snackbar shown while it was open threw Flutter's "LeaderLayer anchor must come before FollowerLayer" assertion. The public API is unchanged.
- Snackbars are shown with `Modal.showSnackbar` instead of `ScaffoldMessenger`: the `BuildContext.showSnackBar` / `showErrorSnackBar` extension, `SErrorWidget`'s copy action, `KeystrokeListener`'s visual debug, and the web `SWebView` JavaScript `Toaster` channel. These need `Modal.appBuilder` in the app's `MaterialApp.builder`, as the dialogs above do; without it they do not show.

## 8.0.1

### Fixes

- `Glow2` no longer mutates a path after drawing it. On the skwasm web renderer (Chromium builds of Flutter web with WASM) this freed the path's native object while it was still in use, which corrupted renderer memory and froze the page when `glowCount` was 2 or more. The glow now draws a copy of the path each time; the look is unchanged.

## 8.0.0

### Breaking changes

- `BubbleLabelContent.showOnHover` (`bool`) is replaced by `showOnHoverAfter` (`Duration?`, default `Duration(seconds: 1)`). The old flag was never read, so it had no effect. `showOnHover: true` no longer compiles; remove it or use `showOnHoverAfter`.
- `copyWith` cannot set `showOnHoverAfter` to `null` (a `null` argument keeps the current value). Pass `null` to the constructor instead.

### New

- Bubble labels show on mouse hover on every platform with a mouse (web, macOS, Windows, Linux), not only on web. The bubble appears once the mouse has hovered over the widget for `showOnHoverAfter`, and leaves with the usual dismiss animation when the mouse exits. Pass `null` to turn hover off. On web without the long-press flag, a `null` delay falls back to long press.
- Touch input does not trigger hover. Long press keeps working alongside hover.

## 7.0.0

**Built on `package:material_ui`.** Flutter 3.47 deprecates `package:flutter/material.dart` in favour of `package:material_ui`; every `s_packages` library now uses `material_ui` (and `cupertino_ui`), so the package passes static analysis with no deprecation and takes the latest `calendar_date_picker2` and `new_loading_indicator`.

### Breaking changes

- `s_packages.dart` and `s_packages_extra1.dart` no longer re-export `package:flutter/material.dart`. Import `package:material_ui/material_ui.dart` (or, while migrating, `package:flutter/material.dart`) yourself.
- `s_packages` widgets read the `material_ui` theme, localizations and `ScaffoldMessenger`. An app whose `MaterialApp` comes from `package:flutter/material.dart` must wrap it with the new `SMaterialUiBridge` (see below), or the widgets use default colours, `calendar_date_picker2` asserts `No MaterialLocalizations found` and snack bars do not show.
- Types in `s_packages` APIs are the `material_ui` ones: `TimeOfDay` (`TimeSpinner`, `TimeInput`, the `TimeOfDay` extensions), `InputDecoration` (`TimeInput.inputDecoration`) and so on. A `package:flutter/material.dart` value is a different type: convert it (`SMaterialUiBridge.mapInputDecoration`), or take `TimeOfDay` from `material_ui` app-wide.
- `calendar_date_picker2` 3 → 4 and `new_loading_indicator` 2 → 4 (re-exported by `s_packages_extra2.dart`). `LoadingIndicator.pause` is gone upstream in favour of `LoadingIndicatorController`; `SLoadingIndicator.pause` still works and now drives a controller.

### New

- `SMaterialUiBridge`: wrap a `package:flutter/material.dart` app once, in `MaterialApp.builder`, so `s_packages` widgets get a `material_ui` theme mapped from the app's (colours, text, density and the common component themes: buttons, input decoration, tooltip, dialog, card, chip, divider, scrollbar, text selection), `material_ui` and `cupertino_ui` localizations for the current locale, and a `ScaffoldMessenger` with a transparent `Scaffold`, which is also the `Material` that ink and text fields need. `SMaterialUiBridge.mapLegacyTheme` and `SMaterialUiBridge.mapInputDecoration` are public for one-off conversions. Theme extensions are not carried over.

### Fixes

- `WeekCalendar` with a custom `startingDay` (for example Monday-start weeks) in local mode (`isUtc: false`): days are now built from calendar dates instead of 24-hour steps, so a daylight-saving change no longer shifts a cell to 23:00 of the previous day (it made 26 October 2026 unselectable in Europe/London). This resolves the known issue listed in 6.0.0. Tested in Europe/London, America/New_York, Australia/Sydney and UTC.

## 6.0.1

- **Fix: compiles on Flutter 3.47.x again.** 6.0.0 dropped `import 'package:flutter/rendering.dart' show ScrollCacheExtent;` from `IndexScrollListViewBuilder` as unnecessary, which is only true on Flutter 3.50+; on 3.47.x the build failed with `Couldn't find constructor 'ScrollCacheExtent.pixels'`. The import is back. Verified with Flutter 3.47.9 (analyze, tests, a dependent app's web build) and 3.50.

## 6.0.0

**Wasm-compatible.** The package now builds with `flutter build web --wasm` (dart2wasm + skwasm) and passes pub.dev's Wasm check: no web build reaches `dart:io`, `dart:isolate` or `s_universal_html`'s simulated DOM any more.

### Breaking changes

- `s_packages_extra1.dart` no longer re-exports `package:universal_io/io.dart`. Import it directly if you used `File`, `Platform`, `HttpClient` etc. through `s_packages`.
- `s_packages_extra1.dart` re-exports `package:desktop_webview_window` only where `dart:io` exists (it is desktop-only and imports `dart:isolate`). On the web the export is empty.
- `s_webview`: `createWindowsController`, `createMacOSController` and `createLinuxController` are no longer exported to web builds; `initializeWindowsWebView`, `initializeMacOSWebView` and `initializeLinuxWebView` are no-ops there.
- `s_screenshot`: the exported `File` is `dart:io`'s `File` on native platforms and a small placeholder type on the web (it was `universal_io`'s).
- Minimum SDKs: Dart 3.13.5 and Flutter 3.47.7, required by `dart_helper_utils` 7.
- `dart_helper_utils` (re-exported by `s_packages_extra2.dart`) moves from 6.x to 7.x. It renames many helpers (old names stay as deprecated aliases until 8.0) and changes some calendar and number semantics: for example `startOfDay`, `dateOnly` and `addMonths` now return UTC for a UTC receiver, and day arithmetic follows calendar days across daylight-saving changes. See its [changelog](https://pub.dev/packages/dart_helper_utils/changelog).

### Fixes

- `SContextMenu.preventBrowserContextMenu` no longer touches a DOM. It used to listen on `s_universal_html`'s simulated document, which is not the browser page, so it never had an effect; Flutter's web engine already cancels the browser menu over the app canvas. It is now an explicit no-op (same behaviour). Call `BrowserContextMenu.disableContextMenu()` yourself to also suppress the browser menu over text fields.
- `s_screenshot` on the web now downloads the file through the real page (`package:web`); it used to write into the simulated DOM.
- `s_webview` on the web: `openInNewTab` and `applyIframeFilter` now act on the real page (`package:web`) instead of the simulated DOM.
- `s_client`: `downloadToFile` with the http backend keeps `dart:io` behind a conditional import; behaviour is unchanged.
- `EscapeKeyHandler`: removed a web fallback that was never attached.

### Dependencies

- Upgraded: `dart_helper_utils` ^7.0.0, `desktop_webview_window` ^0.4.3, and every other dependency to its latest compatible release.
- Deliberately held: `calendar_date_picker2` stays on ^3.0.0 and `new_loading_indicator` on ^2.0.0. Their latest majors are built on `package:material_ui`, so in an app whose `MaterialApp` comes from `package:flutter/material.dart` they cannot find its theme or localizations (`calendar_date_picker2` 4 asserts `No MaterialLocalizations found`; `new_loading_indicator` 4 falls back to default colours).

### Known issue

- `WeekCalendar` in local mode (`isUtc: false`) with Monday-start weeks: the test `local today and callback stay local (Monday weeks)` fails on a machine whose time zone changed clocks on 25 October 2026 (e.g. Europe/London). It fails on 5.6.3 too; UTC mode is unaffected.

## 5.6.3

- **Fix: `WeekCalendar` now allows selecting the current UTC day in UTC mode when the local date is still yesterday.**
  - Derive today's calendar fields from the UTC clock before truncating to midnight, and share that calculation with the Today button and header popup.
  - Generate UTC day cells in both week layouts and compare date bounds in the same calendar mode. Local mode (`isUtc: false`) retains its existing date semantics.
  - Widget regression tests cover UTC today versus tomorrow, both week layouts, the Today button, inclusive date bounds and local mode.

## 5.6.2

- **Fix: `IndexScrollListViewBuilder` no longer throws `RangeError` when the row count shrinks while rows are still animating out** — the crash reported through `SSpreadsheet` (whose `rowKeyBuilder` / `rowHeightBuilder` / `cellBuilder` serve the rows) on logout/login and on callsign filtering.
  - Cause: an `AnimatedList` keeps a removed row's slot until that row's removal has played, and staggered removals fire over several frames. During that window the widget still built those slots, so it called the caller's `itemBuilder` / `itemKeyBuilder` with an index that no longer exists in the caller's (`itemCount`-sized) data.
  - Fix: the package keeps the row it last built for each slot and replays that widget for an index outside `[0, itemCount)`, instead of calling the caller's builders with a stale index. The exit animation is preserved — the exiting row still shows what it showed before it shrank away — and rows that were never built collapse to nothing.
  - Affects every consumer with row animations on, including `SSpreadsheet` (`enableRowAnimations`, on by default).
  - New regression test in `test/indexscroll_listview_builder_test.dart` shrinks 20 rows to 18 mid-animation and asserts no exception is thrown.

## 5.6.1

- **Fix: `IndexScrollListViewBuilder` no longer disposes a row's `AnimationController` twice on Flutter web** (`AnimationController.dispose() called more than once`, thrown from `AnimatedList.insertItem`'s completion — once per row that was animating).
  - Cause: a structural reset (more than 30% of the row keys changed) replaced the internal `AnimatedList` by giving it a new `GlobalKey`, which disposed the old `AnimatedListState` immediately. Flutter web does not flush microtasks between `onBeginFrame` and `onDrawFrame`, so a row animation that completed on that frame's tick still had its completion callback queued when the build disposed the list; `dispose()` disposed the controller, then the queued callback disposed it again.
  - Fix: the replaced list is kept mounted for one more frame, offstage and with tickers muted, so the queued callbacks run against a live list, and it is dropped on the next frame when nothing can complete. Rows, layout and the reset behaviour are unchanged.
  - Affects every consumer with row animations on, including `SSpreadsheet` (`enableRowAnimations`, on by default).
  - New regression test `test/indexscroll_listview_builder_test.dart` replays the web frame ordering.

## 5.6.0

- **Dependency refresh: all direct pub dependencies upgraded to their latest major versions.**
  - `assorted_layout_widgets`: `^12.12.1` → `^13.1.0`
  - `new_loading_indicator`: `^1.2.2` → `^2.0.0`
  - 23 transitive packages re-resolved to their latest compatible versions.
- Both upgraded packages are re-exported from `s_packages_extra1.dart`, so consumers pick up the new major versions through the package surface automatically.

## 5.5.7

- **New: `SSpreadsheet` can zoom.** `SSpreadsheet.zoom` (plus `zoomController`,
  `minZoom` / `maxZoom`, `onZoomChanged` and `enableZoomGestures`) lays the sheet
  out at `viewport / zoom` and paints it at `zoom`, so the whole grid — fixed
  column header, row headers, cells — magnifies together, and zooming out
  reveals more rows and columns instead of shrinking the sheet into a corner.
  Content keeps its natural dimensions throughout: `rowHeightBuilder` and
  `columnWidthBuilder` are never asked for scaled sizes, so only the *amount
  visible* changes and a cell builder's own layout is untouched.
  - **Opt-in and non-breaking.** `enableZoomGestures` defaults to `false`, and
    the viewport hands its child straight through at `zoom == 1.0`, the default
    — no existing consumer changes layout, scrolling or hit testing. Zoom
    keyboard shortcuts are merged in only for zoom-enabled sheets, never into
    the shared default shortcut set.
  - **`SSpreadsheetZoomController`** — a `ValueNotifier<double>` holding the
    factor together with the policy around it: 50%–200%, `step` 0.10 per
    `zoomIn` / `zoomOut` press, `wheelStep` 0.05 per `zoomByWheelNotches`, and
    `reset()` back to `defaultZoom` (100%). `setZoom` clamps and returns whether
    anything changed, so a caller can drive it straight from a wheel stream
    without guarding the ends of the range. Ownership follows
    `SSpreadsheetHorizontalSyncController`: a caller-supplied controller is only
    listened to and never disposed, a self-created one is disposed with the
    sheet. Deliberately not persisted — a fresh start is 100%.
  - **`SSpreadsheetZoomViewport`** — the primitive the above is built from,
    exported so any layer that shares the sheet's coordinate space (an overlay
    positioned from the same row/column dimensions, a HUD pinned to the grid)
    can be scaled by exactly the same amount and stay aligned. Returns its child
    unwrapped at `zoom == 1.0` and under unbounded constraints.
  - **`SSpreadsheetZoomControls`** — a ready-to-use − / % / + control bound to a
    controller: the two buttons disable at the end of the range they would
    cross, and tapping the percentage (even at 100%, so the readout never looks
    broken) returns to 100%. A `builder` renders the three parts in the host
    app's own visual language.
  - **Gestures.** Ctrl/Cmd + wheel zooms *anchored under the pointer*: the row
    and column beneath the cursor stay put, by re-seating the vertical indexed
    offset and the horizontal sync owner's offset once the new layout has
    settled. A trackpad pinch arrives as the same modified scroll stream, so one
    handler covers both; a wheel with no modifier keeps scrolling the sheet.
  - **Keyboard.** New `ZoomInIntent` / `ZoomOutIntent` / `ResetZoomIntent` in
    `keystroke_listener`, bound to Ctrl/Cmd + '=' / '+' / '-' / '0' with HUD
    labels, delivered through the existing keystroke listener — so they
    additionally need `enableKeystrokes`. This Flutter version has no logical
    key for the keypad's '-', so zoom out is the main-row '-' alone.
  - **Coordinates.** `SSpreadsheetState.hitTest` is now zoom-aware while keeping
    its contract of widget-box coordinates: a factor `z` is mapped back into the
    sheet's logical space internally, so existing callers need no change.
    `visibleRowIndices` was already logical-space and needed nothing.
    **`buildExport` / `exportSize` deliberately ignore zoom** — an export is
    always the sheet at 100% at its natural dimensions, so a PDF or a screenshot
    never inherits an on-screen factor.
  - Tests: `test/s_spreadsheet_zoom_test.dart`; demo: the Advanced tab of
    `example/lib/screens/examples/s_spreadsheet_example_screen.dart`.

## 5.5.6

- **Fix: `OverlayInterleaveManager` could re-insert an entry that was already in
  the target `Overlay`** — the restack in `_syncEntries` decided which of its
  entries to detach by reading `OverlayEntry.mounted`, which only turns true once
  the `Overlay` rebuilds and mounts the entry widget. An entry registered earlier
  in the *same* frame therefore reported `mounted == false` while it was in fact
  already in the overlay's entry list, so the sweep skipped its removal and the
  insert that followed added it a second time — `The specified entry is already
  present in the target Overlay` in debug, a duplicated entry in the list in
  release. Two layer changes inside one frame is the ordinary case (a snackbar
  landing while a pop/modal layer is added or removed), so ordinary flows could
  hit it. Detachment is now driven by `_insertedIds`, the ids this manager has
  actually inserted, with `entry.mounted` kept as a second condition for an entry
  left attached to a stale overlay; the same bookkeeping also releases an entry
  that is unregistered before the Overlay ever built it, which previously stayed
  in the overlay rendering stale content. Regression tests:
  `test/s_modoverlay_interleave_test.dart`.
- `OverlayState.rearrange` was considered instead of remove-and-reinsert, and
  rejected: it asserts on an entry that still belongs to another (possibly
  disposed) overlay, and without an explicit `below` it moves every foreign entry
  above ours, changing the stacking the manager exists to decide.

## 5.5.5

- **New: `SSpreadsheet.buildExport` / `SSpreadsheet.exportSize`** — a
  non-virtualised, non-interactive rendering of the sheet for bounded exports.
  `buildExport` lays out every column and the requested `rowIndices` (all rows
  by default, supplied order preserved) at their natural dimensions, reusing the
  live `cellBuilder`, `rowHeaderBuilder`, `columnHeaderBuilder` and
  `cornerBuilder` without mounting scroll controllers, selection wrappers or row
  animations. `exportSize` returns the matching logical `Size`, so a caller can
  hand both to a screenshot pass. Out-of-range indices throw `RangeError`.
  Purely additive: the live widget's build path is unchanged.
- **New: `SSpreadsheetState.visibleRowIndices`** — the indices of every row
  intersecting the current vertical viewport, partially visible rows included
  and independent of horizontal scrolling. Empty until the scroll controller has
  clients; read it after row insertion/extent animations have settled.
- **New: `SScreenshot.captureWidget`** — renders a detached widget tree at an
  explicit logical size and returns PNG bytes, so content larger than the screen
  can be captured in full. Theme, localisation, text direction and media
  settings are inherited from the supplied `BuildContext`; ticker animations are
  disabled. Output is bounded by `maxPixelDimension` and `maxPixels` and the
  whole image is scaled down proportionally when a limit is hit — never cropped.
  The image, element tree, focus manager and render pipeline are disposed on
  both success and failure. Callers must supply complete, non-scrolling content:
  a lazy list is not made capturable by enlarging it.

## 5.5.4
- `universal_html` legacy package removed, now only keeping the `s_universal_html` better and fuller package

## 5.5.3

- **Fix: `SSpreadsheet` horizontal scroll metrics went stale after a resize**
  - `SSpreadsheetHorizontalSyncController` was only ever fed from a strip's
    `initState` post-frame callback and its scroll listener. A resize changes
    `maxScrollExtent` *without moving the offset*, so neither fired and the
    published metrics kept describing the old viewport — leaving
    `SSpreadsheetHorizontalScrollButtons` (and anything else bound to the
    controller) disabled over content that had become scrollable, or enabled
    over content that no longer was, until the user happened to scroll.
  - Each horizontal strip now also listens for `ScrollMetricsNotification` —
    the signal a `Scrollable` dispatches exactly when viewport or content
    dimensions change — and re-reads its own controller. Reports are coalesced
    to at most one post-frame flush per strip per frame; no timers, no polling.
    Notifications whose `metrics.axis` is not horizontal (a vertical scrollable
    nested inside a cell) are ignored.
- **Fix: the published `ScrollController` could be a disposed body row**
  - Every strip reports, and the column header *and* each mounted, virtualised
    body row each own a controller from the shared sync group. Last-writer-wins
    meant `value.controller` could end up being a row that later scrolled out
    of view and disposed its controller.
  - The controller now elects a single owner: the column header when there is
    one (it is never virtualised), otherwise the first live body strip. A live
    body owner is not swapped for another interchangeable body row, so
    ownership does not churn. Strips register on mount and unregister
    immediately before disposing their controller, so ownership moves on while
    the remaining strips are still usable.
- **Fix: `value` was replaced on every report, even an identical one**
  - `update` always built a fresh metrics object, so an unchanged tuple still
    notified every listener. Publication is now skipped when offset, extent and
    controller identity are all unchanged — controller identity is part of the
    comparison, so a *replacement* strip reporting the same numbers still
    propagates. A settled layout no longer emits a notification loop.
- **Fix: `animateToStart`/`animateToEnd` could act on a detached controller**
  - Both now verify the controller is live and has content dimensions, read the
    extent from the live `ScrollPosition` rather than the published snapshot (so
    a scroll issued right after a resize lands on the *current* end), and
    tolerate the strip being torn down mid-animation.
- **New: `SSpreadsheetHorizontalSyncController.refresh()`**
  - Re-reads the owning strip and republishes on demand, for hosts that resize
    the spreadsheet through a route the notification does not cover.
- **Fix: `canScrollRight` treated remaining == threshold as not scrollable**
  - `offset < (maxScrollExtent - threshold)` is a strict comparison, so a
    host that passes `threshold: 1` over 1 px of hidden content (or the
    default `100` over exactly 100 px) still saw the right arrow disabled.
    Remaining distance is now compared inclusively (`remaining >= threshold`
    and `remaining > 0`).
- No breaking API changes. `update`, the `SSpreadsheetHorizontalMetricsChanged`
  typedef and `SSpreadsheetHorizontalScrollButtons.activationThreshold` (still
  defaulting to `100`) are unchanged; hosts that need a tighter boundary keep
  passing their own threshold.

## 5.5.2

- **`SSpreadsheet` gains `rowHeaderTapSplashColor`/`columnHeaderTapSplashColor`**
  - New optional params (both default to `Colors.transparent`, matching prior behavior)
    controlling the splash/hover color of `enableTapToSelectRowHeader`/
    `enableTapToSelectColumnHeader`'s tap target. Pass `null` to fall back to
    `SInkButton`'s own default visible ripple, or any color to match your header's theme —
    so a header that wants visible tap feedback no longer needs to hand-roll its own
    `SInkButton` wrapper just to get one, on top of what `enableTapToSelect*Header` already
    provides.

## 5.5.1

- **Fix: `SSpreadsheet.enableTapToSelectRowHeader`/`enableTapToSelectColumnHeader` could be
  silently blocked by the header's own content**
  - The tap catcher was placed as a same-level `Stack` sibling *behind* whatever
    `rowHeaderBuilder`/`columnHeaderBuilder` rendered. A `Stack`'s hit test stops at the
    first (topmost) child whose subtree claims the tap — so any non-interactive content in
    front of the catcher that happened to hit-test positively could swallow the tap before
    it ever reached the catcher underneath, making the header effectively untappable.
  - Fixed by wrapping the header content in the tap target as its *ancestor* instead of a
    sibling (the same structure a hand-written `SInkButton`-wrapped header already used
    safely). The tap target is `translucent`, so interactive descendants (e.g. a lock icon
    button inside the header) still win their own bounds as before.
  - No API changes.

## 5.5.0

- **`SSpreadsheet` gains built-in row/column selection + dimming**
  - New `SSpreadsheetSelectionController`: tracks a selected row and/or column by
    opaque identity key (via the new `columnKeyBuilder`, mirroring the existing
    `rowKeyBuilder`) rather than by raw index, so a selection survives row
    filtering/reordering that shifts indices. Defaults to `exclusive: true`
    (selecting one axis clears the other); pass `exclusive: false` to allow both
    at once.
  - New `SSpreadsheet` params: `selectionController`, `columnKeyBuilder`,
    `dimUnselectedOpacity` (opt-in — defaults to `1.0`, i.e. off),
    `dimAnimationDuration`, `enableTapToSelectRowHeader`,
    `enableTapToSelectColumnHeader`, `onRowHeaderSelected`,
    `onColumnHeaderSelected`, `onSelectionCleared`, `onCellTap`.
  - When enabled, `SSpreadsheet` automatically dims every header/cell outside
    the selected row/column, wires up tap-to-select on headers, and — via a
    `TapRegion` group per row/column key — clears the selection when the user
    taps anywhere outside the selected row/column (another cell, another
    header, or outside the grid entirely). Callers no longer need to hand-roll
    any of this (opacity computation, `TapRegion` groupIds, outside-tap
    deselection) themselves.
  - Fully backward compatible: all new params default to no-ops/disabled, so
    existing `SSpreadsheet` usages are unaffected.

## 5.4.1

- **`TimeInput` no longer shows an "Empty" validation error for an intentionally empty field**
  - When `isEmptyWhenTimeNull` is `true`, an empty field represents a valid null time
    (e.g. a cleared filter), not an invalid one. The internal validator now skips the
    "Empty" error in that case while still validating malformed non-empty input.
  - Previously, any consumer that kept a `TimeInput` empty after the user tapped out
    (rather than falling back to a default value) would see a persistent "Empty" error
    message under the field.

## 5.4.0

- **`SInkButton` now has a built-in `TapRegion`**
  - New optional params: `tapRegionObjectId` (→ `TapRegion.groupId`), `tapRegionEnabled`,
    `tapRegionBehavior`, `onTapOutside`, `onTapInside`, `onTapUpOutside`, `onTapUpInside`,
    `consumeOutsideTaps`, `tapRegionDebugLabel` — mirroring `TapRegion`'s own constructor
    1:1, with `TapRegion`'s own defaults. Callers no longer need to manually nest a
    `TapRegion` inside an `SInkButton`'s `child` to detect taps outside the button (e.g.
    to auto-collapse an expanded panel).
  - Fully backward compatible: all new params default to no-ops, so existing usages are
    unaffected.
  - `SButton` and `SExpandableHandles` — the other public widgets that wrap `SInkButton`
    as their entire tap surface — now expose and forward the same params.

## 5.3.11

- **`s_client` GET/HEAD/bodyless DELETE fix**
  - `SClient` no longer sends a `Content-Type` header on requests with no body
    (`get`, `head`, and `delete` when called without a `body`). Previously
    `defaultHeaders` (`application/json`) was merged in unconditionally, which
    turns an otherwise CORS-simple request into one that triggers a preflight
    (OPTIONS) round-trip on web — and some servers (e.g. Google Apps Script
    web app endpoints) don't handle that preflight, causing the request to fail
    silently on web.
  - POST/PUT/PATCH and DELETE-with-body are unaffected: their Content-Type is
    still resolved from headers/defaults as before.

## 5.3.10

- **`s_banner` measurement fix**
  - Removed child instance identity comparison in `SBanner.didUpdateWidget` to avoid
    spurious `_childSize` resets when the parent rebuilds with a new but size-identical
    child instance. This prevents ribbon flicker (e.g. 'Pending ATC') when the
    containing widget updates (selection changes, context menu opens, etc.).
  - Added post-frame re-measure logic when `isActive` becomes true and size isn't known.

- Disabled wrapper gesture handling no longer leaks an unintended semantic tap action (disabled controls remain non-tappable to assistive technologies)


## 5.3.9
- **`s_future_button` upgraded**
  - Added new customization parameters:
    - `labelStyle` for custom label text styling (merged with the default bold white style)
    - `successColor`, `errorColor`, `successIcon`, `errorIcon` for completion-state visuals
    - `semanticsLabel` for explicit accessibility naming
  - Improved lifecycle behavior:
    - Added update handling so changes to `label`, `labelStyle`, and `icon` are reliably reflected while mounted
    - Added stable animated content identity updates to avoid stale content through transitions
  - Improved idle content composition:
    - Supports icon-only, label-only, and icon+label rendering when both are provided
  - Hardened async and interaction flow:
    - Prevents concurrent double-tap execution while an async action is active
    - Starts async work immediately on accepted tap (no dependency on animation completion timing)
    - Added mounted/disposal/operation guards around delayed success/error/reset/callback paths
  - Improved semantics and enabled-state behavior:
    - Loading/disabled states are reflected via semantic state values and enabled flags
    - Disabled `SFutureButton` now forwards a null internal callback to reflect a true non-interactive state
  - Example updates:
    - Updated `SFutureButton` example to demonstrate `labelStyle`, icon+label composition, and custom success visuals
  - Added focused lifecycle regression coverage:
    - New `test/s_future_button_lifecycle_test.dart` verifies label/style updates, content composition, completion customization forwarding, single-flight async behavior, disposal safety, and semantics

- **`s_disabled` accessibility fix**

## 5.3.8
- **`s_switcher` upgraded**
  - **breaking change** Renamed `valueText` to `value`. 
  - **breaking change** converted widget to `StatefulWidget`: To ensure that `SSwitcher` catches changes to the `value` parameter automatically during its lifecycle 

## 5.3.7
- **`states_rebuilder_extended` — zero-rebuild listener extensions for `Injected`**:
  - Added `addSideEffectListener(VoidCallback)` → returns a disposer `VoidCallback`. Invokes the callback on every `notify()` without triggering widget rebuilds. Built on `addObserver(isSideEffects: true)`.
  - Added `addListener(VoidCallback)` / `removeListener(VoidCallback)` — `ValueNotifier`-compatible API so `Injected` instances can be used as drop-in replacements for `ValueNotifier` without changing listener registration code. Uses an `Expando`-backed registry to track disposers per instance.
  - Both extensions are zero-rebuild: the callback runs directly via the side-effects listener path, never through `OnBuilder` / widget rebuilds. Ideal for high-frequency updates like edge-triggered auto-scroll.

## 5.3.6
- upgraded dependencies


## 5.3.5
- **`s_spreadsheet` — coordinate-to-grid hit-test API**:
  - Made `_SSpreadsheetState` public as `SSpreadsheetState` so callers can use `GlobalKey<SSpreadsheetState>`.
  - Added `SSpreadsheetHitResult` class with row/column indices, progress within hit cell (`rowProgress`, `columnProgress`), visibility context booleans (`isFirstVisibleRow`, `isLastVisibleRow`, `canScrollUp`, `canScrollDown`, `isFirstVisibleColumn`, `isLastVisibleColumn`, `canScrollLeft`, `canScrollRight`), and total counts (`totalRows`, `totalColumns`).
  - Added `hitTest(double viewportLocalX, double viewportLocalY, double viewportWidth, double viewportHeight)` method to `SSpreadsheetState` — maps a viewport-local position to a grid cell with full visibility context for edge-triggered auto-scroll.
  - Exported `SSpreadsheetState` and `SSpreadsheetHitResult` from `s_spreadsheet` library barrel.

## 5.3.4
- **`s_webview` upgraded**:
  - **Visual Dark Mode on Web (CSS Filter)**: Added a new `darkMode` configuration parameter. On Flutter Web, this dynamically applies a CSS `invert(1) hue-rotate(180deg)` filter to the underlying iframe element by recursively traversing the DOM and Shadow roots. For pages loaded via CORS proxy, it injects a custom stylesheet to re-invert image, video, canvas, and picture elements to preserve their natural colors. On desktop platforms, it sets native webview brightness.
  - **Custom Proxy Headers**: Updated `SWebViewConfig` with `proxyHeaders` support to send custom HTTP headers (such as authorization bearer tokens) to private/secure CORS proxies.
  - **Premium Fallback UI & builders**: Added a customizable `fallbackBuilder` callback. If a page fails to load (iframe blocks, proxy issues) and no builder is specified, SWebView renders a built-in premium Card UI informing the user and providing direct "Retry with Proxy" and "Open in New Tab" actions.
  
- **`s_sidebar` upgraded**:
  - **Modernized UI/UX**: Converted items to a stateful widget to support smooth scale and padding shift animations on hover.
  - **Section Headers & Dividers**: Added `SSideBarItem.header(...)` and `SSideBarItem.divider()` to group items under styled, uppercase, muted headers.
  - **Custom Indicators & Decorations**: Added `SideBarIndicatorStyle` supporting `pill`, `leftLine`, `rightLine`, or `none`, and allowed custom backgrounds via `selectedItemDecoration` and `unselectedItemDecoration`.
  - **Redesigned Collapse Toggles**: Added `SideBarMinimizeButtonStyle` supporting a sleek bottom row button (`bottomRow`), an overlapping floating edge toggle (`floating`), and the original legacy arrow.
  - **Header & Footer Slots**: Added collapsible custom `header` and `footer` parameters to host widgets like user profile cards that transition gracefully when minimized.


## 5.3.3
- **`s_switcher` updated**:
  - updated the UI Layout

## 5.3.2
- **`s_spreadsheet` updated**: debugprints removed

## 5.3.1
- **`s_spreadsheet` updated**: quick fix made to autofocus of KeystrokeListener

## 5.3.0
- **`s_spreadsheet` upgraded**
  - **Keyboard Shortcuts Support**: Added comprehensive keystroke support to the spreadsheet via the new `enableKeystrokes` parameter (disabled by default for backwards compatibility).
  - **Custom Shortcuts & Actions**:
    - Introduced `keystrokeShortcuts` for mapping custom `ShortcutActivator`s to `Intent`s.
    - Added `keystrokeActionHandlers` to bind intent types to `VoidCallback` handlers.
    - Exposed `includeDefaultKeystrokeShortcuts` (default `true`) to enable/disable built-in defaults (Escape, Ctrl+S, Ctrl+Z, Ctrl+Y, Ctrl+A, Ctrl+C, Ctrl+V, Ctrl+X, Ctrl+/, F1), with automatic platform modifier adaptation (Meta on macOS, Control elsewhere).
  - **Visual HUD Overlay**: Added `keystrokeHudBuilder` and `keystrokeHudDuration` (default 1s) to show a temporary overlay of the triggered shortcut, using `keystrokeActionLabels` to map intent types to human-readable action labels.
  - **Focus & Refocus Management**:
    - Added `keystrokeFocusNode` for external focus node injection.
    - Added `keystrokeRequestFocusOnInit` (default `true`) to request autofocus on initialization.
    - Introduced `shouldPauseKeystrokes` callback to pause shortcut detection and refocus, allowing descendant text input fields/search bars to acquire exclusive keyboard access.
    - Implemented web-specific focus forcing on pointer down (`onPointerDown` Listener) to reliably prime the DOM `<input>` element connection in web browsers.
  - **Diagnostics**: Added `keystrokeDebugLogs` (default `false`) to print key events to console for debugging.

## 5.2.3
- `s_switcher` new supackage
  - A widget that displays and sets a value with decrement (-) and increment (+) buttons.
    It is composed of a prefix widget (title or custom prefix), 
    a value widget (text or custom value widget), and a suffix widget (suffix text or custom suffix).

## 5.2.2
- `s_context_menu` updated to ensure some async algorithms were protected with a `mounted` check

## 5.2.1
- `meta` dependency downgraded due to `flutter_test` constraints

## 5.2.0
- `s_packages` pub dependencies upgraded

## 5.1.9
- **`indexscroll_listview_builder` upgraded**
  - **Structural reset detection for filtered data**: Added `_shouldForceAnimatedListReset` heuristic that detects when filtering or bulk data changes produce a substantially different set of rows (>30% key turnover). In such cases the `AnimatedList` is fully recreated via `_resetAnimatedList` for correct data binding instead of attempting key-based diffing against stale widgets.
  - **Improved declarative vs imperative scroll coexistence**: New `_isHandlingProgrammaticScroll` and `_hasRebuiltSinceProgrammaticScroll` flags prevent the declarative `indexToScrollTo` auto-restore from fighting with programmatic `controller.scrollToIndex()` calls. The auto-restore now only triggers on truly external rebuilds, not the immediate callback-driven rebuild.
  - **`_isDiffInProgress` guard**: Prevents `_applyKeyBasedAnimatedListDiff` from running while a staggered removal or delayed insertion is in progress, avoiding desync with the `AnimatedList`'s internal state.
  - **`scrollCacheExtent` optimization**: Both `AnimatedList` and `ListView.builder` now use `ScrollCacheExtent.pixels(500)` for better scroll cache performance.

- **`s_spreadsheet` upgraded**
  - Updated to leverage the enhanced `IndexScrollListViewBuilder` improvements above (structural reset detection, improved scroll coexistence, and scroll cache optimization) for the vertical body and horizontal per-row strips.
  - Exposed `addAutomaticKeepAlives` (default `false`) to control whether body rows are kept alive during scrolling.

## 5.1.8
- **`indexscroll_listview_builder` upgraded**
  - Added built-in row insert/remove animations by optionally using an internal `AnimatedList` (enabled by default via the new `enableRowAnimations` parameter).
  - New `itemKeyBuilder` parameter: supply stable keys (e.g. database IDs or timestamps) so `AnimatedList` can correctly track and animate items whose indices change (filtering, reordering, etc.). Falls back to index-based keys when omitted.
  - New staggered removal behavior (`staggerRowRemovals`, default `true`): when multiple rows are removed at once (common during filtering), removals now animate sequentially from bottom to top, producing a natural "list shortens upward" effect. Total stagger span is capped by the new `maxStaggerDuration` (default 300 ms, individual delays ≤ 100 ms).
  - Added `rowAnimationDuration` (default 400 ms) and `rowAnimationCurve` (default `Curves.easeOutCubic`) for full control over insert and remove animation timing and feel.
  - All existing features (indexed scrolling via `IndexedScrollController`, auto-scroll, scrollbars, declarative `indexToScrollTo`, etc.) continue to work when row animations are enabled.
  - The previous 5.1.7 `shrinkWrap` / unbounded viewport fix for `AnimatedList` is included.

- **`s_spreadsheet` upgraded**
  - Exposed the new row animation controls from the underlying `IndexScrollListViewBuilder`:
    - `enableRowAnimations` (default `true`)
    - `rowKeyBuilder` (maps to `itemKeyBuilder` for stable row identity)
    - `rowAnimationDuration`
  - Rows now animate in/out when `rowCount` changes (e.g. live filtering or dynamic data sets) while preserving accurate `IndexedScrollController` scrolling.

## 5.1.7
- **'indexscroll_listview_builder fixed**
  - shrinkWrap: needsShrinkWrap added to the AnimatedList, to fix unbounded ViewPort layout issues


## 5.1.6
- **'indexscroll_listview_builder upgraded**
  - internally uses `AnimatedList` to allow animations when list changes (adding, removing, or new list)

## 5.1.5
- **'s_spreadsheet upgraded**
  - `SSpreadsheet` can now scroll to an exact row via `IndexedScrollController.scrollToIndex()`, making scrolling accurate regardless of variable row heights, dynamic content, or changes to row sizing.
    - replaced both `ListView.builder` widgets inside `SSpreadsheet` (vertical body and horizontal per-row strips) with `IndexScrollListViewBuilder`, added `verticalIndexedController` (`IndexedScrollController?`) as the sole vertical scrolling interface (removing the now-redundant `verticalController` parameter), and re-exported `IndexedScrollController` from the library export file.

## 5.1.4
- **`s_time` 's `TimeInput` widget updated**
  - **Cursor Positioning**
    Both overwrite and backspace now use `_positionAtDigitSlot` consistently, which maps a 0-based digit slot index to its formatted-text offset. The unused `_positionAfterDigitCount` method was removed.

## 5.1.3
- **`keystroke_listener` updated**
  - Fixed three issues in the KeystrokeListener: removed unmodified single-key shortcuts (BACKSPACE, ENTER, arrow keys, SPACE, TAB) from _defaultShortcuts so they propagate to child text fields instead of being consumed by Shortcuts; added shouldSuppressAutoRefocus callback to gate the aggressive focus-stealing only when the scheduler's pause is active; and wrapped the visual debug SnackBar in a try-catch to prevent crashes when no Scaffold ancestor exists. 

## 5.1.2
- **`keystroke_listener` updated**
  - Modified `_handleFocusChange()` in `KeystrokeListener` to only suppress refocus when shouldSuppressAutoRefocus returns true, to stop aggressively stealing focus back from child TextField/TimeInput widgets bug that occured even when keystroke detection was paused — if a descendant in the focus tree has primary focus (_effectiveFocusNode.hasFocus is still true), it no longer calls requestFocus() to steal it back, which was defeating the scheduler's keystroke-pause mechanism.

## 5.1.1

- **`s_time`**
  - `TimeInput` given a `RoleFocusNode` optional param

## 5.1.0
- **New internal fork: `s_sync_scroll_controller`**
  - **What it is:** a low-level synchronization utility for coordinating multiple `ScrollController`s so they move together as one logical scroll surface.
  - **What it is for:** split/linked scrolling layouts (e.g., spreadsheet-style UIs, frozen columns/headers, mirrored panes, and synchronized dashboards).
  - Added a maintained in-repo subpackage: `lib/s_sync_scroll_controller/`.
  - Forked and modernized synced-scroll internals for current Flutter usage patterns.
  - Added explicit `SyncScrollControllerGroup.dispose()` lifecycle handling.
  - Hardened offset handling with stable last-known offset behavior when no clients are attached.
  - Improved peer hold/link lifecycle handling for multi-position/controller churn scenarios.

- **`s_spreadsheet` migrated to internal sync engine**
  - **What it is:** a high-level spreadsheet/table widget built for large datasets with synchronized horizontal behavior across rows.
  - **What it is for:** rendering data-grid-like experiences with configurable headers/cells, smooth coordinated scrolling, and external control hooks for richer UX.
  - Replaced external `package:sync_scroll_controller/sync_scroll_controller.dart` usage with `package:s_packages/s_sync_scroll_controller/s_sync_scroll_controller.dart`.
  - Added proper disposal of the horizontal sync group in `SSpreadsheet` state lifecycle.
  - Introduced `SSpreadsheetHorizontalMetrics` and `SSpreadsheetHorizontalSyncController` for external horizontal state/control.
  - Added `SSpreadsheetHorizontalScrollButtons` helper widget for built-in left/right scrolling controls.
  - Added `horizontalSyncController` parameter on `SSpreadsheet` for external orchestration.

- **Package surface and dependency updates**
  - Exported `s_sync_scroll_controller` from `s_packages.dart`.
  - Removed external `sync_scroll_controller` dependency from `pubspec.yaml`.

- **Example app updates**
  - Added a new `s_spreadsheet` example screen with:
    - a **Basic** tab (core spreadsheet usage)
    - an **Advanced** tab (dynamic row/column sizing, metrics reporting, rendering toggles, and behavioral controls)
  - Wired the new example into the registry and home package list.

## 5.0.0
- **`keystroke_listener` keyboard handling overhaul:**
  - Refactored `KeystrokeListener` to use Flutter's `Actions` + `Shortcuts` pipeline as the primary dispatch path, while still exposing raw key-down events via `onKeyEvent`.
  - Added `shortcuts` to inject screen-specific `ShortcutActivator -> Intent` mappings.
  - Added `includeDefaultShortcuts` to optionally disable built-in bindings and run in fully custom shortcut mode.
  - Expanded `actionHandlers` behavior so caller-provided custom intent types are registered and invokable without extra manual wiring.
  - Added safer focus lifecycle management for owned vs injected `FocusNode` instances, including listener cleanup and reconfiguration in `didUpdateWidget`.

- **Behavior updates / migration notes:**
  - Shortcut resolution is now intentionally extensible: caller-provided `shortcuts` are merged after defaults, so app-level overrides take precedence.
  - Key-down events continue to bubble (`KeyEventResult.ignored`) so ancestor `Shortcuts`/`Actions` can still react.

- **Testing:**
  - Added regression coverage for caller-defined custom shortcut intents and callback dispatch in `test/keystroke_listener_test.dart`.

## 4.9.0
- **`s_modoverlay` centralized lifecycle hooks:**
  - Added a new public lifecycle coordinator in `mod_overlay_lifecycle.dart` so apps can observe overlay creation and dismissal globally, without wiring every `PopOverlay.addPop(...)` or `Modal.show(...)` call individually.
  - Added `ModOverlay.onInit`, `ModOverlay.onDismiss`, `ModOverlay.dispatchInit(...)`, `ModOverlay.dispatchDismiss(...)`, and `ModOverlay.clearLifecycleHooks()`.
  - Added the new event model `ModOverlayLifecycleEvent` plus `ModOverlayLifecycleSource` so callbacks receive consistent metadata such as `id`, `semanticId`, source, modal type/position, stack level, activation order, and visibility.

- **`pop_overlay` lifecycle bridging:**
  - `PopOverlay.addPop(...)` now dispatches the global init hook.
  - Re-showing an existing invisible pop and refreshing an already visible pop also dispatch the global init hook.
  - `removePop(...)`, `dismissPop(...)`, `replacePop(...)`, `removeMultiplePops(...)`, and `clearAll()` now dispatch the global dismiss hook when an overlay is actually dismissed.
  - Avoided emitting a fake dismiss event during initial creation when `shouldStartInvisible` is used.

- **`s_modal` lifecycle bridging:**
  - Bridged existing modal lifecycle events into the new `ModOverlay` global lifecycle flow.
  - Extended `ModalLifecycleEvent` with `semanticId` so modal events carry richer identity metadata.
  - Modal creation now dispatches `ModOverlay.onInit`, and modal dismissal now dispatches `ModOverlay.onDismiss`.

- **`signals_watch` updated for `signals` / `signals_flutter` `^7.0.0`:**
  - Kept API compatibility while aligning internals with the v7 stack.
  - Optimized lifecycle callback dispatch by caching callback invokers instead of repeatedly probing callback signatures at runtime.
  - Reduced per-build allocations in multi-signal mode by reusing internal value buffers.
  - Improved widget update lifecycle handling when callback wiring or watched signal sources change at runtime.
  - Updated selective observer logging to avoid misleading "previous value" output.

- **Testing:**
  - Added regression coverage for global lifecycle hooks across both popup and modal flows, including `PopOverlay.addPop`, `PopOverlay.dismissPop`, `Modal.show(id: ...)`, and `Modal.dismissById(...)`.
  - Added `signals_watch` regression tests for v7 migration behavior, including zero-arg `onValueUpdated` callbacks and runtime source-signal switching.

## 4.8.1
- **`s_bounceable`** no longer using GestureDetector widget internally to handle single, double and long taps --> using the Listener widget instead, for better compatibility with desktop (using mouse) devices on flutter web platform

## 4.8.0
- **`s_bounceable`**
  - Improved documentation and ensured all tap/double-tap/long-press logic is robust and consistent.
  - `SBounceable` continues to support:
    - Single tap, double tap, and long press callbacks
    - Deferred single tap when double tap is present (prevents accidental single tap on double tap)
    - Haptic feedback option
    - Configurable bounce animation curve, duration, and scale
  - All tests pass for tap/double-tap arbitration and animation behavior.

## 4.7.2
- `s_webview`'s debug prints removed

## 4.7.1
- **`s_webview` automatic API proxy rewriting for data-driven SPAs:**
  - Enhanced proxy compatibility script to automatically intercept and rewrite API calls made by proxied pages.
  - When a page loaded via CORS proxy makes `fetch()`, `XMLHttpRequest`, or `Axios` requests to cross-origin API endpoints (e.g., `dir.aviapages.com`, `api.aviapages.com`), SWebView now transparently rewrites these requests through the same proxy that loaded the main HTML.
  - Extracts the CORS proxy base from the injected `<base>` tag and uses it to rewrite URLs matching known API domains.
  - Enables Vue.js and other data-driven single-page applications to successfully populate dynamic content when loaded through a proxy, fixing the "partial render" issue where headers/footers display but main content areas remain blank.
  - Solves the class of problem where API calls fail silently with CORS errors from null-origin `data:` URLs, preventing Vue hydration and data binding.

## 4.7.0
- **`s_webview` adaptive proxy compatibility for JS-heavy sites:**
  - Hardened proxy rendering for pages that rely on module scripts, import maps, and relative `<base href>` values.
  - Added automatic rewriting of relative `<base href>` values to absolute URLs so proxy-loaded pages can resolve assets correctly from `data:`/srcdoc-based rendering.
  - Added a generic compatibility script that disables service-worker registration, provides a lightweight IndexedDB fallback, suppresses known null-origin history/origin failures, and continuously keeps blocking overlays hidden when the site tries to re-show them.
  - **NEW:** Added automatic **API proxy rewriting** for cross-origin API calls from pages like aviapages.com. When a proxied page makes `fetch()`, `XMLHttpRequest`, or `Axios` calls to `*.aviapages.com` endpoints, SWebView now transparently rewrites them to use the same CORS proxy that loaded the main page, enabling Vue.js and other data-driven SPAs to successfully populate content.
  - Added runtime compatibility telemetry (`window.__swebviewCompatStats`) so SWebView can detect degraded proxy loads and retry once with an alternate strategy.
  - Added a one-shot adaptive retry path that can force resource rewriting for similar sites when the initial proxy strategy loads the page but key runtime plugins/features still fail.
  - Improved proxy-cache behavior for known restricted hosts so Windy-like sites stay on the proxy path instead of flipping back to direct mode mid-flow.

## 4.6.0
- **`s_modal` background transform customization via `Modal.appBuilder(...)`:**
  - Added optional `backgroundVerticalOffset` (default: `8.5`) to control background vertical translation for bottom/top sheets.
  - Added optional `backgroundSideSheetOffset` (default: `8.5`) to control background horizontal translation when side sheets are shown.
  - Added optional `backgroundScaleReductionFactor` (default: `0.02`) to control background scaling intensity while sheet transforms are active.
  - Existing behavior is fully preserved when these new options are not provided.

## 4.5.0
- **`s_bounceable`**
  - `SBounceable` now internally handles single-tap vs double-tap arbitration.
    When both `onTap` and `onDoubleTap` are supplied:
      - `onTap` is deferred until `kDoubleTapTimeout`.
      - a second pointer down within Flutter’s double-tap timeout/slop cancels the pending single tap. --> `onDoubleTap` runs instead.
  - Added `deferTapWhenDoubleTapEnabled`, defaulting to `true`, so existing users get the safer behavior automatically.
  - Removed reliance on `GestureDetector.onDoubleTap` for this case and detects the double interaction from pointer-down events instead, which is what fixed the desktop double-click issue.

## 4.4.2
- work on the package's documentation to increase the pub.dev's scoring

## 4.4.1
- Quick maintenance release: cleaned dependency surface (`js_interop` removed), improved dartdoc scoring setup (`dartdoc_options.yaml` + `@nodoc` legacy barrels), and documented the current upstream pub advisory parse warning (`advisoriesUpdated`).

## 4.4.0
- **`s_webview` proxy hardening for challenge pages:**
  - Added detection for proxy-incompatible HTML payloads (e.g. Cloudflare challenge pages containing `__cf_chl_rt_tk`, `_cf_chl_opt`, `cdn-cgi/challenge-platform`, or `history.replaceState` patterns).
  - In web proxy mode, `SWebView` now fails fast instead of attempting a `data:` URL load that triggers a browser `SecurityError` due to `null` origin.
  - Added `onProxyIncompatibleDocument` callback to `SWebView`. When provided it is called (instead of `onIframeBlocked`/`onError`) whenever a proxy-fetched page is detected as challenge/anti-bot incompatible, letting callers trigger a fallback action (e.g. open in new tab) directly.
  - When `onProxyIncompatibleDocument` is not provided, the widget falls back to the existing `onIframeBlocked` + `onError` path.
  - Added unit tests for proxy-incompatible detection.

## 4.3.2
- **`s_universal_html` — Stack overflow fix in DOM parsing:**
  - In `src/controller/window_behavior_impl_browser.dart`, replaced `DomParser().parseFromString('<html></html>', contentType)` with direct `HtmlDocument.internal(...)` / `XmlDocument.internal(...)` constructor calls, eliminating the recursive `window.document` access that caused a `StackOverflowError`.

- **`s_universal_html` — Internal `src/html.dart` marked private:**
  - Added `@Deprecated('Internal library. Import package:s_packages/s_universal_html/html.dart instead.')` annotation.
  - Added `@internal` annotation (from `package:meta`).

- **`s_universal_html` — Public `html.dart` entry point updated:**
  - Added `export 's_universal_html.dart';` so `SUniversalHtml` is available to any consumer of the public API.

- **`s_universal_html` — New high-level DOM helper class `SUniversalHtml`:**
  - `abstract final class SUniversalHtml` with platform-safe static helpers (no-ops on non-web).
  - Covers: context menu, window location & navigation, URL parameters, hash/history, document title, window size, resize/visibility/keyboard/mouse/fullscreen events, clipboard read/write, fullscreen, text selection, CSS variables, scroll, file download (text & bytes), window focus/blur/print, and cookies.
  - Implemented via `package:web` + `dart:js_interop` on web (JS and WASM compatible); safe no-op stubs on native.
  - `preventDefaultContextMenu()` returns a `void Function()?` cancel callback (no `dart:html` types exposed).
  - All event streams return `Stream<void>` — platform-agnostic, no event-object types in the public API.

- **`s_universal_html` — Example app context-menu test:**
  - Added a toggle + right-click target box to the `SUniversalHtml` example screen to verify `preventDefaultContextMenu()` live in the browser.

## 4.3.1
- **`s_universal_html` web stability fix:**
  - Fixed a browser-only `StackOverflowError` caused by recursive `window` initialization in `window_behavior_impl_browser.dart`.
  - Updated browser `newWindow(...)` creation to return `Window.internal(...)` directly with current browser `href`.
  - Removed the recursive top-level `window` reference path from the browser implementation.

- **`s_universal_html` browser API modernization:**
  - Replaced deprecated `dart:html` usage in browser behavior with `package:web` bindings.
  - Kept location actions (`reload`, `replace`, `assign`, `currentHref`) wired to native browser APIs.

- **New convenience API for app developers:**
  - Added `s_universal_html/web_actions.dart` with `SUniversalHtml` helpers:
    - `SUniversalHtml.reloadWindow()`
    - `SUniversalHtml.navigateTo(String url)`
    - `SUniversalHtml.replaceLocation(String url)`
    - `SUniversalHtml.currentHref`
  - On web these delegate to `package:web`; on non-web they are safe no-ops.

- **Example app update:**
  - Added a new `s_universal_html` example screen and registered it in the example app package list.

## 4.3.0
- **s_universal_html** updated:
  - Added browser binding hooks to Location:
      - reload
      - replace
      - assign
      - currentHref getter
    - Wired those hooks in browser impl to native browser APIs:
      - browser.window.location.reload()
      - browser.window.location.replace(url)
      - browser.window.location.assign(url)
    - `./s_universal_html/src/html/api/navigator.dart`:
      - Replaced hardcoded fallback getters with constructor-backed fields:
         - cookieEnabled
         - languages
         - onLine
         - userAgent
         - vendor
         - vendorSub
         - doNotTrack
         - maxTouchPoints
    - Keeps fallback defaults when values aren’t provided.
    - `./s_universal_html/src/controller/window_behavior_impl_browser.dart`:
      - Replaced newNavigator(...) UnsupportedError with real browser-backed construction.
      - Reads values from browser.window.navigator and passes them into

## 4.2.4
- quick update to documentation

## 4.2.3
- **Lower-bound Flutter compatibility:** Replaced `scrollCacheExtent: ScrollCacheExtent.pixels(500)` with `cacheExtent: 500` in `indexscroll_listview_builder` to support pub.dev downgrade analysis environments where `ScrollCacheExtent` is unavailable.
- **Analyzer compatibility on latest Flutter:** Added a targeted `// ignore: deprecated_member_use` on the `cacheExtent` line to keep CI/release analysis green while retaining lower-bound SDK compatibility.


## 4.2.2
- **Dependency adjustment:** `meta` downgraded to `^1.17.0` to pass pub.dev analysis

## 4.2.1
- **Dependency refresh:** Updated `assorted_layout_widgets` to `^12.4.2`, `dio` to `^5.9.2`, and `dart_helper_utils` to `^6.0.1`.
- **Lint fixes in `s_universal_html`:** Added `// ignore: invalid_annotation_target` directive to `js.dart`, `js_util.dart`, `svg.dart`, and `web_gl.dart` to suppress false-positive annotations on library-level `@visibleForTesting`.
- **Removed `meta` dependency override:** The pinned `meta` override is no longer needed and has been removed from `pubspec.yaml`.

## 4.2.0
- **Cross-subpackage maintenance and behavior updates:**
  - Applied internal updates across `time_input`, `pop_overlay`, `s_modal`, `s_modoverlay`, `s_context_menu`, and `s_widgets` to improve consistency and maintainability.

- **Dependency and export updates:**
  - Replaced `icons_plus` with `tabler_icons_plus`.
  - Exported `tabler_icons_plus` from the package surface for downstream usage.
  - Refreshed package dependencies for better compatibility.

- **`universal_html` migration and hardening:**
  - Migrated direct `universal_html` usage to the `s_universal_html` subpackage.
  - Applied follow-up improvements to `s_universal_html` integration and internals.

- **General internal maintenance:**
  - Included additional cleanup and maintenance updates in this release cycle.

- **Testing and reliability:**
  - Fixed an interleaving teardown edge case where `OverlayInterleaveManager` could attempt to insert entries into a disposed `OverlayState` during cleanup flows (notably around `Modal.dismissAll(...)`).
  - Hardened interleaved host resolution/sync guards so only mounted overlays are reused after widget-tree teardown/rebuild cycles.
  - Fixed `TimeInput` focus-entry and caret behavior regressions so first-focus taps consistently start at the first editable slot.
  - Fixed `TimeInput` caret normalization/backspace slot handling so separator skipping and minute-digit clearing remain deterministic.
  - Verified by passing targeted regression tests (`modal_background_interaction_test.dart`, `time_input_focus_cursor_test.dart`) and the full `flutter test` suite.

## 4.1.0
- **`s_context_menu` maintenance and interaction refinements:**
  - Refined internal `TapRegion` composition in the overlay shell to keep grouped tap handling behavior consistent during outside-tap and right-click interactions.
  - Applied internal code cleanup/formatting in `lib/s_context_menu/src/s_context_menu.dart` for improved readability and maintainability.
  - No public API breaking changes.

## 4.0.0
- **`s_modoverlay` interleaving architecture hardening (modal + pop overlay coexistence):**
  - Stabilized shared interleaving behavior between `s_modal` and `pop_overlay` so both systems can coexist in a single overlay stack with deterministic ordering.
  - Consolidated root-overlay resolution paths to avoid duplicated host-resolution logic and reduce divergence risk.
  - Improved host lifecycle safety to avoid duplicate interleaved host installation and unintended layer remounts during overlay reordering.
  - Improved layer identity stability in interleaved rendering paths so active overlays (notably snackbars) are not remounted when unrelated layers are added/removed.

- **Stack-level synchronization fixes:**
  - Fixed `pop_overlay` stack-level mutations (`setStackLevel`, `bringToFront`, `sendToBack`) so interleaved layers are re-registered with updated effective levels immediately.
  - Preserved ordering consistency between activation order and stack level across interleaved updates.

- **`s_modal` lifecycle and dismissal robustness improvements:**
  - Improved dialog/sheet/snackbar coordination during dismiss flows to reduce race conditions across mixed overlay scenarios.
  - Hardened snackbar-controller lifecycle behavior during interleaved modal transitions.
  - Applied additional cleanup/guard logic around dismiss paths to keep active-state transitions deterministic.

- **Lifecycle observability and event filtering API additions:**
  - Added public lifecycle event types and payloads: `ModalLifecycleEventType`, `ModalLifecycleEvent`.
  - Added optional `Modal.appBuilder(...)` lifecycle hooks: `onModalCreated`, `onModalDismissed`.
  - Added lifecycle filtering in `appBuilder`: `lifecycleModalTypes` and `shouldNotify`.
  - Added lifecycle listener management APIs: `Modal.addLifecycleListener(...)`, `Modal.removeLifecycleListener(...)`, and `Modal.clearLifecycleListeners()`.

- **Custom modal integration hardening:**
  - Promoted `ModalType.custom` to a first-class flow in interleaving/show/dismiss paths.
  - Added/solidified custom modal state checks and cleanup behavior (`Modal.isCustomActive`) to keep mixed-layer dismiss transitions deterministic.

- **Interleaved barrier and host management improvements:**
  - Added single barrier-owner resolution via `OverlayInterleaveManager.topBarrierOwnerLayerId(...)` to avoid compounded backdrop opacity and barrier flicker when multiple layers coexist.
  - Added `OverlayInterleaveManager.teardownHost(...)` for reliable hard-reset cleanup in teardown/test scenarios.

- **Dismiss API coverage expansion:**
  - Added/solidified targeted dismissal helpers for complex mixed-layer flows: `Modal.dismissCurrentModal(...)`, `Modal.dismissSnackbarAtPosition(...)`, `Modal.dismissByIds(...)`, and `Modal.dismissByType(...)`.

- **Testing and reliability:**
  - Fixed the hanging snackbar/modal interaction regression in `test/modal_background_interaction_test.dart` by using deterministic pump timing around async dismissal flows.
  - Improved timing stability in modal background interaction tests where long-running animation controllers can make `pumpAndSettle()` non-terminating.
  - Preserved and validated overlay ordering and interleaving behavior through the existing stack-ordering test coverage.
  - Added regression coverage for lifecycle callback/listener filtering/removal and barrier-owner policy behavior across interleaved layers.

- **Developer-experience cleanup:**
  - Commented out verbose `s_modoverlay` runtime debug logs (`[Modal]`, `[OverlayInterleave]`, `[PopOverlay]`, `[snackbar_debug]`, and escape-key diagnostics) to keep console/test output clean by default.

## 3.6.0
- **Popup tap-region coordination upgrade:**
  - Added a shared `PopOverlayTapRegionScope` so popup content can expose a common `TapRegion` group to nested overlays.
  - Updated `pop_overlay` frame templates to wrap popup surfaces in the shared tap-region scope when one is available, keeping child interactions from being misclassified as outside taps.
  - Extended `s_context_menu` and `s_dropdown` with optional tap-region group support so both widgets can live safely inside popups without premature dismissal.
  - Added regression coverage for the new tap-region inheritance flow, including dropdown and context-menu overlays.

## 3.5.1
- **`s_dropdown` clear-button visibility fix:**
  - The inline clear button now appears only when a real selection is present, including the initial selected item and any user-selected item.
  - The clear button stays hidden when the dropdown is showing only the hint state, preventing a no-op clear affordance.
  - Added a regression test covering the hint-only state to keep the suffix area behavior stable.


## 3.5.0
- **`s_dropdown` clear-selection upgrade:**
  - Added a controller API to clear the current selection programmatically, with support for either restoring the initial item or clearing all the way back to the hint state.
  - Added an inline clear suffix button powered by `SInkButton`, so the current selection can be cleared directly from the dropdown header.
  - Preserved overlay-open and overlay-closed behavior so clearing works consistently in both states.
  - Added focused tests and example updates covering both clear-to-initial and clear-to-hint flows.

- **`s_metar` live fetch flexibility upgrade:**
  - Added configurable fetch options for alternate METAR/TAF endpoints.
  - Added custom success-code handling for non-standard API responses.
  - Added configurable JSON field mapping and item extraction so raw METAR/TAF strings can be read from different response shapes.
  - Added a proxy toggle so callers can disable proxy attachment entirely when talking directly to an API.
  - Added focused tests covering custom parsing and direct-only fetch behavior.


## 3.4.0
- **`s_ink_button` hover feedback improvement:**
  - Active `SInkButton` widgets now show the click cursor on web/desktop hover, giving clearer visual feedback that the widget is interactive.
  - Disabled `SInkButton` widgets keep the basic cursor so non-interactive states remain visually distinct.

## 3.3.1
- **`pop_overlay` interaction and layout refinements:**
  - Added optional `TapRegion` integration to `PopOverlayContent` (`tapRegionGroupId`, `onTapRegionOutside`, `onTapRegionInside`, `tapRegionBehavior`, `tapRegionConsumeOutsideTaps`) so overlay content can participate in grouped inside/outside tap handling.
  - Updated the overlay activator to inherit the surrounding app theme, scroll behavior, and text direction instead of spinning up a nested `MaterialApp`, improving integration inside host applications.
  - Improved dismissal safety by ensuring delayed removals only dispose the exact overlay instance that started exiting, preventing stale dismiss timers from removing a newer overlay that reused the same ID.
  - Improved framed popup sizing with responsive width/height resolution, maximum viewport constraints, and better handling of fractional dimensions for web and constrained layouts.
  - Improved drag lifecycle tracking so drag state is reset consistently on drag start/end/cancel for both popup bodies and draggable headers.
  - Fixed auto-dismiss behavior to trigger `onDismissed` correctly when overlays are made invisible on dismiss.

## 3.3.0
- **`pop_overlay` stack layering upgrade:**
  - Added `stackLevel` to `PopOverlayContent` with default `PopOverlayStackLevels.overlay`.
  - Added stack APIs: `getStackLevel`, `setStackLevel`, `bringToFront`, `sendToBack`, and `activeIdsByStackOrder`.
  - Added stack constants helpers: `PopOverlayStackLevels` and `PopOverlayStackLevelBands`.
  - Replaced hard-coded priority-only ordering with stable effective-level sorting while preserving legacy priority bonuses for known critical overlays.
  - Improved reactivation/update flow for invisible overlays when `offsetToPopFrom` or `stackLevel` changes, including proper replacement cleanup.

- **`s_modal` stack layering and runtime robustness improvements:**
  - Added `stackLevel` support across modal creation/update paths (`ModalBuilder`, `Modal.show`, `Modal.showSnackbar`, `Modal.updateParams`).
  - Added stack-level constants and guidance: `ModalStackLevels`, `ModalStackLevelBands`.
  - Added modal stack APIs: `activeIdsByStackOrder`, `topMostActiveId`, `getStackLevel`, `setStackLevel`, `bringToFront`, and `sendToBack`.
  - Added viewport-aware sizing helpers (`_ModalViewportScope`, `_modalViewportSizeOf`) to better handle framed/responsive layouts and swipe thresholds.
  - Improved dismiss-all scheduling safety by deferring only during frame-critical scheduler phases and preventing duplicate deferred callbacks.
  - Improved snackbar visuals and consistency (entrance timing/barrier fade synchronization, viewport-based gesture calculations).

- **Testing:**
  - Added `test/overlay_stack_ordering_test.dart` covering overlay stack ordering helpers and modal stack smoke checks.

## 3.2.0
- **`s_sidebar` sub-package bug fix:**
  - Fixed issue where `SSideBarItem.onTap` callback was incorrectly triggered during long presses.
  - Replaced `InkWell` with `SInkButton` which uses `onTapUp` internally, ensuring the callback only fires on completed taps.
  - This cleaner solution eliminates the need for wrapper widgets while preserving all visual effects and providing correct tap position data.

## 3.1.0
- **`s_ink_button` splash animation enhancement:**
  - Updated splash rendering to a radial-gradient style so the splash is no longer a flat filled circle.
  - Added a soft fade in the splash interior (center) for a cleaner ink effect.
  - Added a smooth fade on the outer splash edge (border) for more natural ripple falloff.
  - **Affected sub-packages using `SInkButton`:** `pop_overlay`, `s_button`, `s_expendable_menu`, `s_modal`, `s_time`, `week_calendar`.

## 3.0.2
- **`s_webview` proxy HTML normalization refactor:**
  - Extracted new `SWebViewProxyHtmlUtils` utility class (`_proxy_html_utils.dart`) to centralize proxy response handling.
  - `normalizeProxyHtml()` — unwraps known JSON envelopes (e.g. allorigins `{ contents: ... }`), decodes HTML entities (including doubly-escaped payloads like `&amp;lt;html...`), strips wrapping quotes, and handles URL-encoded HTML.
  - `injectBaseTagIfMissing()` — safely injects `<base href="...">` into the `<head>` (or prepends it) when none is present, with proper fragment stripping from the base URL.
  - `looksLikeHtml()` — best-effort HTML-detection heuristic.
  - Refactored `_SWebViewState` to use `SWebViewProxyHtmlUtils` instead of inline proxy response / base-tag injection logic.
  - Added unit tests for `SWebViewProxyHtmlUtils` (JSON envelope unwrap, double-entity decoding, base tag injection/deduplication).

- **Example app updates:**
  - Expanded webview example screen with many more test-URL buttons in a horizontally scrollable row.
  - Added basic widget test (`example/test/widget_test.dart`).

## 3.0.1
- **`s_webview` fix:** restored `webview_flutter_web` dependency that was accidentally removed in 3.0.0, causing URL loading to fail on web platform (no web platform backend registered).

## 3.0.0
- **Dependency unbloat (BREAKING):** removed convenience-only third-party dependencies that were not required by core `s_packages` widgets/controllers.
  - Removed from `dependencies`: `overlay_support`, `email_validator`, `regexed_validator`, `strings`, `cryptography`, `roundcheckbox`, `swipeable_tile`, `toastification`, `sync_scroll_controller`, `animated_list_plus`, `google_fonts`, `simple_animations`.
- **API surface cleanup (BREAKING):** `s_packages.dart` no longer exports `s_packages_extra1.dart` by default.
- **Legacy convenience barrels slimmed:** `s_packages_extra1.dart` and `s_packages_extra2.dart` now expose only lightweight/foundational exports and are no longer intended as "install-everything" shortcuts.
- **Migration note:** apps needing removed third-party packages should add them directly in their own `pubspec.yaml`.

## 2.1.1
- **`s_modal` sub-package improvements**:
  - **Removed idempotent guard in `Modal.appBuilder()`**: Previously, calling `appBuilder` more than once (e.g. during hot reload) would skip reinstallation to avoid double-nesting `_ActivatorWidget`. This guard has been removed so that `appBuilder` always installs a fresh activator widget, fixing cases where hot reload could leave the modal system in a stale state.
  - **Code formatting**: Applied Dart formatter across the file for consistency.

## 2.1.0
- **`s_modal` sub-package improvements**:
  - **Synchronized Barrier & Modal Dismissal**: The background barrier now fades out in perfect sync with the modal content (Dialogs, BottomSheets, Snackbars). No more lingering barriers or premature disappearances.
  - **Snappier Animations**: Reduced exit animation durations from ~300-400ms to **200ms** for a faster, more responsive UI feel.
  - **Cleanup & Fixes**:
    - Fixed an issue where the snackbar barrier was not fading out correctly.
    - Updated internal logic to wait exactly for the animation duration (200ms) before disposing of the modal controller, preventing race conditions or UI lag.

## 2.0.0
- **`pop_overlay` sub-package improvements**:
  - Improved overlay bootstrap resolution to prefer the nearest overlay context before falling back to the root overlay.
  - Fixed popup positioning for framed/scaled layouts (notably web) by keeping overlays in the same coordinate space as the caller.

- **`s_offstage` sub-package improvements**:
  - Removed the internal `Sizer` wrapper from `SOffstage` to avoid forcing an extra layout context around the widget tree.
  - Improved scale-only transitions: hidden state now scales to `0.0` (instead of `0.97`) for a cleaner and fully smooth disappearance at animation end.
  - Updated inline documentation examples to use `SOffstage` naming consistently.

- **Example app update**:
  - `ForcePhoneSizeOnWeb` now uses an explicit size (`2048 x 2732`) in `example/lib/main.dart` for improved demo consistency.

- **Package metadata**:
  - Bumped package version to `2.0.0` and updated README installation snippet accordingly.

## 1.9.0
- **`s_webview` major upgrade**:
  - Added typed config API with `SWebViewConfig` (auto restriction detection, proxy list fallback, host-based cache option, cache TTL, known restricted domains).
  - Added external controller injection support via `SWebView(controller: ...)` with safe ownership/disposal behavior.
  - Added richer callbacks: `onProgress`, `onPageStarted`, `onPageFinished`, `onUrlChanged`, `onNavigationRequest`, `onJavaScriptMessage`.
  - Added navigation decision model (`SWebViewNavigationDecision`) and callback type (`SWebViewNavigationRequestCallback`) to allow/prevent navigation.
  - Added platform capability model (`SWebViewPlatformCapabilities`) on controller.

- **`s_webview` behavior and reliability improvements**:
  - Removed hardcoded navigation blocking and replaced it with callback-driven policy.
  - Upgraded JS result handling to use `runJavaScriptReturningResult(...)` for title/cookies/search metadata paths.
  - Reworked web proxy cache with persisted timestamped entries, TTL validation, stale entry invalidation, and backward compatibility for old bool cache format.
  - Improved restriction detection using known-domain checks plus header/content hints (`X-Frame-Options`, CSP `frame-ancestors`, body hints).
  - Added idempotent/concurrency-safe controller initialization to prevent repeated-init crashes (including `LateInitializationError` on reused controllers).
  - Updated controller navigation helpers to use unified `loadUri(...)` flow and aligned desktop support documentation.

- **`s_webview` API cleanup and internals**:
  - Exported advanced controller extensions from `webview_controller.dart`.
  - Removed duplicate legacy file `webview_controller_clean.dart`.
  - Added shared internal debug logger `_debug_log.dart` and routed platform/desktop logs through it.
  - Added optional pointer-event blocking overlay support to internal WebView widget (`ignorePointerEvents`).

- **Example app updates (`s_webview_example_screen`)**:
  - Updated demo to showcase injected controller, typed config, progress/url callbacks, JS message callback, and navigation decision policy toggle.
  - Added richer live UI state (progress bar, last seen URL, policy feedback, JS message panel).

## 1.8.1
- CHANGELOG and README updated

## 1.8.0
- **`soundsliced_dart_extensions` new utilities added:**
  - **Iterable/List helpers:** `none`, `countWhere`, `singleWhereOrNull`, `distinctBy`, `sortedBy`, `chunked`, `windowed`, `firstWhereOrNull`, `lastWhereOrNull`, `firstOrNull`, `lastOrNull`, `elementAtOrNull`.
  - **Map helpers:** `mapKeys`, `mapValues`, `filterKeys`, `filterValues`, plus typed accessors `getString`, `getIntOrNull`, `getDoubleOrNull`, `getBoolOrNull`.
  - **String helpers:** `isBlank`, `ifBlank`, `toIntOrNull`, `toDoubleOrNull`, `toTitleCase`, `removeDiacritics`.
  - **Duration helpers:** `formatCompactDuration()` and `toClockString()`.
  - **Date/num helpers:** `DateTime.clampTo(...)`, `num?.clampOrNull(...)`, and `num?.clampToDoubleOrNull(...)`.
  - Marked legacy `MyStringExtension.convertStringIntoStringList()` as deprecated in favor of `StringExtensions.convertToListString()` and the top-level helper.

- **`soundsliced_dart_extensions` extension deduplication (BREAKING):**
  - Removed overlapping extensions already provided by exported `nb_utils` to prevent ambiguous extension resolution.
  - Removed `DateTime` members from this subpackage: `isToday`, `isYesterday`, `isTomorrow`, `isSameDay`, `startOfDay`, `endOfDay`.
  - Removed overlapping `String` members from this subpackage: `toCamelCase`, `toSnakeCase`.
  - Removed overlapping `int` duration members from this subpackage: `seconds`, `minutes`, `hours`, `microseconds`.
  - **Migration guidance:**
    - Use `nb_utils` equivalents for removed overlapping APIs (available transitively via `s_packages`).
    - For `int` durations, prefer retained short-hands from this subpackage where desired: `sec`, `min`, `hr`, `micSec`.

- **`s_packages` export changes:**
  - Exported `nb_utils` directly from `s_packages.dart`.
  - Removed duplicate `nb_utils` export from `s_packages_extra1.dart`.

## 1.7.2

- **`s_metar` sub-package improvements**:
  - **NEW: Live METAR/TAF fetching**:
    - Added `MetarTafFetcher` class for fetching live weather data from aviationweather.gov API
    - Added `MetarTafResult` class for typed fetch results with parsed `Metar`/`Taf` objects and raw data
    - ICAO code validation: ensures 4-character codes (first char letter, rest alphanumeric) via `isValidIcao()`
    - DateTime validation: rejects future dates and returns descriptive error
    - Integration with `s_client` API for HTTP requests with automatic retry and error handling
  - **CORS proxy support for web builds**:
    - `proxyUrls` static list for configurable proxy URLs (default: two Cloudflare Workers for redundancy)
    - `customProxyUrls` parameter on `fetch()` for per-request proxy override
    - Automatic proxy fallback: tries each proxy in order, switches on rate limit (429/503 status codes)
    - Direct API fallback when all proxies fail
  - **Deployment resources**:
    - Cloudflare Worker implementation in `lib/s_metar/deployment/cloudflare-worker.js`
    - Vercel Edge Function implementation in `lib/s_metar/deployment/vercel-edge-function.js`
    - Comprehensive deployment guide in `lib/s_metar/deployment/README.md`
    - Usage examples in `lib/s_metar/deployment/USAGE_EXAMPLES.dart`
  - **Example app integration**:
    - Added interactive `s_metar` example screen with 3-tab interface:
      - METAR tab: preset samples (EGLL, KJFK, Winter, CAVOK) + custom input with live parsing
      - TAF tab: editable TAF code with live parsing
      - Live Fetch tab: ICAO input, date/time picker, and real-time API fetching
    - Expandable cards showing parsed weather data (wind, visibility, clouds, temperatures, pressure)
    - Registered in package examples registry under "Networking" category

## 1.7.1
- **`s_metar` bug fixes**:
  - Fixed `toString()` in `Distance`, `Pressure`, `Temperature` (base), `MetarTrendIndicator`, and `TafTemperature` — `${super}` in string interpolation was invoking `Object.toString()` on the superclass proxy, returning the runtime type string (e.g. `"Instance of 'Numeric'"`) instead of the formatted value; changed to `${super.toString()}` throughout

## 1.7.0
- **NEW `s_metar` sub-package added**:
  - **METAR parsing**: Full support for aviation routine weather reports with `Metar(String code)` constructor
  - **TAF parsing**: Terminal Aerodrome Forecast support with `Taf(String code)` constructor
  - **Wind data**:
    - Speed in multiple units: knots, m/s, km/h, mph via `speedInKnot`, `speedInMps`, `speedInKph`, `speedInMiph`
    - Gust speed in same units via `gustInKnot`, `gustInMps`, `gustInKph`, `gustInMiph`
    - Direction in degrees and cardinal direction (N, NE, E, etc.)
    - Wind variation range (from/to degrees)
    - Beaufort scale number (0-12) and description via `beaufort` and `beaufortDescription`
    - `isCalm` boolean flag for calm wind conditions (00000KT)
  - **Visibility**:
    - Prevailing and minimum visibility in meters, kilometers, sea miles, and feet
    - `isMaximum` flag for visibility ≥10 km
    - CAVOK detection
  - **Weather phenomena**:
    - Intensity, descriptor, precipitation, obscuration, and other phenomena
    - `precipitationCodes` list for compound weather (e.g., RASN → ['RA', 'SN'])
    - Recent weather parsing
  - **Cloud layers**:
    - Cover amount with ICAO code (`coverCode`: FEW/SCT/BKN/OVC/NSC) and translation
    - Height in feet, meters, and kilometers
    - Cloud type codes (CB, TCU) with `cloudTypeCode` and `cloudType`
    - Oktas (eighths of sky coverage)
    - `ceiling` property (true when ≤1500 ft and BKN/OVC)
  - **Temperature data**:
    - Temperature and dewpoint in Celsius, Fahrenheit, Kelvin, and Rankine
    - Derived meteorological quantities:
      - `relativeHumidity` percentage
      - `dewpointSpread` in °C
      - `heatIndex` in °C (valid when temp ≥27°C and RH ≥40%)
      - `windChill(double? windSpeedKph)` in °C (valid when temp ≤10°C and wind ≥4.8 km/h)
  - **Pressure**:
    - Support for 7 units: hPa, inHg, mbar, Pa, kPa, bar, atm via `inHPa`, `inInHg`, `inMbar`, `inPa`, `inKPa`, `inBar`, `inAtm`
  - **Flight rules**: Automatic VFR/MVFR/IFR/LIFR/VLIFR classification via `flightRules` property
  - **CAVOK validation**: `shouldBeCavok()` method checks if conditions meet CAVOK criteria
  - **Additional METAR fields**: Runway visual range (RVR), windshear, sea state, runway state, weather trends (TEMPO/BECMG)
  - **TAF features**: Valid period, change indicators (FM/TEMPO/BECMG/PROB), max/min temperature forecasts, change period details
  - **Serialization**: `asMap()` method for JSON-serializable output
  - **GroupList utilities**: `asList()` method for converting group lists (clouds, weather, etc.) to `List<Map<String, Object?>>`
  - **Flexible parsing**: Optional `year` and `month` parameters for accurate timestamp resolution, `truncate` option for remark handling
  - **Unparsed groups tracking**: `unparsedGroups` property lists any METAR/TAF groups that weren't recognized


## 1.6.0
- **`s_screenshot` sub-package performance improvements**:
  - Fixed `ui.Image` memory leak — native GPU resources are now properly disposed after byte extraction
  - Base64 encoding is now offloaded to a separate isolate via `compute()` on native platforms to avoid blocking the UI thread (falls back to main thread on web where isolates aren't available)
  - Replaced `Future.microtask(() {})` with `WidgetsBinding.instance.endOfFrame` for more reliable rendering pipeline synchronization
  - Fixed `ByteData` buffer view to use precise `offsetInBytes`/`lengthInBytes` instead of unbounded `asUint8List()`
  - Added `_chunkedBase64Encode()` method for chunked base64 encoding on web — processes in 192KB chunks with event loop yields to keep animations running

## 1.5.3
- **`s_client` sub-package improvements**:
  - Stripped Dio `BaseOptions` down to only `baseUrl` and `validateStatus` — all other configuration (`connectTimeout`, `receiveTimeout`, `sendTimeout`, `headers`, `followRedirects`, `maxRedirects`) is now applied per-request via `dio.Options`, avoiding web-specific XHR issues (e.g. `connectTimeout` setting `xhr.timeout`, default `Content-Type` triggering CORS preflights)
  - `connectTimeout` and `sendTimeout` are now forwarded to every `_perform*` method (GET, POST, PUT, PATCH, DELETE, HEAD, download, downloadToFile, uploadFile) — previously only `receiveTimeout` was passed through
  - Explicitly forwarded `Content-Type` from request headers to `dio.Options.contentType` in POST, PUT, and PATCH — ensures Dio's request transformer uses the correct encoder (e.g. form-urlencoded vs JSON) regardless of `BaseOptions` defaults
  - Changed `ClientConfig.connectTimeout`, `receiveTimeout`, and `sendTimeout` defaults from `Duration(seconds: 30)` to `null` (no timeout)
  - Added `_withTimeout<T>()` helper — applies `.timeout()` only when the duration is non-null, replacing all inline `.timeout()` calls on `http` package requests
  - Applied `maxRedirects` guard (`config.followRedirects ? config.maxRedirects : null`) consistently to PATCH, DELETE, HEAD, download, downloadToFile, and uploadFile — these methods were previously passing `config.maxRedirects` unconditionally

## 1.5.2
- **`s_client` sub-package improvements**:
  - Added `autoRedirectStatusCodes` parameter to `put()`, `putJson()`, and `_performPut()` — enables manual redirect handling for PUT, POST requests, automatically following the `Location` header with a GET request when the response status code matches (consistent with existing POST redirect behavior)
  - Fixed `maxRedirects` guard in `_performPut()` — now only set when `followRedirects` is enabled (matching POST behavior)

## 1.5.1
- **`s_client` sub-package fixes**:
  - Fixed Dio redirect option handling by only setting `maxRedirects` when `followRedirects` is enabled
  - Applied this fix consistently to base Dio options and per-request Dio options in GET and POST flows

## 1.5.0
- **`s_client` sub-package improvements**:
  - Added `validateStatus` parameter (`bool Function(int?)?`) to all HTTP methods (`get`, `getJson`, `getJsonList`, `post`, `postJson`, `put`, `putJson`, `patch`, `patchJson`, `delete`, `deleteJson`, `head`, `download`, `downloadToFile`, `uploadFile`) — allows per-request control over which status codes are treated as valid
  - Fixed Dio request options: `followRedirects`, `maxRedirects`, and `validateStatus` are now correctly forwarded to all `_perform*` methods — previously only `receiveTimeout` and `headers` were passed through
  - flutter/Dart SDKs updated

## 1.4.2
- **`s_modal` sub-package improvements**:
  — Added `_appBuilderInstalled = false` in both `disposeActivator()` and `_ActivatorWidgetState.dispose()`. Without this, after the first test tears down its widget tree, subsequent tests' `Modal.appBuilder` calls skip creating the `_ActivatorWidget`, so modals never render.

## 1.4.1
- **`s_connectivity` sub-package BREAKING improvements**:
  - **BREAKING:** Renamed `AppInternetConnectivity` class to `SConnectivity` — all call sites must be updated (e.g. `AppInternetConnectivity.listenable` → `SConnectivity.listenable`)
  - **BREAKING:** Renamed source file from `s_connection.dart` to `s_connectivity.dart` — direct imports must be updated
  - Made `toggleConnectivitySnackbar()` private (`_toggleConnectivitySnackbar`) — use the `showNoInternetSnackbar` setter instead for manual snackbar control


## 1.4.0
- **`s_modal` sub-package improvements**:
  - Added `Modal.isAppBuilderInstalled` public getter — allows other packages to check whether `Modal.appBuilder` has already been installed in the widget tree
  - Made `Modal.appBuilder` idempotent — calling it more than once now safely returns the child as-is instead of double-nesting the internal `_ActivatorWidget`
- **`s_connectivity` sub-package improvements**:
  - Added `SConnectivityOverlay` widget — a convenience wrapper that sets up the Modal overlay system so the "No Internet" snackbar works without requiring users to know about or manually call `Modal.appBuilder`
  - Added `SConnectivityOverlay.appBuilder` static method — drop-in replacement for `Modal.appBuilder` that can be passed directly to `MaterialApp(builder: ...)`
  - Safe to use alongside an existing `Modal.appBuilder` call — double-wrapping is prevented automatically thanks to the idempotent `appBuilder`

## 1.3.0
- **`pop_overlay` sub-package improvements**:
  - `PopOverlay.dismissAllPops` added with optional `includeInvisible` and `except` parameters
  - `PopOverlay.replacePop` for atomically replacing an overlay with a new one
  - Added query helpers: `isVisibleById`, `getVisiblePops`, `getInvisiblePops`, `visibleCount`, `invisibleCount`
  - Added `shouldDismissOnEscapeKey` flag on `PopOverlayContent` to opt out of Escape key dismissal per overlay
  - Added `onMadeVisible` callback on `PopOverlayContent` (counterpart to `onMadeInvisible`)
  - Added `onDragStart` and `onDragEnd` callbacks on `PopOverlayContent`
  - Added `dragBounds` on `PopOverlayContent` to constrain dragging within a `Rect`
  - **`FrameDesign` additions**:
    - `subtitle` property for secondary text below the title
    - `titleBarColor` and `bottomBarColor` for per-popup color customization
    - `headerTrailingWidgets` for extra action widgets in the header
- **`bubble_label` sub-package improvements**:
  - Added `animationDuration` for custom show/dismiss timing
  - Added `showCurve` and `dismissCurve` for independent animation curves
  - Added `horizontalOffset` for horizontal positioning control
  - Added `showOnHover` flag to trigger label display on mouse hover
- **`s_bounceable` sub-package improvements**:
  - Added `onLongPress` callback
  - Added `curve` for custom bounce animation curve
  - Added `enableHapticFeedback` flag for tactile feedback on tap
- **`s_disabled` sub-package improvements**:
  - Added `applyGrayscale` flag to apply a grayscale filter when disabled
  - Added `disabledSemanticLabel` for custom accessibility label when disabled
  - Added `disabledChild` to show an alternative widget when disabled
- **`s_banner` sub-package improvements**:
  - Added `onTap` callback
  - Added `gradient` for gradient background support
  - Added `animateVisibility` to animate show/hide transitions
- **`s_glow` sub-package improvements**:
  - Added `onAnimationComplete` callback to Glow1 and Glow2
  - Added `gradient` support for multi-color glow effects in Glow1
- **`shaker` sub-package improvements**:
  - Added `ShakeController` for programmatic shake triggering via `controller.shake()`
- **`s_maintenance_button` sub-package improvements**:
  - Added `icon` for custom button icon
  - Added `showConfirmation` flag and `confirmationMessage` for confirmation dialog before action
- **`s_ink_button` sub-package improvements**:
  - Added `onHover` and `onFocusChange` callbacks
  - Added `hoverColor` for custom hover state color
  - Added `splashDuration` for custom splash animation timing
- **`settings_item` sub-package improvements**:
  - Added `subtitle`, `description`, and `trailing` to `ExpandableParameters`
  - Updated `copyWith`, `==`, and `hashCode` accordingly
- **`s_error_widget` sub-package improvements**:
  - Converted to `StatefulWidget` for expandable stack trace state
  - Added `errorCode`, `stackTrace` (expandable monospace view), `showCopyButton`, and `actions`
  - Copy button copies full error details to clipboard
- **`keystroke_listener` sub-package improvements**:
  - Added `actionHandlers` map for customizable intent callbacks per intent type
- **`s_context_menu` sub-package improvements**:
  - Added `disabled` and `shortcutHint` fields to `SContextMenuItem`
  - Disabled items render at reduced opacity with forbidden cursor
  - Shortcut hints display as right-aligned secondary text in menu items
- **`s_animated_tabs` sub-package improvements**:
  - Added `tabIcons` list for optional per-tab icons
  - Added `tabBadges` list for optional per-tab badge pills
- **`s_expendable_menu` sub-package improvements**:
  - Added `onExpansionChanged` callback to `SExpandableMenu`
  - Added `tooltip` and `disabled` fields to `SExpandableItem`
  - Disabled items render at reduced opacity with null tap handler
- **`s_future_button` sub-package improvements**:
  - Added `successDuration` and `errorDuration` for configurable state display timing
  - Added `loadingWidget` for custom loading indicator replacement
- **`s_gridview` sub-package improvements**:
  - Added `emptyStateWidget` to display when children list is empty
- **`ticker_free_circular_progress_indicator` sub-package improvements**:
  - Added `size` parameter (replaces hardcoded 36.0 diameter)
- **`soundsliced_tween_animation_builder` sub-package improvements**:
  - Added `delay` for pre-animation delay
  - Added `repeatCount` to limit number of auto-repeat cycles
- **`week_calendar` sub-package improvements**:
  - Added `minDate` and `maxDate` for date boundary constraints
  - Added `eventIndicatorDates` and `eventIndicatorColor` for event dot indicators on days
- **`s_client` sub-package improvements**:
  - Added `putJson<T>()` typed variant for PUT requests with JSON deserialization
  - Added `patchJson<T>()` typed variant for PATCH requests with JSON deserialization
  - Added `deleteJson<T>()` typed variant for DELETE requests with JSON deserialization
- **`soundsliced_dart_extensions` sub-package improvements**:
  - Added `String.truncate(maxLength, {ellipsis})` extension
  - Added `List<T>.groupBy<K>(keyOf)` extension for grouping elements by key
- **`s_liquid_pull_to_refresh` sub-package improvements**:
  - Added `triggerDistance` for customizable drag threshold
  - Added `onDragProgress` callback reporting drag progress (0.0 to 1.0)
- **`s_screenshot` sub-package performance improvements**:
  - Fixed `ui.Image` memory leak — native GPU resources are now properly disposed after byte extraction
  - Base64 encoding is now offloaded to a separate isolate via `compute()` on native platforms to avoid blocking the UI thread (falls back to main thread on web where isolates aren't available)
  - Replaced `Future.microtask(() {})` with `WidgetsBinding.instance.endOfFrame` for more reliable rendering pipeline synchronization
  - Fixed `ByteData` buffer view to use precise `offsetInBytes`/`lengthInBytes` instead of unbounded `asUint8List()`
- **`s_connectivity` sub-package improvements**:
  - **BREAKING:** Removed `NoInternetConnectionPopup` widget; connectivity warnings now use the Modal snackbar system
  - Added `showNoInternetSnackbar` static property to auto-show/dismiss a staggered snackbar on connectivity changes
  - Added `noInternetSnackbarMessage` parameter to `initialiseInternetConnectivityListener()` for custom messages
  - Added `toggleConnectivitySnackbar()` static method for manual snackbar control
  - Removed dependencies on `assorted_layout_widgets` and `sizer`
- **`s_modal` sub-package improvements**:
  - **BREAKING:** Renamed `showSuffixIcon` parameter to `showCloseIcon` in `Modal.showSnackbar()`
  - Replaced barrier `SBounceable` with `SInkButton` for ink-splash feedback and long-press dismiss support
  - Improved snackbar default layout: text uses `Flexible` instead of `Expanded`, consistent spacing/alignment
- **`signals_watch` sub-package improvements**:
  - Metadata is now always stored for signals created via `SignalsWatch.signal()`, ensuring `.reset()` works even without lifecycle callbacks
  - `onValueUpdated` callback now supports zero-parameter signatures (fallback invocation if one-parameter call fails)


## 1.2.7

- **`s_sidebar` sub-package improvements**:
  - Enhanced `SideBarController.activateSideBar` with additional customization options:
    - Added `dismissBarrierColor` parameter for custom barrier colors
    - Added `shouldBlurDismissBarrier` parameter for optional blur effect on barrier
    - Added `initState` callback for initialization logic
    - Added `onDismissed` callback to handle sidebar dismissal events

## 1.2.6

- **`pop_overlay` sub-package animation improvements**:
  - Added smooth fade-in animations to all popup types; fixes flash issue in `FrameDesign` popups by smoothly animating appearance during auto dynamic dimension calculation time
  - Extended animation durations for smoother transitions: blur background (400ms → 600ms), barrier fade (0.4-0.5s → 0.8-1.0s), and animated size (300ms → 500ms)
  - Added `borderRadius` support to example demos for better visual consistency
  - Optimized popup entrance animations with `Curves.fastEaseInToSlowEaseOut` for more natural motion

## 1.2.5

- **`pop_overlay` sub-package improvements**:
  - Replaced `pop_overlay`'s use of `MediaQuery.of(context).size` with `Size(100.w, 100.h)` for better responsive sizing using the `sizer` package throughout the overlay system
  - Improved cross-platform compatibility and responsive behavior
- **Example app enhancements**:
  - Wrapped `MaterialApp` with `ForcePhoneSizeOnWeb` for better web demo experience with consistent phone-sized viewport
  - Added comprehensive Pop Overlay Demo section in `s_widgets_example_screen.dart` showcasing draggable popup with blur effects, custom styling, and interactive features

## 1.2.4

- **`s_sidebar` & `pop_overlay` sub-packages upgrades**:
  - `s_sidebar`: Added default left alignment for sidebar activation, allowing the sidebar to stay anchored to the left while minimizing.
  - `pop_overlay`: Added `alignment` property to `PopOverlayContent` (defaulting to `Alignment.center`) and updated `_PopOverlayActivator` to support popup alignment.

## 1.2.3

- No longer exporting web exclusive packages (`universal_html`, `web`...)

## 1.2.2

- SDK constraint upgrade

## 1.2.1

- no longer depending on `web` ^1.1.1

## 1.2.0

- **`s_sidebar` & `pop_overlay` sub-packages upgrades**:
  - Added `animateFromOffset` to `activateSideBar` to allow animating the sidebar popup from a specific screen position (e.g., button tap location).
  - Added `curve` parameter to customize the animation curve.
  - Added `animationDuration` parameter to control the popup animation speed.
  - Added `useGlobalPosition` parameter to `activateSideBar` and `PopOverlay`, simplifying coordinate handling by automatically converting global tap positions.
  - Fixed an issue where `SSideBar` could error with infinite height constraints when used in an overlay.
  - Example app's showcases updated accordingly for both `s_sidebar` & `pop_overlay` sub-packages
- `README` updated

## 1.1.4

- removed some conflicting dependencies

## 1.1.3

- dependencies upgraded
- new dependencies added not used in this package but included for export convenience, so users don't have to add them separately when using the widgets that depend on them.

## 1.1.2

* all Flutter platforms made enabled

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).


## [1.1.1] - 2026-02-06
- README updated

## [1.1.0] - 2026-02-06
- full restructure of the package and subpackages + subpackages are exported so to be accessible by the `s_packages` users

## [1.0.3] - 2026-02-06
- s_packages.dart placed in the root folder, and its exports URLs fixed

## [1.0.2] - 2026-02-06
- s_packages.dart created, that exports all included sub packages

## [1.0.1] - 2026-02-06
- README and example gif updated

## [1.0.0] - 2026-02-05

### Added

#### Initial Release
This is the first public release of **s_packages**, a comprehensive collection of 43 Flutter packages designed to accelerate development and provide reusable UI components, utilities, and tools.

#### Package Categories

**UI Components (20 packages)**
- `bubble_label` - A bubble label widget for displaying tags and labels
- `s_animated_tabs` - Animated tab bar with smooth transitions
- `s_banner` - Customizable banner widget for notifications
- `s_button` - Custom button widget with advanced styling
- `s_context_menu` - Context menu widget for right-click interactions
- `s_disabled` - Widget wrapper for disabled state management
- `s_dropdown` - Dropdown widget with advanced features
- `s_error_widget` - Error display widget with customizable UI
- `s_expendable_menu` - Expandable menu widget for hierarchical navigation
- `s_future_button` - Button with Future-based async operations
- `s_ink_button` - Button with ink ripple effects
- `s_liquid_pull_to_refresh` - Liquid-style pull to refresh animation
- `s_maintenance_button` - Button for maintenance mode states
- `s_modal` - Modal dialog system with overlay management
- `s_standby` - Standby state widget for loading states
- `s_toggle` - Toggle switch widget
- `s_widgets` - Collection of reusable widgets
- `settings_item` - Settings item widget for configuration screens
- `ticker_free_circular_progress_indicator` - Progress indicator without ticker dependency

**Lists and Collections (2 packages)**
- `indexscroll_listview_builder` - ListView with index scrolling capabilities
- `s_gridview` - Enhanced grid view widget

**Animations (3 packages)**
- `s_bounceable` - Bounceable animation effects for interactive widgets
- `s_glow` - Glow effects and visual enhancements
- `shaker` - Shake animations for attention-grabbing effects
- `soundsliced_tween_animation_builder` - Custom tween animation builder

**Navigation (3 packages)**
- `pop_overlay` - Overlay management for navigation
- `pop_this` - Navigation utilities and helpers
- `s_sidebar` - Sidebar navigation component

**Networking (2 packages)**
- `s_client` - HTTP client utilities and helpers
- `s_connectivity` - Connectivity monitoring and status

**State Management (2 packages)**
- `signals_watch` - Signal watching utilities for reactive programming
- `states_rebuilder_extended` - Extended state management solutions

**Input & Interaction (1 package)**
- `keystroke_listener` - Keyboard event listener and handler

**Layout (1 package)**
- `s_offstage` - Offstage widget utilities for conditional rendering

**Platform Integration (1 package)**
- `s_webview` - WebView integration for embedded web content

**Utilities (4 packages)**
- `post_frame` - Post-frame callbacks for timing control
- `s_screenshot` - Screenshot capture utilities
- `s_time` - Time utilities and formatters
- `soundsliced_dart_extensions` - Dart language extensions

**Calendar (1 package)**
- `week_calendar` - Week-based calendar widget

#### Example Application
- Comprehensive example app showcasing all 43 packages
- Material Design 3 UI with light/dark theme support
- Package browser with search and category filtering
- Interactive demos for each package
- Example assets including GIF demonstrations

#### Documentation
- Complete README with installation and usage instructions
- Individual package documentation
- Code examples for basic and advanced usage
- GitHub repository with issue tracking

### Features
- ✨ 43 production-ready packages
- 📦 Unified package management
- 🎨 Material Design 3 support
- 🌓 Light and dark theme compatibility
- 📱 Cross-platform support (iOS, Android, Web, Desktop)
- 🔍 Comprehensive example app
- 📚 Extensive documentation
- ⚡ Performance optimized
- 🧪 Tested and validated

[1.0.0]: https://github.com/SoundSliced/s_packages/releases/tag/v1.0.0
