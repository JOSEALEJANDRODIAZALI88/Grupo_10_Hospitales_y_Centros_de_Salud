import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../models/sala.dart';

class ControlScreen extends StatelessWidget {
  final List<Sala> salas;
  final void Function(Cama cama, EstadoCama estado) cambiarEstado;
  final void Function(Cama cama) ocuparCama;

  const ControlScreen({
    super.key,
    required this.salas,
    required this.cambiarEstado,
    required this.ocuparCama,
  });

  final Color colorVino = const Color(0xFF7B1E3A);

  String textoEstado(EstadoCama estado) {
    if (estado == EstadoCama.disponible) {
      return 'Disponible';
    }

    if (estado == EstadoCama.ocupada) {
      return 'Ocupada';
    }

    return 'Mantenimiento';
  }

  Color colorEstado(EstadoCama estado) {
    if (estado == EstadoCama.disponible) {
      return const Color(0xFF138A36);
    }

    if (estado == EstadoCama.ocupada) {
      return const Color(0xFFC62828);
    }

    return const Color(0xFFF57C00);
  }

  IconData iconoEstado(EstadoCama estado) {
    if (estado == EstadoCama.disponible) {
      return Icons.check_circle;
    }

    if (estado == EstadoCama.ocupada) {
      return Icons.person;
    }

    return Icons.build_circle;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: salas.map((sala) {
        return tarjetaSala(sala);
      }).toList(),
    );
  }

  Widget tarjetaSala(Sala sala) {
    int libres = sala.camas.where((cama) => cama.estado == EstadoCama.disponible).length;
    int ocupadas = sala.camas.where((cama) => cama.estado == EstadoCama.ocupada).length;
    int mantenimiento = sala.camas.where((cama) => cama.estado == EstadoCama.mantenimiento).length;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              CircleAvatar(
                backgroundColor: colorVino,
                child: const Icon(
                  Icons.meeting_room,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sala.nombre,
                      style: TextStyle(
                        color: colorVino,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      sala.area,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              etiqueta('Libres: $libres', const Color(0xFF138A36)),
              const SizedBox(width: 8),
              etiqueta('Ocupadas: $ocupadas', const Color(0xFFC62828)),
              const SizedBox(width: 8),
              etiqueta('Mant: $mantenimiento', const Color(0xFFF57C00)),
            ],
          ),
          const SizedBox(height: 14),
          Column(
            children: sala.camas.map((cama) {
              return tarjetaCama(cama);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget etiqueta(String texto, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: 0.28),
          ),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget tarjetaCama(Cama cama) {
    Color color = colorEstado(cama.estado);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.32),
          width: 1.4,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                iconoEstado(cama.estado),
                color: color,
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cama ${cama.numero}',
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  textoEstado(cama.estado),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (cama.estado == EstadoCama.ocupada) const SizedBox(height: 8),
          if (cama.estado == EstadoCama.ocupada)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                cama.paciente,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              botonEstado(
                texto: 'Libre',
                color: const Color(0xFF138A36),
                accion: () {
                  cambiarEstado(cama, EstadoCama.disponible);
                },
              ),
              const SizedBox(width: 8),
              botonEstado(
                texto: 'Ocupar',
                color: const Color(0xFFC62828),
                accion: () {
                  ocuparCama(cama);
                },
              ),
              const SizedBox(width: 8),
              botonEstado(
                texto: 'Mant.',
                color: const Color(0xFFF57C00),
                accion: () {
                  cambiarEstado(cama, EstadoCama.mantenimiento);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget botonEstado({
    required String texto,
    required Color color,
    required VoidCallback accion,
  }) {
    return Expanded(
      child: SizedBox(
        height: 42,
        child: ElevatedButton(
          onPressed: accion,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(texto),
        ),
      ),
    );
  }
}