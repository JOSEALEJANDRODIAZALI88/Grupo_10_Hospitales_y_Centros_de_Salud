import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../models/sala.dart';

class ResumenScreen extends StatelessWidget {
  final int totalCamas;
  final int disponibles;
  final int ocupadas;
  final int mantenimiento;
  final List<Sala> salas;

  const ResumenScreen({
    super.key,
    required this.totalCamas,
    required this.disponibles,
    required this.ocupadas,
    required this.mantenimiento,
    required this.salas,
  });

  final Color colorVino = const Color(0xFF7B1E3A);
  final Color colorVinoOscuro = const Color(0xFF4A1024);
  final Color colorVerde = const Color(0xFF16A34A);
  final Color colorRojo = const Color(0xFFDC2626);
  final Color colorNaranja = const Color(0xFFF97316);

  String porcentaje(int valor, int total) {
    if (total == 0) {
      return '0.0%';
    }

    final resultado = (valor * 100) / total;
    return '${resultado.toStringAsFixed(1)}%';
  }

  double avance(int valor, int total) {
    if (total == 0) {
      return 0;
    }

    return valor / total;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const _FondoDecorado(),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
            child: Column(
              children: [
                _GlassCard(
                  borderRadius: 30,
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorVinoOscuro.withValues(alpha: 0.92),
                          colorVino.withValues(alpha: 0.82),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.analytics_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Estadisticas dinamicas',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          totalCamas.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 58,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Total de camas generadas',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _MetricCard(titulo: 'Libres', valor: disponibles.toString(), icono: Icons.check_circle_rounded, color: colorVerde)),
                    const SizedBox(width: 10),
                    Expanded(child: _MetricCard(titulo: 'Uso', valor: ocupadas.toString(), icono: Icons.person_rounded, color: colorRojo)),
                    const SizedBox(width: 10),
                    Expanded(child: _MetricCard(titulo: 'Mant.', valor: mantenimiento.toString(), icono: Icons.build_circle_rounded, color: colorNaranja)),
                  ],
                ),
                const SizedBox(height: 16),
                _GlassCard(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(Icons.meeting_room_rounded, color: colorVino, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        'Estadisticas por sala',
                        style: TextStyle(
                          color: colorVino,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...salas.map((sala) {
                  return _SalaResumenCard(
                    sala: sala,
                    colorVino: colorVino,
                    colorVerde: colorVerde,
                    colorRojo: colorRojo,
                    colorNaranja: colorNaranja,
                    porcentaje: porcentaje,
                    avance: avance,
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SalaResumenCard extends StatelessWidget {
  final Sala sala;
  final Color colorVino;
  final Color colorVerde;
  final Color colorRojo;
  final Color colorNaranja;
  final String Function(int valor, int total) porcentaje;
  final double Function(int valor, int total) avance;

  const _SalaResumenCard({
    required this.sala,
    required this.colorVino,
    required this.colorVerde,
    required this.colorRojo,
    required this.colorNaranja,
    required this.porcentaje,
    required this.avance,
  });

  @override
  Widget build(BuildContext context) {
    final total = sala.camas.length;
    final libres = sala.camas.where((cama) => cama.estado == EstadoCama.disponible).length;
    final ocupadas = sala.camas.where((cama) => cama.estado == EstadoCama.ocupada).length;
    final mantenimiento = sala.camas.where((cama) => cama.estado == EstadoCama.mantenimiento).length;
    int registros = 0;

    for (var cama in sala.camas) {
      registros += cama.historial.length;
    }

    return _GlassCard(
      borderRadius: 30,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.local_hospital_rounded, color: colorVino, size: 35),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  sala.nombre,
                  style: TextStyle(
                    color: colorVino,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '$registros registros',
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MiniMetric(label: 'Libres', value: libres, color: colorVerde)),
              const SizedBox(width: 8),
              Expanded(child: _MiniMetric(label: 'Uso', value: ocupadas, color: colorRojo)),
              const SizedBox(width: 8),
              Expanded(child: _MiniMetric(label: 'Mant.', value: mantenimiento, color: colorNaranja)),
            ],
          ),
          const SizedBox(height: 16),
          _BarraSala(titulo: 'Disponibles', valor: libres, total: total, color: colorVerde, porcentaje: porcentaje, avance: avance),
          const SizedBox(height: 10),
          _BarraSala(titulo: 'Ocupadas', valor: ocupadas, total: total, color: colorRojo, porcentaje: porcentaje, avance: avance),
          const SizedBox(height: 10),
          _BarraSala(titulo: 'Mantenimiento', valor: mantenimiento, total: total, color: colorNaranja, porcentaje: porcentaje, avance: avance),
        ],
      ),
    );
  }
}

class _BarraSala extends StatelessWidget {
  final String titulo;
  final int valor;
  final int total;
  final Color color;
  final String Function(int valor, int total) porcentaje;
  final double Function(int valor, int total) avance;

  const _BarraSala({
    required this.titulo,
    required this.valor,
    required this.total,
    required this.color,
    required this.porcentaje,
    required this.avance,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                titulo,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '${porcentaje(valor, total)} | $valor',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: avance(valor, total),
            minHeight: 11,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;

  const _MetricCard({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      child: Column(
        children: [
          Icon(icono, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final EdgeInsets? margin;

  const _GlassCard({
    required this.child,
    required this.padding,
    required this.borderRadius,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            width: double.infinity,
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.34),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.42),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _FondoDecorado extends StatelessWidget {
  const _FondoDecorado();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFF7F1F5),
            Color(0xFFF1E8ED),
            Color(0xFFECE3E8),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }
}