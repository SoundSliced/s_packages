// ignore_for_file: unused_element, unused_field, public_member_api_docs, sort_constructors_first, unnecessary_import

import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_web_frame/flutter_web_frame.dart';
import 'package:new_loading_indicator/new_loading_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';
import 'package:sizer/sizer.dart' show SizerExt, Sizer;

// Static widgets for performance optimization
class _StaticBuilderWidgets {
  static const waitingWidget = TickerFreeCircularProgressIndicator();
  static const emptyWidget = SizedBox.shrink();
  static const errorTextStyle = TextStyle(color: Colors.red);

  // Use static final for non-const constructors
  static final smallBorderRadius = BorderRadius.circular(6);

  static final defaultPadding = EdgeInsets.all(8);

  static final smallIconConstraints = BoxConstraints(
    minWidth: 10,
    minHeight: 10,
  );

  // Cached error widget factory
  static final Map<String, Widget> _errorWidgetCache = <String, Widget>{};

  static Widget getErrorWidget(dynamic error) {
    final errorString = 'Error: $error';
    return _errorWidgetCache.putIfAbsent(
      errorString,
      () => Text(errorString, style: errorTextStyle),
    );
  }
}

///**************  Keyboard Extensions  ****************** */
// The DismissKeybaord widget (it's reusable)
/// Gesture wrapper that dismisses keyboard focus when tapping outside inputs.
class DismissKeyboard extends StatelessWidget {
  final Widget child;
  const DismissKeyboard({super.key, required this.child});

  void onTap(BuildContext context) {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      FocusManager.instance.primaryFocus?.unfocus();
      KeyboardOverlay.removeOverlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: () => onTap(context), child: child);
  }
}

///***** -------------------------------------------------------------- */
///my own custom made: inspired by (and modified)
///https://medium.com/@seb_remy/how-to-add-done-button-in-flutter-ios-app-b45e52a30039

/// Small iOS-style "Done" accessory view used by [KeyboardOverlay].
class InputDoneView extends StatelessWidget {
  final void Function()? onTap;
  const InputDoneView({this.onTap, super.key});

