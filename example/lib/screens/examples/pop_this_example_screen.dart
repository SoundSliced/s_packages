import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class PopThisExampleScreen extends StatefulWidget {
  const PopThisExampleScreen({super.key});

  @override
  State<PopThisExampleScreen> createState() => _PopThisExampleScreenState();
}

class _PopThisExampleScreenState extends State<PopThisExampleScreen> {
  String _lastEvent = 'Tap any button below to test PopThis features.';

  void _logEvent(String message) {
    if (!mounted) return;
    setState(() {
      _lastEvent = message;
    });
  }

  void _refreshStatus() {
    if (!mounted) return;
    setState(() {});
  }

  void _dismissEverything() {
    PopThis.dismissSecondaryTempPopThis();
    PopThis.dismissPopThis();
    PopThis.dismissErrorOverlay();
    PopThis.dismissSuccessOverlay();
    PopOverlay.clearAll();
    Modal.dismissAll();
    _logEvent('Dismissed all PopThis, PopOverlay, and Modal layers.');
  }

  // ---------------------------------------------------------------------------
  // Section 1: Basic Popups
  // ---------------------------------------------------------------------------

  void _showSimplePopup() {
    PopThis.pop(
      context: context,
      onDismiss: () => _logEvent('Simple Popup dismissed.'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.layers, size: 42, color: Colors.deepPurple),
              const SizedBox(height: 12),
              const Text(
                'Simple Popup',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap outside on the blurred barrier or press Escape to dismiss.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => PopThis.animatedDismissPopThis(),
                child: const Text('Animated Dismiss'),
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent('Opened Simple Popup.');
  }

  void _showTimedPopup() {
    PopThis.pop(
      context: context,
      duration: const Duration(seconds: 4),
      showTimer: true,
      onDismiss: () => _logEvent('Timed Popup auto-dismissed (or closed).'),
      child: const SizedBox(
        width: 260,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer, size: 40, color: Colors.orange),
              SizedBox(height: 10),
              Text(
                'Auto-Dismiss Popup',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Closes automatically in 4 seconds with a countdown ring.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent('Opened 4s Timed Popup.');
  }

  void _showLockedBarrierPopup() {
    PopThis.pop(
      context: context,
      shouldDismissWhenTappingBackgroundOverlay: false,
      dismissBarrierColor: Colors.indigo.withValues(alpha: 0.45),
      onDismiss: () => _logEvent('Locked Barrier Popup dismissed.'),
      child: SizedBox(
        width: 270,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, size: 40, color: Colors.indigo),
              const SizedBox(height: 10),
              const Text(
                'Locked Barrier',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tapping outside will NOT close this popup. Use the button or Escape.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => PopThis.animatedDismissPopThis(),
                child: const Text('Unlock & Close'),
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent('Opened Locked Barrier Popup.');
  }

  void _showNoBlurInstantPopup() {
    PopThis.pop(
      context: context,
      shouldBlurBackgroundOverlayLayer: false,
      shouldAnimatePopup: false,
      popUpAnimationDuration: 0,
      hasShadow: false,
      dismissBarrierColor: Colors.black.withValues(alpha: 0.35),
      onDismiss: () => _logEvent('Instant No-Blur Popup dismissed.'),
      child: SizedBox(
        width: 260,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bolt, size: 40, color: Colors.amber),
              const SizedBox(height: 8),
              const Text(
                'No Blur · Instant · No Shadow',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Skips BackdropFilter completely and renders with 0s animation.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => PopThis.dismissPopThis(),
                child: const Text('Immediate Dismiss'),
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent('Opened Instant No-Blur Popup.');
  }

  // ---------------------------------------------------------------------------
  // Section 2: Custom Styling & Positioning
  // ---------------------------------------------------------------------------

  void _showGradientStyledPopup() {
    PopThis.pop(
      context: context,
      popBackgroundColor: Colors.purple.shade50,
      backgroundOverlayGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.deepPurple.withValues(alpha: 0.55),
          Colors.pink.withValues(alpha: 0.45),
        ],
      ),
      backgroundOverlaySplashColor: Colors.white.withValues(alpha: 0.25),
      overlayBackgroundBorderRadius: BorderRadius.circular(24),
      popupBorderPadding: const EdgeInsets.all(20),
      popShadow: BoxShadow(
        color: Colors.deepPurple.withValues(alpha: 0.45),
        blurRadius: 24,
        spreadRadius: 2,
        offset: const Offset(0, 12),
      ),
      popUpAnimationDuration: 0.55,
      newWidgetResizeAnimationCurve: Curves.elasticOut,
      onDismiss: () => _logEvent('Gradient Styled Popup dismissed.'),
      child: SizedBox(
        width: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 48, color: Colors.purple.shade700),
            const SizedBox(height: 12),
            const Text(
              'Gradient & Custom Shadow',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Uses backgroundOverlayGradient, custom BoxShadow, elasticOut curve, and splash color.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
    _logEvent('Opened Gradient Styled Popup.');
  }

  void _showOffsetPositionedPopup() {
    PopThis.pop(
      context: context,
      popPositionOffset: const Offset(20, 90),
      shouldBeMarginned: true,
      shouldBlurBackgroundOverlayLayer: true,
      onDismiss: () => _logEvent('Offset Positioned Popup dismissed.'),
      child: SizedBox(
        width: 250,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.open_with, color: Colors.teal),
                  SizedBox(width: 8),
                  Text(
                    'Offset (20, 90)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Positioned from top-left with SafeArea margins instead of centered.',
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => PopThis.animatedDismissPopThis(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent('Opened Offset Positioned Popup.');
  }

  // ---------------------------------------------------------------------------
  // Section 3: History Stack & Secondary Temp Pop
  // ---------------------------------------------------------------------------

  void _showHistoryWizardStep(int step) {
    PopThis.pop(
      context: context,
      shouldSaveThisPop: true,
      backButtonBackgroundColor: Colors.deepPurple.shade100,
      backButtonIconColor: Colors.deepPurple.shade900,
      onDismiss: step == 1 ? () => _logEvent('History Wizard closed.') : null,
      child: SizedBox(
        width: 270,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Chip(label: Text('Step $step of 3')),
              const SizedBox(height: 10),
              Text(
                step == 1
                    ? 'History Stack Root'
                    : step == 2
                        ? 'Stacked Page 2'
                        : 'Final Step (3)',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                step == 1
                    ? 'Push Step 2 to see the automatic back button appear above the card.'
                    : 'Use the back arrow above or the buttons below to navigate history.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (step < 3)
                    FilledButton(
                      onPressed: () => _showHistoryWizardStep(step + 1),
                      child: Text('Next (Step ${step + 1})'),
                    ),
                  if (step > 1)
                    OutlinedButton(
                      onPressed: () => PopThis.animatedDismissPopThis(
                        shouldPopBackToPreviousWidget: true,
                      ),
                      child: const Text('Pop Back'),
                    ),
                  OutlinedButton(
                    onPressed: () {
                      PopThis.pop(
                        context: context,
                        shouldSaveThisPop: false,
                        popBackgroundColor: Colors.amber.shade50,
                        child: const SizedBox(
                          width: 250,
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Replaced entire stack!\n(shouldSaveThisPop: false)\nNo back button shown.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    },
                    child: const Text('Replace (Unsaved)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (step == 1) _logEvent('Started 3-step History Wizard.');
  }

  void _showPrimaryWithSecondaryDemo() {
    PopThis.pop(
      context: context,
      onDismiss: () => _logEvent('Primary Popup (with secondary demo) closed.'),
      child: SizedBox(
        width: 270,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.filter_2, size: 40, color: Colors.blue),
              const SizedBox(height: 10),
              const Text(
                'Primary Popup',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Open an isolated Secondary Temp Pop on top. Dismissing it leaves this primary popup intact.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _openSecondaryTempPop,
                icon: const Icon(Icons.add_to_queue),
                label: const Text('Open Secondary Temp Pop'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => PopThis.animatedDismissPopThis(),
                child: const Text('Close Primary'),
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent('Opened Primary Popup for Secondary Temp demo.');
  }

  void _openSecondaryTempPop() {
    PopThis.pop(
      context: context,
      isSecondaryTemporarySinglePop: true,
      popBackgroundColor: Colors.teal.shade50,
      dismissBarrierColor: Colors.teal.withValues(alpha: 0.35),
      onDismiss: () =>
          _logEvent('Secondary Temp Pop dismissed (primary kept).'),
      child: SizedBox(
        width: 240,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.layers_outlined, size: 38, color: Colors.teal),
              const SizedBox(height: 8),
              const Text(
                'Secondary Temp Pop',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap outside, press Escape, or click below — the primary popup underneath stays alive!',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => PopThis.animatedDismissSecondaryTempPopThis(),
                child: const Text('Dismiss Secondary Only'),
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent('Opened Secondary Temp Pop above Primary.');
  }

  // ---------------------------------------------------------------------------
  // Section 4: Error & Success Overlays
  // ---------------------------------------------------------------------------

  void _showSuccessToast() {
    PopThis.showSuccessOverlay(
      successMessage: 'Operation completed successfully!',
      duration: const Duration(seconds: 2),
      onDismiss: () => _logEvent('Success Toast dismissed.'),
    );
    _logEvent('Triggered Success Message Toast (2s).');
  }

  void _showErrorToast() {
    PopThis.showErrorOverlay(
      errorMessage: 'Something went wrong while saving.',
      duration: const Duration(seconds: 2),
      onDismiss: () => _logEvent('Error Toast dismissed.'),
    );
    _logEvent('Triggered Error Message Toast (2s).');
  }

  void _showSuccessFlash() {
    PopThis.showSuccessOverlay(
      duration: const Duration(milliseconds: 280),
      onDismiss: () => _logEvent('Success Flash completed.'),
    );
  }

  void _showErrorFlash() {
    PopThis.showErrorOverlay(
      duration: const Duration(milliseconds: 280),
      onDismiss: () => _logEvent('Error Flash completed.'),
    );
  }

  // ---------------------------------------------------------------------------
  // Section 5: s_modoverlay Mix-Layering (Modal Dialog / Sheet / PopOverlay)
  // ---------------------------------------------------------------------------

  void _showModalDialogThenPopThis() {
    Modal.show(
      id: 'pop_this_mix_dialog',
      modalType: ModalType.dialog,
      onDismissed: () => _logEvent('Base Modal Dialog dismissed.'),
      builder: () => Container(
        width: 300,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.web_asset, size: 42, color: Colors.blue),
            const SizedBox(height: 10),
            const Text(
              's_modal Dialog (Base Layer)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Launch PopThis on top to verify barrier handoff and independent dismissal.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                PopThis.pop(
                  context: context,
                  popBackgroundColor: Colors.deepPurple.shade50,
                  onDismiss: () => _logEvent(
                    'PopThis dismissed — barrier handed back to Modal Dialog.',
                  ),
                  child: SizedBox(
                    width: 250,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'PopThis Above s_modal',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Dismissing me keeps the s_modal Dialog open underneath. '
                            'You can also test Modal.dismissAll() below — PopThis stays open!',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton(
                                onPressed: () =>
                                    PopThis.animatedDismissPopThis(),
                                child: const Text('Close PopThis'),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  Modal.dismissAll();
                                  _logEvent(
                                    'Modal.dismissAll() called — PopThis preserved!',
                                  );
                                },
                                child: const Text('Modal.dismissAll()'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              child: const Text('Open PopThis on Top'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Modal.dismissById('pop_this_mix_dialog'),
              child: const Text('Close Modal Dialog'),
            ),
          ],
        ),
      ),
    );
    _logEvent('Opened s_modal Dialog for mix-layering.');
  }

  void _showModalSheetThenPopThis() {
    Modal.show(
      id: 'pop_this_mix_sheet',
      modalType: ModalType.sheet,
      size: 290,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      onDismissed: () => _logEvent('s_modal Bottom Sheet dismissed.'),
      builder: () => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              's_modal Bottom Sheet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Trigger PopThis popups or toasts directly from a bottom sheet.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton(
                  onPressed: _showSimplePopup,
                  child: const Text('PopThis Over Sheet'),
                ),
                OutlinedButton(
                  onPressed: _showSuccessToast,
                  child: const Text('Success Toast'),
                ),
                TextButton(
                  onPressed: () => Modal.dismissById('pop_this_mix_sheet'),
                  child: const Text('Close Sheet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    _logEvent('Opened s_modal Bottom Sheet.');
  }

  void _showPopOverlayThenPopThis() {
    PopOverlay.addPop(
      PopOverlayContent(
        id: 'pop_this_mix_popoverlay',
        shouldDismissOnBackgroundTap: true,
        isDraggeable: true,
        frameDesign: const FrameDesign(
          title: 'PopOverlay (Draggable)',
          subtitle: 'Mix-layer with PopThis & Snackbar',
          titlePrefixIcon: Icons.picture_in_picture_alt,
          showCloseButton: true,
          showBottomButtonBar: false,
          width: 310,
          height: 230,
        ),
        widget: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Drag this PopOverlay around, then launch PopThis or a Snackbar on top.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton(
                    onPressed: () {
                      PopThis.pop(
                        context: context,
                        child: SizedBox(
                          width: 240,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'PopThis Over PopOverlay',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () {
                                    Modal.showSnackbar(
                                      text: 'Snackbar from inside PopThis!',
                                      backgroundColor: Colors.teal,
                                    );
                                  },
                                  child: const Text('Trigger s_modal Snackbar'),
                                ),
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: () =>
                                      PopThis.animatedDismissPopThis(),
                                  child: const Text('Close PopThis'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    child: const Text('Open PopThis'),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        PopOverlay.removePop('pop_this_mix_popoverlay'),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      context: context,
    );
    _logEvent('Opened Draggable PopOverlay.');
  }

  void _launchFullMixStack() {
    PopOverlay.addPop(
      PopOverlayContent(
        id: 'mix_stack_pop_overlay',
        shouldDismissOnBackgroundTap: true,
        borderRadius: BorderRadius.circular(16),
        widget: Container(
          width: 290,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Layer 1: PopOverlay',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text('Bottom of the 4-layer mix stack.'),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => PopOverlay.removePop('mix_stack_pop_overlay'),
                child: const Text('Close Layer 1'),
              ),
            ],
          ),
        ),
      ),
      context: context,
    );

    Modal.show(
      id: 'mix_stack_modal',
      modalType: ModalType.dialog,
      builder: () => Container(
        width: 270,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Layer 2: s_modal Dialog',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text('Sits above PopOverlay, below PopThis.'),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Modal.dismissById('mix_stack_modal'),
              child: const Text('Close Layer 2'),
            ),
          ],
        ),
      ),
    );

    PopThis.pop(
      context: context,
      popBackgroundColor: Colors.purple.shade50,
      child: SizedBox(
        width: 250,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Layer 3: PopThis Primary',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text('Sits above s_modal Dialog.'),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () => PopThis.animatedDismissPopThis(),
                child: const Text('Close Layer 3'),
              ),
            ],
          ),
        ),
      ),
    );

    PopThis.pop(
      context: context,
      isSecondaryTemporarySinglePop: true,
      popBackgroundColor: Colors.green.shade50,
      child: SizedBox(
        width: 230,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Layer 4: PopThis Secondary',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text(
                'Topmost layer! Press Escape or tap outside repeatedly to peel layers 4 → 3 → 2 → 1.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () => PopThis.animatedDismissSecondaryTempPopThis(),
                child: const Text('Peel Layer 4'),
              ),
            ],
          ),
        ),
      ),
    );
    _logEvent(
        'Launched 4-layer mix stack (PopOverlay → Modal → PopThis → Secondary).');
  }

  // ---------------------------------------------------------------------------
  // UI Builders
  // ---------------------------------------------------------------------------

  Widget _buildSectionTitle(String title, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final layers = OverlayInterleaveManager.layers;
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.monitor_heart_outlined, size: 18),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Live Overlay Status',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh status',
                  visualDensity: VisualDensity.compact,
                  onPressed: _refreshStatus,
                  icon: const Icon(Icons.refresh, size: 18),
                ),
                TextButton(
                  onPressed: _dismissEverything,
                  child: const Text('Clear All'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'PopThis: ${PopThis.isPopThisActive()} · '
              'Secondary: ${PopThis.isSecondaryPopThisActive()} · '
              'Modal: ${Modal.isActive} · '
              'PopOverlay: ${PopOverlay.isActive}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              'Interleave layers (${layers.length}): '
              '${layers.isEmpty ? "none" : layers.map((l) => l.id).join(" → ")}',
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
            const Divider(height: 14),
            Text(_lastEvent, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PopThis Example')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          _buildStatusCard(),
          _buildSectionTitle('1. Basic Popups', Icons.chat_bubble_outline),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: _showSimplePopup,
                child: const Text('Simple Popup'),
              ),
              ElevatedButton(
                onPressed: _showTimedPopup,
                child: const Text('4s Timer Popup'),
              ),
              ElevatedButton(
                onPressed: _showLockedBarrierPopup,
                child: const Text('Locked Barrier'),
              ),
              ElevatedButton(
                onPressed: _showNoBlurInstantPopup,
                child: const Text('No Blur · 0s Instant'),
              ),
            ],
          ),
          _buildSectionTitle(
              '2. Styling & Positioning', Icons.palette_outlined),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: _showGradientStyledPopup,
                child: const Text('Gradient + Custom Shadow'),
              ),
              ElevatedButton(
                onPressed: _showOffsetPositionedPopup,
                child: const Text('Offset (20, 90) Popup'),
              ),
            ],
          ),
          _buildSectionTitle('3. History Stack & Secondary Pop', Icons.layers),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showHistoryWizardStep(1),
                icon: const Icon(Icons.format_list_numbered, size: 18),
                label: const Text('3-Step History Wizard'),
              ),
              ElevatedButton.icon(
                onPressed: _showPrimaryWithSecondaryDemo,
                icon: const Icon(Icons.filter_2, size: 18),
                label: const Text('Primary + Secondary Temp'),
              ),
            ],
          ),
          _buildSectionTitle(
            '4. Error & Success Overlays',
            Icons.notifications_active_outlined,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: _showSuccessToast,
                icon: const Icon(Icons.check_circle, color: Colors.green),
                label: const Text('Success Toast'),
              ),
              ElevatedButton.icon(
                onPressed: _showErrorToast,
                icon: const Icon(Icons.error, color: Colors.red),
                label: const Text('Error Toast'),
              ),
              OutlinedButton(
                onPressed: _showSuccessFlash,
                child: const Text('Success Flash'),
              ),
              OutlinedButton(
                onPressed: _showErrorFlash,
                child: const Text('Error Flash'),
              ),
            ],
          ),
          _buildSectionTitle(
            '5. s_modoverlay Mix-Layering',
            Icons.stacked_bar_chart,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: _showModalDialogThenPopThis,
                child: const Text('Modal Dialog → PopThis'),
              ),
              FilledButton.tonal(
                onPressed: _showModalSheetThenPopThis,
                child: const Text('Bottom Sheet → PopThis'),
              ),
              FilledButton.tonal(
                onPressed: _showPopOverlayThenPopThis,
                child: const Text('PopOverlay → PopThis + Snack'),
              ),
              FilledButton.icon(
                onPressed: _launchFullMixStack,
                icon: const Icon(Icons.auto_awesome_motion, size: 18),
                label: const Text('4-Layer Mix Stack'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
