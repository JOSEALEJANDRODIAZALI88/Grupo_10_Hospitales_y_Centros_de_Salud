import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final EdgeInsets? margin;
  final Color? tintColor;
  final bool intense;
  final bool glow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 26,
    this.margin,
    this.tintColor,
    this.intense = true,
    this.glow = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = tintColor ?? Colors.white;

    return RepaintBoundary(
      child: Container(
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: glow
              ? [
            BoxShadow(
              color: color.withValues(alpha: 0.10),
              blurRadius: intense ? 18 : 12,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ]
              : [],
        ),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: intense ? 0.86 : 0.76),
                color.withValues(alpha: intense ? 0.10 : 0.07),
                Colors.white.withValues(alpha: intense ? 0.74 : 0.66),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.90),
              width: 1.2,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}