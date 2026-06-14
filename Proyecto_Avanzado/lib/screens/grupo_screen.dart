import 'package:flutter/material.dart';

class GrupoScreen extends StatelessWidget {
  const GrupoScreen({super.key});

  final Color colorVino = const Color(0xFF7B1E3A);
  final Color colorVinoClaro = const Color(0xFFB23A5B);

  @override
  Widget build(BuildContext context) {
    final integrantes = [
      ['64', 'Jose Alejandro', 'Diaz', 'Ali', '64232489'],
      ['127', 'Diego Anderson', 'Quisbert', 'Condori', '62432771'],
      ['130', 'Camila Susana', 'Quispe', 'Lopez', '69864581'],
      ['137', 'Eynar Aaron', 'Tarifa', 'Duran', '77507566'],
      ['141', 'Ariel Alejandro', 'Terrazas', 'Zalles', '71516271'],
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          tarjetaGrupo(),
          const SizedBox(height: 16),
          tablaIntegrantes(integrantes),
          const SizedBox(height: 16),
          tarjetaPropuesta(),
        ],
      ),
    );
  }

  Widget tarjetaGrupo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorVino,
            colorVinoClaro,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.groups,
            color: Colors.white,
            size: 60,
          ),
          SizedBox(height: 10),
          Text(
            'Grupo 10',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Los Ponchos Rojos De Senkata',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Hospitales y Centros de Salud',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget tablaIntegrantes(List<List<String>> integrantes) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorVino.withValues(alpha: 0.22),
          width: 1.5,
        ),
      ),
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
          const SizedBox(height: 12),
          Column(
            children: integrantes.map((item) {
              return integranteCard(item);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget integranteCard(List<String> item) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorVino.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorVino,
            child: Text(
              item[0],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${item[1]} ${item[2]} ${item[3]}\nCelular: ${item[4]}',
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget tarjetaPropuesta() {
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
      child: Column(
        children: [
          Text(
            'Propuesta Avanzada',
            style: TextStyle(
              color: colorVino,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'App Avanzado: Simulador de Control de Camas y Salas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Proyecto M.A.S.-I.P.S.P. Modulo de Administracion en Salud e Integracion de Pacientes, Salas y Procedimientos',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}