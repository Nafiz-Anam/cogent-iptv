import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A TV-aware card that renders a focus highlight and handles DPAD_CENTER selection.
class FocusableCard extends StatefulWidget {
  const FocusableCard({
    required this.child,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.borderRadius = 10,
    this.focusColor,
    super.key,
  });

  final Widget child;
  final VoidCallback onPressed;
  final FocusNode? focusNode;
  final bool autofocus;
  final double borderRadius;
  final Color? focusColor;

  @override
  State<FocusableCard> createState() => _FocusableCardState();
}

class _FocusableCardState extends State<FocusableCard> {
  bool _isFocused = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final focusColor = widget.focusColor ??
        Theme.of(context).colorScheme.primary;

    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onFocusChange: (focused) => setState(() => _isFocused = focused),
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.select ||
                event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.gameButtonA)) {
          setState(() => _isPressed = true);
          return KeyEventResult.handled;
        }
        if (event is KeyUpEvent &&
            (event.logicalKey == LogicalKeyboardKey.select ||
                event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.gameButtonA)) {
          setState(() => _isPressed = false);
          widget.onPressed();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onPressed,
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          transform: () {
              final s = _isPressed ? 0.95 : (_isFocused ? 1.05 : 1.0);
              return Matrix4.identity()..scaleByDouble(s, s, 1.0, 1.0);
            }(),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: _isFocused
                ? Border.all(color: focusColor, width: 3)
                : Border.all(color: Colors.transparent, width: 3),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: focusColor.withOpacity(0.4),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