  void onPressed(BuildContext context) {
    //execute the onTap function (if provided)
    onTap?.call();

    //remove the Done button Overlay
    KeyboardOverlay.removeOverlay();

    //pop out of the keyboard Focus
    FocusScope.of(context).requestFocus(FocusNode());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(top: 4.0, bottom: 4.0, right: 4.0),
          child: CupertinoButton(
            // color: Colors.yellow.shade100.withValues(alpha: 0.95),
            padding: const EdgeInsets.only(
              top: 4.0,
              bottom: 4.0,
              right: 5,
              left: 5,
            ),
            onPressed: () => onPressed(context),
            child: Text(
              "Done",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
                color: Colors.blue.shade900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//************************************** */

/// Utility class to show/remove a floating keyboard "Done" button overlay.
class KeyboardOverlay {
  static const String _layerId = 'keyboard_overlay_done';
  static void Function()? onTapProvided;

  static void showDoneButtonOverlay({
    required BuildContext context,
    void Function()? onTap,
  }) {
    if (OverlayInterleaveManager.containsLayer(_layerId)) {
      return;
    }

    //get the onTap provided (if any) so to pass it to the Done Button Overlay
    onTapProvided = onTap;

    OverlayInterleaveManager.registerLayer(
      id: _layerId,
      activationOrder: OverlayActivationOrder.next(),
      stackLevel: PopOverlayStackLevels.overlay,
      context: context,
      builder: () => const _KeyboardDoneLayer(),
    );
  }

  static void removeOverlay() {
    OverlayInterleaveManager.unregisterLayer(_layerId);
    // Note: onTapProvided is called in InputDoneView.onPressed, not here
    // to avoid double-calling when Done button is tapped
  }
}

/// Positions [InputDoneView] above the keyboard for [KeyboardOverlay].
class _KeyboardDoneLayer extends StatelessWidget {
  const _KeyboardDoneLayer();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: MediaQuery.of(context).viewInsets.bottom,
      right: 0.0,
      left: 0.0,
      child: InputDoneView(onTap: KeyboardOverlay.onTapProvided),
    );
  }
}

///**********************    **************************** */
///

/// Thin wrapper around `LoadingIndicator` with common transform options.
class SLoadingIndicator extends StatefulWidget {
  final Indicator indicatorType;
  final List<Color>? colors;
  final Color? backgroundColor;
  final double? strokeWidth;
  final Color? pathBackgroundColor;
  final bool pause;
  final double? scale;
  final double? scaleX;
  final double? scaleY;
  final Offset? origin;
  final AlignmentGeometry alignment;
  final bool transformHitTests;
  final FilterQuality? filterQuality;

  const SLoadingIndicator({
    this.indicatorType = Indicator.circleStrokeSpin,
    this.colors,
    this.backgroundColor,
    this.strokeWidth,
    this.pathBackgroundColor,
    this.pause = false,
    this.scale,
    this.scaleX,
    this.scaleY,
    this.origin,
    this.alignment = AlignmentDirectional.center,
    this.transformHitTests = true,
    this.filterQuality,
    super.key,
  });

  @override
  State<SLoadingIndicator> createState() => _SLoadingIndicatorState();
}

class _SLoadingIndicatorState extends State<SLoadingIndicator> {
  // new_loading_indicator 4 pauses through a controller instead of a flag.
  final _controller = LoadingIndicatorController();

  @override
  void initState() {
    super.initState();
    if (widget.pause) _controller.pause();
  }

  @override
  void didUpdateWidget(SLoadingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pause != oldWidget.pause) {
      widget.pause ? _controller.pause() : _controller.resume();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    return Align(
      alignment: widget.alignment,
      child: Transform.scale(
        scale: widget.scale ?? 1.0,
        scaleX: widget.scaleX,
        scaleY: widget.scaleY,
        origin: widget.origin,
        alignment: widget.alignment,
        transformHitTests: widget.transformHitTests,
        filterQuality: widget.filterQuality,
        child: LoadingIndicator(
          indicatorType: widget.indicatorType,
          colors: widget.colors,
          backgroundColor: widget.backgroundColor,
          strokeWidth: widget.strokeWidth,
          pathBackgroundColor: widget.pathBackgroundColor,
          controller: _controller,
        ),
      ),
    );
  }
}

//-------------------------------------//
/// Base state class that guards `setState` calls when the widget is unmounted.
class MountedState<T extends StatefulWidget> extends State<T> {
  @override
  Widget build(BuildContext context) {
    return Container(); //returns void widget if not mounted
  }

  @override
  void setState(VoidCallback fn) {
    //only calls setState when mounted
    if (mounted) {
      super.setState(fn);
    } else {
      // For debugging purposes, can log when setState is called on an unmounted widget
      // Future.delayed(
      //   Duration.zero,
      // () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          super.setState(fn);
        }
      });
    }
  }
}

//-------------------------------------//

//Extension to add Material Widget when needed
/// Generic widget extension utilities (material wrapper, tooltip, styling).
extension GenericExtensions<dynamics extends Widget> on Widget {
  //extension to add Material to any widget
  Material addMaterialWidget() {
    return Material(
      type: MaterialType.transparency,
      clipBehavior: Clip.hardEdge,
      borderRadius: BorderRadius.circular(20),
      color: Colors.transparent,
      child: this,
    );
  }

  //extension to add Tooltip to any widget
  Tooltip addTooltipWidget(String toolTip) {
    Widget widget = this;
    return Tooltip(message: toolTip, child: widget);
  }

  /// set parent widget in center
  //https://howtoflutter.dev/how-to-add-opacity-color-filter-to-an-image-in-flutter/
  //and
  //https://www.kindacode.com/article/flutter-colorfiltered/
  Widget colorFilter([ColorFilter? colorFilter]) {
    return ColorFiltered(
      colorFilter:
          colorFilter ??
          const ColorFilter.mode(Colors.transparent, BlendMode.color),
      child: this,
    );
  }

  Widget borderRadius([BorderRadiusGeometry? borderRadius]) {
    return FittedBox(
      fit: BoxFit.contain,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(12.0),
        child: this,
      ),
    );
  }

  Widget boxDecoration([BoxDecoration? boxDecoration]) {
    return Container(decoration: boxDecoration, child: this);
  }
}

//******************************************************** */

