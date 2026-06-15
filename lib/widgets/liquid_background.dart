import 'dart:math';
import 'package:flutter/material.dart';
import 'app_colors.dart';

class LiquidBackground extends StatelessWidget {
  const LiquidBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _LiquidBackgroundPainter(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.fondoHospital,
        ),
      ),
    );
  }
}

class _LiquidBackgroundPainter extends CustomPainter {
  const _LiquidBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paintVino = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.vino.withValues(alpha: 0.20),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.08, size.height * 0.15),
          radius: max(size.width, size.height) * 0.42,
        ),
      );

    final paintAzul = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.hospitalAzul.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.96, size.height * 0.32),
          radius: max(size.width, size.height) * 0.38,
        ),
      );

    final paintVerde = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.hospitalVerde.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.18, size.height * 0.88),
          radius: max(size.width, size.height) * 0.35,
        ),
      );

    final paintNaranja = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.hospitalNaranja.withValues(alpha: 0.13),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.88, size.height * 0.90),
          radius: max(size.width, size.height) * 0.30,
        ),
      );

    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.15),
      max(size.width, size.height) * 0.42,
      paintVino,
    );

    canvas.drawCircle(
      Offset(size.width * 0.96, size.height * 0.32),
      max(size.width, size.height) * 0.38,
      paintAzul,
    );

    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.88),
      max(size.width, size.height) * 0.35,
      paintVerde,
    );

    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.90),
      max(size.width, size.height) * 0.30,
      paintNaranja,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}