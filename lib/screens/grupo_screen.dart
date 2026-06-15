import 'dart:ui';
import 'package:flutter/material.dart';

class GrupoScreen extends StatelessWidget {
  const GrupoScreen({super.key});

  final Color colorVino = const Color(0xFF7B1E3A);
  final Color colorVinoOscuro = const Color(0xFF4A1024);
  final Color colorRosa = const Color(0xFFB23A5B);

  @override
  Widget build(BuildContext context) {
    final integrantes = [
      ['64', 'Jose Alejandro Diaz Ali', '64232489'],
      ['127', 'Diego Anderson Quisbert Condori', '62432771'],
      ['130', 'Camila Susana Quispe Lopez', '69864581'],
      ['137', 'Eynar Aaron Tarifa Duran', '77507566'],
      ['141', 'Ariel Alejandro Terrazas Zalles', '71516271'],
    ];

    return Stack(
      children: [
        const _FondoDecorado(),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
            child: Column(
              children: [
                _GlassCard(
                  borderRadius: 30,
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorVinoOscuro.withValues(alpha: 0.90),
                          colorVino.withValues(alpha: 0.84),
                          colorRosa.withValues(alpha: 0.78),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Container(
                          width: 74,
                          height: 74,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.30),
                            ),
                          ),
                          child: const Icon(
                            Icons.groups_rounded,
                            color: Colors.white,
                            size: 42,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Grupo 10',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Los Ponchos Rojos De Senkata',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: const Text(
                            'Hospitales y Centros de Salud',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _GlassCard(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.assignment_rounded, color: colorVino, size: 26),
                          const SizedBox(width: 8),
                          Text(
                            'Proyecto',
                            style: TextStyle(
                              color: colorVino,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Simulador de Control de Camas y Salas',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Proyecto M.A.S.-I.P.S.P. Modulo de Administracion en Salud e Integracion de Pacientes, Salas y Procedimientos.',
                        style: TextStyle(
                          color: Color(0xFF4B5563),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _GlassCard(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Text(
                        'Integrantes',
                        style: TextStyle(
                          color: colorVino,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...integrantes.map(
                            (item) => _IntegranteCard(
                          numero: item[0],
                          nombre: item[1],
                          celular: item[2],
                          colorVino: colorVino,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _IntegranteCard extends StatelessWidget {
  final String numero;
  final String nombre;
  final String celular;
  final Color colorVino;

  const _IntegranteCard({
    required this.numero,
    required this.nombre,
    required this.celular,
    required this.colorVino,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.50),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorVino.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorVino,
                  colorVino.withValues(alpha: 0.82),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                numero,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              '$nombre\nCelular: $celular',
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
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

  const _GlassCard({
    required this.child,
    required this.padding,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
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
      child: Stack(
        children: const [
          Positioned(
            top: -60,
            right: -20,
            child: _Bubble(size: 170, color: Color(0x66B23A5B)),
          ),
          Positioned(
            top: 230,
            left: -30,
            child: _Bubble(size: 140, color: Color(0x665AC8FA)),
          ),
          Positioned(
            bottom: 40,
            right: -20,
            child: _Bubble(size: 160, color: Color(0x666EE7B7)),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final Color color;

  const _Bubble({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}