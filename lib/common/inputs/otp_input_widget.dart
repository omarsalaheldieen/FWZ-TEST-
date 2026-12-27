import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// OTP boxes backed by one hidden TextField, so the iOS keyboard never
/// dismisses between digits. The page renders the error text itself.
class OtpInputWidget extends StatefulWidget {
  final int length;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError; // turns all box borders red
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;

  final double? boxWidth;
  final double? boxHeight;
  final Color? filledBoxColor;
  final Color? errorColor;

  const OtpInputWidget({
    super.key,
    required this.length,
    required this.controller,
    required this.focusNode,
    this.hasError = false,
    this.onCompleted,
    this.onChanged,
    this.boxWidth,
    this.boxHeight,
    this.filledBoxColor,
    this.errorColor,
  });

  @override
  State<OtpInputWidget> createState() => _OtpInputWidgetState();
}

class _OtpInputWidgetState extends State<OtpInputWidget>
    with SingleTickerProviderStateMixin {
  String _code = '';

  // Blinking cursor
  late final AnimationController _cursorController;
  late final Animation<double> _cursorOpacity;

  @override
  void initState() {
    super.initState();
    _code = widget.controller.text;
    widget.controller.addListener(_onControllerChanged);
    widget.focusNode.addListener(_onFocusChanged);

    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _cursorOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _cursorController, curve: Curves.easeInOut),
    );
  }

  void _onControllerChanged() {
    final raw = widget.controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    final clamped = raw.length > widget.length
        ? raw.substring(0, widget.length)
        : raw;

    if (clamped != widget.controller.text) {
      widget.controller.value = TextEditingValue(
        text: clamped,
        selection: TextSelection.collapsed(offset: clamped.length),
      );
      return;
    }

    if (clamped != _code) {
      setState(() => _code = clamped);
      widget.onChanged?.call(clamped);

      if (clamped.length == widget.length) {
        widget.focusNode.unfocus();
        widget.onCompleted?.call(clamped);
      }
    }
  }

  void _onFocusChanged() {
    setState(() {});
    if (widget.focusNode.hasFocus) {
      _cursorController.repeat(reverse: true);
    } else {
      _cursorController.stop();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    _cursorController.dispose();
    super.dispose();
  }

  void _requestFocus() {
    if (!widget.focusNode.hasFocus) {
      widget.focusNode.requestFocus();
    }
  }

  int get _activeCursorIndex {
    if (_code.length >= widget.length) return widget.length - 1;
    return _code.length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Event themes: cell colours from the theme tokens.
    final errorColor =
        widget.errorColor ?? context.eventColorOr((p) => p.statusDangerFg, fwz: () => Colors.red);
    final outlineColor = widget.hasError
        ? errorColor
        : (context.eventColorOr((p) => p.borderStrong, fwz: () => theme.colorScheme.outline));
    final focusedColor = widget.hasError
        ? errorColor
        : (context.eventColorOr((p) => p.borderFocus, fwz: () => theme.colorScheme.primary));
    final isFocused = widget.focusNode.hasFocus;
    final cursorIndex = _activeCursorIndex;
    final resolvedBoxWidth = widget.boxWidth ?? 50.w;
    final resolvedBoxHeight = widget.boxHeight ?? 48.h;

    return GestureDetector(
      onTap: _requestFocus,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          // Digit boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.length, (i) {
              final isActiveBox = isFocused && i == cursorIndex;
              final hasDigit = i < _code.length;
              final digit = hasDigit ? _code[i] : '';

              final borderColor = widget.hasError
                  ? errorColor
                  : (isActiveBox ? focusedColor : outlineColor);
              final borderWidth = (isActiveBox && !widget.hasError) ? 2.0 : 1.5;

              Widget boxContent;
              if (isActiveBox && !hasDigit) {
                boxContent = AnimatedBuilder(
                  animation: _cursorOpacity,
                  builder: (_, _) => Opacity(
                    opacity: _cursorOpacity.value,
                    child: Container(
                      width: 2,
                      height: 22.h,
                      decoration: BoxDecoration(
                        color: focusedColor,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                );
              } else if (isActiveBox && hasDigit) {
                // Active filled box: digit, then the blinking caret
                boxContent = Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      digit,
                      style: context.eventText.or(EventTextKind.titleLg, fwz: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      )),
                    ),
                    const SizedBox(width: 1),
                    AnimatedBuilder(
                      animation: _cursorOpacity,
                      builder: (_, _) => Opacity(
                        opacity: _cursorOpacity.value,
                        child: Container(
                          width: 2,
                          height: 16.h,
                          decoration: BoxDecoration(
                            color: focusedColor,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                boxContent = Text(
                  digit,
                  style: context.eventText.or(EventTextKind.titleLg, fwz: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  )),
                );
              }

              return Container(
                width: resolvedBoxWidth,
                height: resolvedBoxHeight,
                decoration: BoxDecoration(
                  color:
                      widget.filledBoxColor ??
                      context.eventColorOr((p) => p.bgSurface, fwz: () => theme.colorScheme.secondaryContainer),
                  borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),

                  border: Border.all(color: borderColor, width: borderWidth),
                ),
                alignment: Alignment.center,
                child: boxContent,
              );
            }),
          ),

          // Hidden TextField that holds the digits
          Positioned(
            left: 0,
            top: 0,
            child: SizedBox(
              width: 1,
              height: 1,
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: widget.length,
                  autofocus: false,
                  enableInteractiveSelection: false,
                  showCursor: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