//Snackbar extensions to BuildContext (as per Supabase: https://supabase.com/docs/guides/with-flutter#get-the-api-keys)
/// Convenience snackbar helpers on [BuildContext].
extension ShowSnackBar on BuildContext {
  void showSnackBar({
    required String message,
    Color backgroundColor = Colors.white,
  }) {
    // Use a post-frame callback to ensure the context is valid
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Verify the context is still mounted and valid
      if (!mounted) return;

      Modal.showSnackbar(
        context: this,
        text: message,
        backgroundColor: backgroundColor,
        textColor:
            ThemeData.estimateBrightnessForColor(backgroundColor) ==
                Brightness.light
            ? Colors.black87
            : Colors.white,
      );
    });
  }

  void showErrorSnackBar({required String message}) {
    showSnackBar(message: message, backgroundColor: Colors.red);
  }
}

//******************************************************** */

/// Lightweight configurable divider (horizontal or vertical).
class SDivider extends StatelessWidget {
  final double? lineThickness, lineLength, lineOpacity;
  final Color? lineColor;
  final bool isVertical;
  final EdgeInsetsGeometry widthPadding;
  const SDivider({
    super.key,
    this.lineLength,
    this.lineThickness,
    this.lineColor,
    this.lineOpacity,
    this.widthPadding = EdgeInsets.zero,
    this.isVertical = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widthPadding,
      child: Container(
        height:
            (isVertical ? lineLength : lineThickness) ??
            (isVertical ? 100.h : 5),
        width:
            (isVertical ? lineThickness : lineLength) ??
            (isVertical ? 5 : 100.w),
        color: lineColor ?? Colors.black.withValues(alpha: lineOpacity ?? 0.5),
      ),
    );
  }
}

//*************** STextButton Widget **************/

/// Pre-styled text button powered by [SButton].
class STextButton extends StatelessWidget {
  final void Function(Offset offset)? onTap;
  final Color? backgroundColor;
  final double? height, width;
  final String? buttonTitle;
  final TextStyle? textStyle;
  final double? backgroundColorOpacity, scale;
  final BorderRadiusGeometry? buttonBorderRadius;
  final EdgeInsetsGeometry? buttonContentPadding;
  final BoxShape? buttonShape;
  final Widget? prefixIcon, midIcon, suffixIcon;
  final BoxBorder? border;

  const STextButton({
    super.key,
    this.onTap,
    this.backgroundColor,
    this.buttonTitle,
    this.textStyle,
    this.backgroundColorOpacity,
    this.buttonBorderRadius,
    this.buttonShape,
    this.buttonContentPadding,
    this.prefixIcon,
    this.midIcon,
    this.suffixIcon,
    this.scale,
    this.height,
    this.width,
    this.border,
  });

  void _onTap(Offset offset) {
    //call the given onTap function
    onTap?.call(offset);
  }

  @override
  Widget build(BuildContext context) {
    return SButton(
      onTap: (offset) => _onTap(offset),
      alignment: Alignment.center,
      child: Transform.scale(
        scale: scale ?? 1,
        child: Container(
          height: height ?? 60,
          width: width ?? 100,
          padding: _StaticBuilderWidgets.defaultPadding,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: buttonShape ?? BoxShape.rectangle,
            border: border,
            color: backgroundColor != null
                ? backgroundColor!.withValues(
                    alpha: backgroundColorOpacity ?? 0.8,
                  )
                : Colors.green.withValues(alpha: backgroundColorOpacity ?? 0.8),
            // borderRadius is only valid for BoxShape.rectangle
            borderRadius:
                (buttonShape ?? BoxShape.rectangle) == BoxShape.rectangle
                ? (buttonBorderRadius ??
                      _StaticBuilderWidgets.smallBorderRadius)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              //prefix Icon
              if (prefixIcon != null) Flexible(child: prefixIcon!),

              //Button Title
              if (midIcon == null)
                Expanded(
                  flex: 4,
                  child: Text(
                    buttonTitle ?? "Button",
                    textAlign: TextAlign.center,
                    style:
                        textStyle ??
                        TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black.withValues(alpha: 0.5),
                        ),
                  ),
                ),

              if (midIcon != null) Flexible(child: Center(child: midIcon!)),

              //suffix Icon
              if (suffixIcon != null) Flexible(child: suffixIcon!),
            ],
          ),
        ),
      ),
    );
  }
}

//****************************** */

