enum EstadoCama {
  disponible,
  ocupada,
  limpieza,
  mantenimiento,
  reservada,
}

enum PrioridadPaciente {
  baja,
  media,
  alta,
  critica,
}

String textoEstadoCama(EstadoCama estado) {
  switch (estado) {
    case EstadoCama.disponible:
      return 'Disponible';
    case EstadoCama.ocupada:
      return 'Ocupada';
    case EstadoCama.limpieza:
      return 'En limpieza';
    case EstadoCama.mantenimiento:
      return 'Mantenimiento';
    case EstadoCama.reservada:
      return 'Reservada';
  }
}

String textoPrioridad(PrioridadPaciente prioridad) {
  switch (prioridad) {
    case PrioridadPaciente.baja:
      return 'Baja';
    case PrioridadPaciente.media:
      return 'Media';
    case PrioridadPaciente.alta:
      return 'Alta';
    case PrioridadPaciente.critica:
      return 'Critica';
  }
}

class RegistroOcupacion {
  String id;
  String salaNombre;
  int camaNumero;
  String pacienteNombre;
  String ci;
  int edad;
  String motivoInternacion;
  String areaMedica;
  PrioridadPaciente prioridad;
  String medicoResponsable;
  DateTime fechaInicio;
  DateTime fechaFin;
  DateTime? fechaAlta;
  String observaciones;

  RegistroOcupacion({
    required this.id,
    required this.salaNombre,
    required this.camaNumero,
    required this.pacienteNombre,
    required this.ci,
    required this.edad,
    required this.motivoInternacion,
    required this.areaMedica,
    required this.prioridad,
    required this.medicoResponsable,
    required this.fechaInicio,
    required this.fechaFin,
    this.fechaAlta,
    required this.observaciones,
  });

  bool get activo => fechaAlta == null;

  DateTime get fechaIngreso => fechaInicio;

  set fechaIngreso(DateTime valor) {
    fechaInicio = valor;
  }
}

class Cama {
  int numero;
  EstadoCama estado;
  RegistroOcupacion? ocupacionActual;
  List<RegistroOcupacion> historial;

  Cama({
    required this.numero,
    this.estado = EstadoCama.disponible,
    this.ocupacionActual,
    List<RegistroOcupacion>? historial,
  }) : historial = historial ?? [];

  String get pacienteActual {
    return ocupacionActual?.pacienteNombre ?? '';
  }

  String get ciActual {
    return ocupacionActual?.ci ?? '';
  }
}