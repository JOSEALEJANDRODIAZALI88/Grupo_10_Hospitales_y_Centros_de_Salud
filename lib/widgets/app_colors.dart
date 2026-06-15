import 'package:flutter/material.dart';
import '../models/cama.dart';

class AppColors {
  static const Color vino = Color(0xFF7B1E3A);
  static const Color vinoOscuro = Color(0xFF4A1024);
  static const Color vinoClaro = Color(0xFFA8325A);

  static const Color hospitalVerde = Color(0xFF16A34A);
  static const Color hospitalRojo = Color(0xFFDC2626);
  static const Color hospitalNaranja = Color(0xFFF59E0B);
  static const Color hospitalGris = Color(0xFF6B7280);
  static const Color hospitalAzul = Color(0xFF2563EB);

  static const Color fondo = Color(0xFFF6F1F4);
  static const Color fondoAzulado = Color(0xFFEAF3F2);
  static const Color fondoClaro = Color(0xFFFAF7F9);

  static const Color texto = Color(0xFF111827);
  static const Color textoSuave = Color(0xFF6B7280);

  static const LinearGradient fondoHospital = LinearGradient(
    colors: [
      Color(0xFFF8F1F5),
      Color(0xFFEAF3F2),
      Color(0xFFFDF9FB),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradientePrincipal = LinearGradient(
    colors: [
      vinoOscuro,
      vino,
      vinoClaro,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient gradienteEstado(EstadoCama estado) {
    final color = AppColors.estado(estado);

    return LinearGradient(
      colors: [
        color.withValues(alpha: 0.22),
        Colors.white.withValues(alpha: 0.70),
        color.withValues(alpha: 0.08),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static Color estado(EstadoCama estado) {
    switch (estado) {
      case EstadoCama.disponible:
        return hospitalVerde;
      case EstadoCama.ocupada:
        return hospitalRojo;
      case EstadoCama.limpieza:
        return hospitalNaranja;
      case EstadoCama.mantenimiento:
        return hospitalGris;
      case EstadoCama.reservada:
        return hospitalAzul;
    }
  }

  static Color prioridad(PrioridadPaciente prioridad) {
    switch (prioridad) {
      case PrioridadPaciente.baja:
        return hospitalVerde;
      case PrioridadPaciente.media:
        return hospitalAzul;
      case PrioridadPaciente.alta:
        return hospitalNaranja;
      case PrioridadPaciente.critica:
        return hospitalRojo;
    }
  }
}