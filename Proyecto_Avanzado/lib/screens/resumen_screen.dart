import 'package:flutter/material.dart';

class ResumenScreen extends StatelessWidget {
  final int totalCamas;
  final int disponibles;
  final int ocupadas;
  final int mantenimiento;

  const ResumenScreen({
    super.key,
    required this.totalCamas,
    required this.disponibles,
    required this.ocupadas,
    required this.mantenimiento,
  });

  final Color colorVino = const Color(0xFF7B1E3A);

  String porcentaje(int valor) {
    if (totalCamas == 0) {
      return '0%';
    }

    double resultado = (valor * 100) / totalCamas;
    return '${resultado.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          tarjetaResumen(),
          const SizedBox(height: 16),
          barra('Camas disponibles', disponibles, const Color(0xFF138A36), Icons.check_circle),
          barra('Camas ocupadas', ocupadas, const Color(0xFFC62828), Icons.person),
          barra('Camas en mantenimiento', mantenimiento, const Color(0xFFF57C00), Icons.build_circle),
        ],
      ),
    );
  }

  Widget tarjetaResumen() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorVino.withValues(alpha: 0.22),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 13,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.analytics,
            color: colorVino,
            size: 56,
          ),
          const SizedBox(height: 10),
          Text(
            'Resumen General',
            style: TextStyle(
              color: colorVino,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            totalCamas.toString(),
            style: TextStyle(
              color: colorVino,
              fontSize: 54,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Total de camas registradas',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget barra(String titulo, int valor, Color color, IconData icono) {
    double avance = totalCamas == 0 ? 0 : valor / totalCamas;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withValues(alpha: 0.30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icono,
                color: color,
                size: 30,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titulo,
                  style: TextStyle(
                    color: color,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: avance,
            minHeight: 12,
            color: color,
            backgroundColor: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          const SizedBox(height: 8),
          Text(
            '$valor camas | ${porcentaje(valor)}',
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}