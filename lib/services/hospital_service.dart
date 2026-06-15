import 'package:flutter/material.dart';
import '../data/hospital_data.dart';
import '../models/cama.dart';
import '../models/sala.dart';

class HospitalService extends ChangeNotifier {
  List<Sala> salas = HospitalData.salasIniciales();
  List<RegistroOcupacion> historialGeneral = [];

  int get totalSalas {
    return salas.length;
  }

  int get totalCamas {
    int total = 0;

    for (var sala in salas) {
      total += sala.camas.length;
    }

    return total;
  }

  int contarCamasPorEstado(EstadoCama estado) {
    int total = 0;

    for (var sala in salas) {
      total += sala.contarEstado(estado);
    }

    return total;
  }

  int get camasDisponibles {
    return contarCamasPorEstado(EstadoCama.disponible);
  }

  int get camasOcupadas {
    return contarCamasPorEstado(EstadoCama.ocupada);
  }

  int get camasLimpieza {
    return contarCamasPorEstado(EstadoCama.limpieza);
  }

  int get camasMantenimiento {
    return contarCamasPorEstado(EstadoCama.mantenimiento);
  }

  int get camasReservadas {
    return contarCamasPorEstado(EstadoCama.reservada);
  }

  int get pacientesActivos {
    int total = 0;

    for (var sala in salas) {
      for (var cama in sala.camas) {
        if (cama.ocupacionActual != null) {
          total++;
        }
      }
    }

    return total;
  }

  double get porcentajeOcupacionGeneral {
    if (totalCamas == 0) {
      return 0;
    }

    return camasOcupadas / totalCamas;
  }

  List<RegistroOcupacion> get ocupacionesActivas {
    final lista = <RegistroOcupacion>[];

    for (var sala in salas) {
      for (var cama in sala.camas) {
        if (cama.ocupacionActual != null) {
          lista.add(cama.ocupacionActual!);
        }
      }
    }

    return lista;
  }

  Sala? buscarSala(String nombre) {
    try {
      return salas.firstWhere((sala) => sala.nombre == nombre);
    } catch (_) {
      return null;
    }
  }

  Cama? buscarCama({
    required String salaNombre,
    required int camaNumero,
  }) {
    final sala = buscarSala(salaNombre);

    if (sala == null) {
      return null;
    }

    try {
      return sala.camas.firstWhere((cama) => cama.numero == camaNumero);
    } catch (_) {
      return null;
    }
  }

  void crearSala(String nombre, String area) {
    final existe = salas.any(
          (sala) => sala.nombre.toLowerCase() == nombre.toLowerCase(),
    );

    if (existe) {
      return;
    }

    salas.add(
      Sala(
        nombre: nombre,
        area: area,
        camas: [
          Cama(numero: 1),
        ],
      ),
    );

    notifyListeners();
  }

  bool puedeEliminarSala(Sala sala) {
    for (var cama in sala.camas) {
      if (cama.estado == EstadoCama.ocupada || cama.ocupacionActual != null) {
        return false;
      }
    }

    return true;
  }

  bool eliminarSala(Sala sala) {
    if (!puedeEliminarSala(sala)) {
      return false;
    }

    salas.remove(sala);
    notifyListeners();
    return true;
  }

  Cama agregarCama(Sala sala) {
    int nuevoNumero = 1;

    if (sala.camas.isNotEmpty) {
      final numeros = sala.camas.map((cama) => cama.numero).toList();
      numeros.sort();
      nuevoNumero = numeros.last + 1;
    }

    final nuevaCama = Cama(numero: nuevoNumero);
    sala.camas.add(nuevaCama);

    notifyListeners();
    return nuevaCama;
  }

  bool puedeEliminarCama(Cama cama) {
    if (cama.estado == EstadoCama.ocupada || cama.ocupacionActual != null) {
      return false;
    }

    return true;
  }

  bool eliminarCama(Sala sala, Cama cama) {
    if (!puedeEliminarCama(cama)) {
      return false;
    }

    sala.camas.remove(cama);
    notifyListeners();
    return true;
  }

  bool puedeOcuparCama(Cama cama) {
    return cama.estado == EstadoCama.disponible ||
        cama.estado == EstadoCama.reservada;
  }

  bool ocuparCama({
    required Sala sala,
    required Cama cama,
    required String pacienteNombre,
    required String ci,
    required int edad,
    required String motivoInternacion,
    required String areaMedica,
    required PrioridadPaciente prioridad,
    required String medicoResponsable,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required String observaciones,
  }) {
    if (!puedeOcuparCama(cama)) {
      return false;
    }

    if (fechaFin.isBefore(fechaInicio)) {
      return false;
    }

    final registro = RegistroOcupacion(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      salaNombre: sala.nombre,
      camaNumero: cama.numero,
      pacienteNombre: pacienteNombre,
      ci: ci,
      edad: edad,
      motivoInternacion: motivoInternacion,
      areaMedica: areaMedica,
      prioridad: prioridad,
      medicoResponsable: medicoResponsable,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
      observaciones: observaciones,
    );

    cama.estado = EstadoCama.ocupada;
    cama.ocupacionActual = registro;
    cama.historial.add(registro);
    historialGeneral.add(registro);

    notifyListeners();
    return true;
  }

  bool liberarCama(Sala sala, Cama cama) {
    if (cama.estado != EstadoCama.ocupada || cama.ocupacionActual == null) {
      return false;
    }

    cama.ocupacionActual!.fechaAlta = DateTime.now();
    cama.ocupacionActual = null;
    cama.estado = EstadoCama.limpieza;

    notifyListeners();
    return true;
  }

