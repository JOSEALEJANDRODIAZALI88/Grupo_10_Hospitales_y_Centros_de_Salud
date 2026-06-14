enum EstadoCama {
  disponible,
  ocupada,
  mantenimiento,
}

class Cama {
  int numero;
  EstadoCama estado;
  String paciente;

  Cama({
    required this.numero,
    this.estado = EstadoCama.disponible,
    this.paciente = '',
  });
}