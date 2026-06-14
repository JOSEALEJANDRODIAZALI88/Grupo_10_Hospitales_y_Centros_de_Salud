import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final int totalCamas;
  final int disponibles;
  final int ocupadas;
  final int mantenimiento;

  const HomeScreen({
    super.key,
    required this.totalCamas,
    required this.disponibles,
    required this.ocupadas,
    required this.mantenimiento,
  });

  final Color colorVino = const Color(0xFF7B1E3A);
  final Color colorVinoClaro = const Color(0xFFB23A5B);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          tarjetaPrincipal(),
          const SizedBox(height: 16),
          tarjetaDescripcion(),
          const SizedBox(height: 16),
          tarjetaIndicadores(),
        ],
      ),
    );
  }

  Widget tarjetaPrincipal() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorVino,
            colorVinoClaro,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorVino.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        children: [
          Icon(
            Icons.local_hospital,
            size: 64,
            color: Colors.white,
          ),
          SizedBox(height: 12),
          Text(
            'Hospitales y Centros de Salud',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Simulador de Control de Camas y Salas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget tarjetaDescripcion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorVino.withValues(alpha: 0.22),
          width: 1.5,
        ),
      ),
      child: const Text(
        'Esta aplicacion permite simular la administracion de salas hospitalarias. Cada cama puede cambiar su estado a disponible, ocupada o mantenimiento. Los datos se actualizan automaticamente al presionar los botones.',
        textAlign: TextAlign.justify,
        style: TextStyle(
          fontSize: 16,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget tarjetaIndicadores() {
    return Column(
      children: [
        Row(
          children: [
            indicador('Total', totalCamas.toString(), colorVino, Icons.bed),
            const SizedBox(width: 10),
            indicador('Libres', disponibles.toString(), const Color(0xFF138A36), Icons.check_circle),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            indicador('Ocupadas', ocupadas.toString(), const Color(0xFFC62828), Icons.person),
            const SizedBox(width: 10),
            indicador('Mant.', mantenimiento.toString(), const Color(0xFFF57C00), Icons.build_circle),
          ],
        ),
      ],
    );
  }

  Widget indicador(String titulo, String valor, Color color, IconData icono) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          children: [
            Icon(icono, color: color, size: 34),
            const SizedBox(height: 8),
            Text(
              valor,
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              titulo,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}