  bool cambiarEstadoCama(Cama cama, EstadoCama estado) {
    if (estado == EstadoCama.ocupada && cama.ocupacionActual == null) {
      return false;
    }

    if (cama.estado == EstadoCama.ocupada && cama.ocupacionActual != null) {
      return false;
    }

    cama.estado = estado;

    if (estado != EstadoCama.ocupada) {
      cama.ocupacionActual = null;
    }

    notifyListeners();
    return true;
  }

  bool pasarLimpiezaADisponible(Cama cama) {
    if (cama.estado != EstadoCama.limpieza) {
      return false;
    }

    cama.estado = EstadoCama.disponible;
    notifyListeners();
    return true;
  }

  List<RegistroOcupacion> buscarPacientes({
    String texto = '',
    String sala = 'Todas',
    EstadoCama? estado,
    PrioridadPaciente? prioridad,
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) {
    final resultado = <RegistroOcupacion>[];
    final textoBusqueda = texto.trim().toLowerCase();

    for (var registro in historialGeneral) {
      final coincideTexto = textoBusqueda.isEmpty ||
          registro.pacienteNombre.toLowerCase().contains(textoBusqueda) ||
          registro.ci.toLowerCase().contains(textoBusqueda);

      final coincideSala = sala == 'Todas' || registro.salaNombre == sala;

      final coincidePrioridad =
          prioridad == null || registro.prioridad == prioridad;

      bool coincideFecha = true;

      if (fechaInicio != null && fechaFin != null) {
        final inicio = DateTime(
          fechaInicio.year,
          fechaInicio.month,
          fechaInicio.day,
          0,
          0,
          0,
        );

        final fin = DateTime(
          fechaFin.year,
          fechaFin.month,
          fechaFin.day,
          23,
          59,
          59,
        );

        coincideFecha =
            !registro.fechaInicio.isAfter(fin) && !registro.fechaFin.isBefore(inicio);
      }

      if (coincideTexto &&
          coincideSala &&
          coincidePrioridad &&
          coincideFecha) {
        resultado.add(registro);
      }
    }

    return resultado;
  }

  Sala? salaConMayorOcupacion() {
    if (salas.isEmpty) {
      return null;
    }

    final copia = [...salas];

    copia.sort((a, b) {
      return b.porcentajeOcupacion().compareTo(a.porcentajeOcupacion());
    });

    return copia.first;
  }

  Sala? salaConMenorOcupacion() {
    if (salas.isEmpty) {
      return null;
    }

    final copia = [...salas];

    copia.sort((a, b) {
      return a.porcentajeOcupacion().compareTo(b.porcentajeOcupacion());
    });

    return copia.first;
  }

  List<String> alertasAdministrativas() {
    final alertas = <String>[];

    for (var sala in salas) {
      if (sala.porcentajeOcupacion() >= 0.80) {
        alertas.add('${sala.nombre} supera el 80% de ocupacion');
      }

      if (sala.camas.isNotEmpty &&
          sala.contarEstado(EstadoCama.disponible) == 0) {
        alertas.add('No quedan camas disponibles en ${sala.nombre}');
      }
    }

    if (camasLimpieza > 0) {
      alertas.add('Existen camas en limpieza pendientes de habilitar');
    }

    if (camasReservadas > 0) {
      alertas.add('Hay camas reservadas sin paciente asignado');
    }

    if (porcentajeOcupacionGeneral >= 0.80) {
      alertas.add('La ocupacion general supera el 80%');
    }

    return alertas;
  }

  void cargarDatosPrueba() {
    salas = HospitalData.salasIniciales();
    historialGeneral = [];

    final hoy = DateTime.now();

    ocuparCama(
      sala: salas[0],
      cama: salas[0].camas[0],
      pacienteNombre: 'Juan Perez',
      ci: '1234567',
      edad: 45,
      motivoInternacion: 'Dolor abdominal',
      areaMedica: 'Emergencias',
      prioridad: PrioridadPaciente.alta,
      medicoResponsable: 'Dr. Rodriguez',
      fechaInicio: hoy.subtract(const Duration(days: 2)),
      fechaFin: hoy.add(const Duration(days: 3)),
      observaciones: 'Paciente estable en observacion.',
    );

    ocuparCama(
      sala: salas[0],
      cama: salas[0].camas[1],
      pacienteNombre: 'Maria Quispe',
      ci: '7654321',
      edad: 62,
      motivoInternacion: 'Dificultad respiratoria',
      areaMedica: 'Emergencias',
      prioridad: PrioridadPaciente.critica,
      medicoResponsable: 'Dra. Mamani',
      fechaInicio: hoy.subtract(const Duration(days: 1)),
      fechaFin: hoy.add(const Duration(days: 5)),
      observaciones: 'Requiere control permanente.',
    );

    ocuparCama(
      sala: salas[5],
      cama: salas[5].camas[0],
      pacienteNombre: 'Carlos Mamani',
      ci: '9988776',
      edad: 70,
      motivoInternacion: 'Control intensivo',
      areaMedica: 'Terapia Intensiva',
      prioridad: PrioridadPaciente.critica,
      medicoResponsable: 'Dr. Vargas',
      fechaInicio: hoy,
      fechaFin: hoy.add(const Duration(days: 7)),
      observaciones: 'Paciente con monitoreo continuo.',
    );

    salas[1].camas[0].estado = EstadoCama.reservada;
    salas[2].camas[0].estado = EstadoCama.limpieza;
    salas[3].camas[0].estado = EstadoCama.mantenimiento;

    notifyListeners();
  }
}