//https://blog.gskinner.com/archives/2020/09/flutter-tricks-widget-size-position.html
/// Returns global top-left position for the widget associated with [context].
Offset? getWidgetPosition(BuildContext context) {
  RenderBox? box = context.findRenderObject() as RenderBox?;
  return box?.localToGlobal(Offset.zero);
}

//https://blog.gskinner.com/archives/2020/09/flutter-tricks-widget-size-position.html
/// Returns the rendered size for the widget associated with [context].
Size? getWidgetSize(BuildContext context) {
  RenderBox? box = context.findRenderObject() as RenderBox?;
  return box?.size;
}

//******************************* */

/// Compact icon button with optional label and splash behavior.
class SIconButton extends StatelessWidget {
  final void Function(Offset offset)? onTap;
  final double? size;
  final Color? color, splashColor;
  final BorderRadius? splashBorderRadius;
  final IconData? iconData;
  final bool isActive;
  final Widget? customIcon;
  final String? label;
  const SIconButton({
    super.key,
    this.onTap,
    this.size,
    this.color,
    this.splashColor,
    this.splashBorderRadius,
    this.iconData,
    this.isActive = true,
    this.customIcon,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SButton(
            onTap: onTap,
            isActive: isActive,
            borderRadius: splashBorderRadius ?? BorderRadius.circular(12),
            splashColor: splashColor,
            child:
                customIcon ??
                Icon(
                  iconData ?? Icons.square_rounded,
                  size: size,
                  color: color,
                ),
          ),
          if (label != null && label!.isNotEmpty)
            Text(
              label!,
              style: TextStyle(
                fontSize: 9,
                color: color ?? Colors.black.withValues(alpha: 0.5),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

//******************************* */

//******************************* */

/// Applies static or animated blur to its [child].
class SBlur extends StatelessWidget {
  final Widget child;
  final bool isEnabled, isAnimated;
  final double blurAmountOnX, blurAmountOnY;
  final Duration? animationDuration;
  const SBlur({
    super.key,
    required this.child,
    this.isEnabled = true,
    this.isAnimated = false,
    this.blurAmountOnX = 7,
    this.blurAmountOnY = 7,
    this.animationDuration,
  });

  @override
  Widget build(BuildContext context) {
    // Return child directly when blur is disabled
    if (!isEnabled && !isAnimated) return child;

    return isAnimated == false
        ? ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: blurAmountOnX,
              sigmaY: blurAmountOnY,
              tileMode: TileMode.decal,
            ),
            child: child,
          )
        : child.animate(
            key: ValueKey("SBlur${child.hashCode}"),
            effects: isAnimated == true
                ? [BlurEffect(duration: animationDuration ?? 0.3.sec)]
                : [],
          );
  }
}

// Helper widget to measure child size during layout
/// Reports child size changes after layout via [onChange].
class MeasureChildSizeWidget extends StatelessWidget {
  final Widget child;

  final void Function(Size size) onChange;

  const MeasureChildSizeWidget({
    required this.child,
    required this.onChange,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use addPostFrameCallback to get the size after layout
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final renderBox = context.findRenderObject() as RenderBox?;
          if (renderBox != null) {
            final newSize = renderBox.size;

            onChange(newSize);
          }
        });

        // Return the child directly; size measurement is handled in the callback
        return child;
      },
    );
  }
}

//************************************************ */

/// Wraps app content in a phone-sized frame on web for demo/testing layouts.
class ForcePhoneSizeOnWeb extends StatefulWidget {
  final Widget child;
  final Size? size;
  final Function(Size)? onSizeChange;
  const ForcePhoneSizeOnWeb({
    super.key,
    required this.child,
    this.size,
    this.onSizeChange,
  });

  @override
  State<ForcePhoneSizeOnWeb> createState() => _ForcePhoneSizeOnWebState();
}

class _ForcePhoneSizeOnWebState extends State<ForcePhoneSizeOnWeb> {
  Size? _lastReportedSize;

