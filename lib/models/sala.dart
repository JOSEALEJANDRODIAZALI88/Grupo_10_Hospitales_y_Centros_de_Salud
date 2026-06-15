import 'cama.dart';

class Sala {
  String nombre;
  String area;
  List<Cama> camas;

  Sala({
    required this.nombre,
    required this.area,
    required this.camas,
  });

  int contarEstado(EstadoCama estado) {
    return camas.where((cama) => cama.estado == estado).length;
  }

  double porcentajeOcupacion() {
    if (camas.isEmpty) {
      return 0;
    }

    final ocupadas = contarEstado(EstadoCama.ocupada);
    return ocupadas / camas.length;
  }
}