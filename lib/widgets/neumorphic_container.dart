import 'package:flutter/material.dart';

class NeumorphicContainer extends StatelessWidget {
  final Widget child;
  final double depth;
  final double borderRadius;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const NeumorphicContainer({
    super.key,
    required this.child,
    this.depth = 8,
    this.borderRadius = 16,
    this.color,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? const Color(0xFFEEEEEE);
    
    return Container(
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: _darkenColor(baseColor, 0.2),
            offset: Offset(depth / 2, depth / 2),
            blurRadius: depth,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: _lightenColor(baseColor, 0.8),
            offset: Offset(-depth / 2, -depth / 2),
            blurRadius: depth,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color _lightenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}

class NeumorphicButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final double depth;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const NeumorphicButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.backgroundColor,
    this.depth = 8,
    this.borderRadius = 12,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = backgroundColor ?? const Color(0xFFEEEEEE);
    final isDisabled = onPressed == null;

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: isDisabled
              ? [
                  BoxShadow(
                    color: _darkenColor(baseColor, 0.1),
                    offset: Offset(depth / 4, depth / 4),
                    blurRadius: depth / 2,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: _lightenColor(baseColor, 0.4),
                    offset: Offset(-depth / 4, -depth / 4),
                    blurRadius: depth / 2,
                    spreadRadius: 1,
                  ),
                ]
              : [
                  BoxShadow(
                    color: _darkenColor(baseColor, 0.2),
                    offset: Offset(depth / 2, depth / 2),
                    blurRadius: depth,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: _lightenColor(baseColor, 0.8),
                    offset: Offset(-depth / 2, -depth / 2),
                    blurRadius: depth,
                    spreadRadius: 1,
                  ),
                ],
        ),
        padding: padding ?? const EdgeInsets.symmetric(vertical: 16),
        child: child,
      ),
    );
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color _lightenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}

class NeumorphicIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;

  const NeumorphicIcon({
    super.key,
    required this.icon,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? const Color(0xFFEEEEEE);
    
    return Container(
      decoration: BoxDecoration(
        color: baseColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _darkenColor(baseColor, 0.2),
            offset: const Offset(4, 4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: _lightenColor(baseColor, 0.8),
            offset: const Offset(-4, -4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.5),
        child: Icon(
          icon,
          size: size,
          color: const Color(0xFF2E3239),
        ),
      ),
    );
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color _lightenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}