  void _notifySizeChangeIfNeeded(Size newSize) {
    if (widget.onSizeChange == null || _lastReportedSize == newSize) return;

    _lastReportedSize = newSize;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onSizeChange?.call(newSize);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return FlutterWebFrame(
          maximumSize: widget.size ?? const Size(420.0, 812.0),
          enabled:
              kIsWeb, // default is enable, when disable content is full size
          backgroundColor: const Color.fromARGB(
            255,
            13,
            36,
            55,
          ).withValues(alpha: 1),
          builder: (context) => LayoutBuilder(
            builder: (context, constraints) {
              final frameSize = Size(
                constraints.maxWidth,
                constraints.maxHeight,
              );
              _notifySizeChangeIfNeeded(frameSize);

              return Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  border: kIsWeb ? Border.all(width: 8) : null,
                  borderRadius: kIsWeb
                      ? BorderRadius.circular(35)
                      : BorderRadius.zero,
                ),
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: kIsWeb
                        ? BorderRadius.circular(30)
                        : BorderRadius.zero,
                  ),
                  child: widget.child,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

//************************************ */

/// Animated blur container with configurable transition duration.
class SAnimatedBlur extends StatefulWidget {
  final Widget? child;
  final double? opacity;
  final Duration? duration;
  final bool isBlurred;
  final BorderRadiusGeometry? borderRadius;
  const SAnimatedBlur({
    super.key,
    this.child,
    this.opacity,
    this.borderRadius,
    this.duration,
    this.isBlurred = false,
  });

  @override
  State<SAnimatedBlur> createState() => _SAnimatedBlurState();
}

class _SAnimatedBlurState extends State<SAnimatedBlur> {
  bool _isBlurred = false;

  @override
  void initState() {
    super.initState();
    // Trigger animation on next frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _isBlurred = widget.isBlurred);
      }
    });
  }

  @override
  void didUpdateWidget(SAnimatedBlur oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Animate when isAnimated changes
    if (oldWidget.isBlurred != widget.isBlurred) {
      setState(() => _isBlurred = widget.isBlurred);
    }
  }

  @override
  Widget build(BuildContext context) {
    return STweenAnimationBuilder<double>(
      key: ValueKey(_isBlurred),
      tween: Tween<double>(
        begin: _isBlurred ? 0.0 : 1.0,
        end: _isBlurred ? 1.0 : 0.0,
      ),
      duration: widget.duration ?? 0.3.sec,
      curve: Curves.easeOut,
      builder: (context, value, child) => ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: value * 10.0,
          sigmaY: value * 10.0,
          tileMode: TileMode.decal,
        ),
        child: ClipRRect(
          borderRadius: widget.borderRadius ?? BorderRadius.circular(32),
          child: Opacity(
            opacity: widget.opacity ?? 1.0,
            child: widget.child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

//************************************ */

/// Scroll helper that ensures focused fields remain visible above the keyboard.
class ScrollTextFormFieldWhenKeyboardIsShown extends StatefulWidget {
  final Widget child;
  const ScrollTextFormFieldWhenKeyboardIsShown({
    super.key,
    required this.child,
  });

  @override
  State<ScrollTextFormFieldWhenKeyboardIsShown> createState() =>
      _ScrollTextFormFieldWhenKeyboardIsShownState();
}

class _ScrollTextFormFieldWhenKeyboardIsShownState
    extends State<ScrollTextFormFieldWhenKeyboardIsShown> {
  final _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus == true) {
      if (mounted) {
        final renderObject = context.findRenderObject();
        if (renderObject != null) {
          Scrollable.ensureVisible(
            context,
            alignment: 0.5,
            duration: const Duration(milliseconds: 200),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      reverse: true,
      child: Focus(focusNode: _focusNode, child: widget.child),
    );
  }
}

//************************************ */

/// Small toggle button used for expand/collapse interactions.
class ExpandCollapseButton extends StatelessWidget {
  final bool isExpanded;
  final ValueChanged<bool> onTap;

  const ExpandCollapseButton({
    super.key,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SButton(
      onTap: (pos) => onTap(!isExpanded),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.blue.shade100.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade800, width: 0.5),
        ),
        child: Icon(
          isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          size: 12,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }
}

//************************************ */

/// Standard clear button for text-field suffix usage.
class TextFormFieldClearButton extends StatelessWidget {
  final Function? onPressed;
  const TextFormFieldClearButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    // TextFormField Suffix Widget for clear button
    if (onPressed == null) return const SizedBox.shrink();

    return Padding(
      padding: 3.rightPad,
      child: SButton(
        onTap: (p) => onPressed?.call(),
        tooltipMessage: "Clear",
        child: SizedBox(
          width: 10,
          height: 10,
          child: const Icon(Icons.clear, color: Colors.redAccent, size: 11),
        ),
      ),
    );
  }
}

//************************************ */
