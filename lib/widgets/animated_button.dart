import 'package:flutter/material.dart';
import '../theme/lumina_theme.dart';

enum ButtonVariant { primary, secondary, ghost, danger }

class AnimatedButton extends StatefulWidget {
  final VoidCallback onTap;
  final String? title;
  final Widget? icon;
  final ButtonVariant variant;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final Widget? customContent;

  const AnimatedButton({
    super.key,
    required this.onTap,
    this.title,
    this.icon,
    this.variant = ButtonVariant.primary,
    this.padding,
    this.textStyle,
    this.customContent,
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _controller.forward();
  
  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap();
  }
  
  void _onTapCancel() => _controller.reverse();

  Color get _backgroundColor {
    switch (widget.variant) {
      case ButtonVariant.primary:
        return LuminaTheme.primary;
      case ButtonVariant.secondary:
        return LuminaTheme.textLight;
      case ButtonVariant.danger:
        return LuminaTheme.danger;
      case ButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color get _textColor {
    switch (widget.variant) {
      case ButtonVariant.primary:
      case ButtonVariant.danger:
        return LuminaTheme.textLight;
      case ButtonVariant.secondary:
        return LuminaTheme.background;
      case ButtonVariant.ghost:
        return LuminaTheme.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Container(
                padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: widget.customContent ?? Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) widget.icon!,
                    if (widget.icon != null && widget.title != null) const SizedBox(width: 8),
                    if (widget.title != null)
                      Text(
                        widget.title!,
                        style: widget.textStyle ?? TextStyle(
                          color: _textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
