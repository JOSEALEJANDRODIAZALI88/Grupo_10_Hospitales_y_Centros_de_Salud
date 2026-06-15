import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../models/sala.dart';
import '../services/hospital_service.dart';
import '../widgets/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/liquid_background.dart';

class ControlScreen extends StatefulWidget {
  final HospitalService service;

  const ControlScreen({
    super.key,
    required this.service,
  });

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  final TextEditingController busquedaController = TextEditingController();

  String filtroSala = 'Todas';
  String filtroEstado = 'Todos';
  String filtroPrioridad = 'Todas';
  String? salaAbierta;
  bool mostrarFiltros = false;

  @override
  void dispose() {
    busquedaController.dispose();
    super.dispose();
  }

  void refrescar() {
    if (mounted) {
      setState(() {});
    }
  }

  void mensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          texto,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1400),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  String fecha(DateTime valor) {
    final d = valor.day.toString().padLeft(2, '0');
    final m = valor.month.toString().padLeft(2, '0');
    final y = valor.year.toString();
    final h = valor.hour.toString().padLeft(2, '0');
    final min = valor.minute.toString().padLeft(2, '0');

    return '$d/$m/$y $h:$min';
  }

  bool hayFiltroActivo() {
    return busquedaController.text.trim().isNotEmpty ||
        filtroSala != 'Todas' ||
        estadoDesdeFiltro() != null ||
        prioridadDesdeFiltro() != null;
  }

  bool hayFiltroDeCamaActivo() {
    return busquedaController.text.trim().isNotEmpty ||
        estadoDesdeFiltro() != null ||
        prioridadDesdeFiltro() != null;
  }

  EstadoCama? estadoDesdeFiltro() {
    switch (filtroEstado) {
      case 'Disponible':
        return EstadoCama.disponible;
      case 'Ocupada':
        return EstadoCama.ocupada;
      case 'En limpieza':
        return EstadoCama.limpieza;
      case 'Mantenimiento':
        return EstadoCama.mantenimiento;
      case 'Reservada':
        return EstadoCama.reservada;
      default:
        return null;
    }
  }

  PrioridadPaciente? prioridadDesdeFiltro() {
    switch (filtroPrioridad) {
      case 'Baja':
        return PrioridadPaciente.baja;
      case 'Media':
        return PrioridadPaciente.media;
      case 'Alta':
        return PrioridadPaciente.alta;
      case 'Critica':
        return PrioridadPaciente.critica;
      default:
        return null;
    }
  }

  List<Sala> salasFiltradas() {
    final salasBase = filtroSala == 'Todas'
        ? widget.service.salas
        : widget.service.salas.where((sala) => sala.nombre == filtroSala).toList();

    if (!hayFiltroDeCamaActivo()) {
      return salasBase;
    }

    return salasBase.where((sala) {
      return camasFiltradas(sala).isNotEmpty;
    }).toList();
  }

  List<Cama> camasFiltradas(Sala sala) {
    final texto = busquedaController.text.trim().toLowerCase();
    final estado = estadoDesdeFiltro();
    final prioridad = prioridadDesdeFiltro();

    return sala.camas.where((cama) {
      final coincideEstado = estado == null || cama.estado == estado;

      bool coincideTexto = texto.isEmpty;

      if (!coincideTexto) {
        final actual = cama.ocupacionActual;

        if (actual != null) {
          coincideTexto = actual.pacienteNombre.toLowerCase().contains(texto) ||
              actual.ci.toLowerCase().contains(texto) ||
              cama.numero.toString().contains(texto);
        }

        if (!coincideTexto) {
          coincideTexto = cama.historial.any((registro) {
            return registro.pacienteNombre.toLowerCase().contains(texto) ||
                registro.ci.toLowerCase().contains(texto);
          });
        }
      }

      bool coincidePrioridad = prioridad == null;

      if (!coincidePrioridad) {
        coincidePrioridad = cama.ocupacionActual?.prioridad == prioridad;
      }

      return coincideEstado && coincideTexto && coincidePrioridad;
    }).toList();
  }

  Future<bool> confirmar({
    required String titulo,
    required String mensaje,
    required Color color,
  }) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: Text(
            titulo,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            mensaje,
            style: const TextStyle(
              color: AppColors.texto,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    return resultado == true;
  }

  Future<void> mostrarCrearSala() async {
    final nombreController = TextEditingController();
    final areaController = TextEditingController();

    final resultado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _PanelFormulario(
          titulo: 'Crear nueva sala',
          icono: Icons.add_circle_rounded,
          color: AppColors.vino,
          child: Column(
            children: [
              _CampoIos(
                controller: nombreController,
                label: 'Nombre de la sala',
                icono: Icons.meeting_room_rounded,
              ),
              const SizedBox(height: 12),
              _CampoIos(
                controller: areaController,
                label: 'Area o descripcion',
                icono: Icons.info_rounded,
              ),
              const SizedBox(height: 20),
              _BotonPrincipal(
                texto: 'Guardar sala',
                color: AppColors.vino,
                icono: Icons.save_rounded,
                onTap: () {
                  Navigator.pop(context, true);
                },
              ),
            ],
          ),
        );
      },
    );

    if (resultado == true) {
      final nombre = nombreController.text.trim();
      final area = areaController.text.trim();

      if (nombre.isEmpty || area.isEmpty) {
        mensaje('Debes llenar nombre y area de la sala.', AppColors.hospitalRojo);
        return;
      }

      widget.service.crearSala(nombre, area);

      setState(() {
        salaAbierta = nombre;
      });

      mensaje('Sala creada correctamente.', AppColors.hospitalVerde);
    }

    nombreController.dispose();
    areaController.dispose();
  }

  Future<void> agregarCama(Sala sala) async {
    final nuevaCama = widget.service.agregarCama(sala);

    setState(() {
      salaAbierta = sala.nombre;
    });

    mensaje(
      'Cama ${nuevaCama.numero} agregada correctamente.',
      AppColors.hospitalAzul,
    );
  }

  Future<void> eliminarCama(Sala sala, Cama cama) async {
    final okConfirmar = await confirmar(
      titulo: 'Eliminar cama',
      mensaje: 'Deseas eliminar la cama ${cama.numero} de ${sala.nombre}?',
      color: AppColors.hospitalRojo,
    );

    if (!okConfirmar) {
      return;
    }

    final ok = widget.service.eliminarCama(sala, cama);

    if (!ok) {
      mensaje(
        'No puedes eliminar una cama ocupada o con paciente activo.',
        AppColors.hospitalRojo,
      );
      return;
    }

    setState(() {
      salaAbierta = sala.nombre;
    });

    mensaje('Cama eliminada correctamente.', AppColors.hospitalRojo);
  }

  Future<void> ocuparCama(Sala sala, Cama cama) async {
    if (!widget.service.puedeOcuparCama(cama)) {
      mensaje(
        'La cama no esta disponible para asignar paciente.',
        AppColors.hospitalRojo,
      );
      return;
    }

    final nombreController = TextEditingController();
    final ciController = TextEditingController();
    final edadController = TextEditingController();
    final motivoController = TextEditingController();
    final areaController = TextEditingController(text: sala.area);
    final medicoController = TextEditingController();
    final observacionesController = TextEditingController();

    PrioridadPaciente prioridad = PrioridadPaciente.media;

    DateTime fechaInicio = DateTime.now();
    TimeOfDay horaInicio = TimeOfDay.now();

    DateTime fechaFin = DateTime.now().add(const Duration(days: 1));
    TimeOfDay horaFin = TimeOfDay.now();

    final resultado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final inicioCompleto = DateTime(
              fechaInicio.year,
              fechaInicio.month,
              fechaInicio.day,
              horaInicio.hour,
              horaInicio.minute,
            );

            final finCompleto = DateTime(
              fechaFin.year,
              fechaFin.month,
              fechaFin.day,
              horaFin.hour,
              horaFin.minute,
            );

            return _PanelFormulario(
              titulo: 'Asignar paciente',
              subtitulo: '${sala.nombre} / Cama ${cama.numero}',
              icono: Icons.person_add_alt_1_rounded,
              color: AppColors.vino,
              alto: 0.92,
              child: Column(
                children: [
                  _CampoIos(
                    controller: nombreController,
                    label: 'Nombre del paciente',
                    icono: Icons.person_rounded,
                  ),
                  const SizedBox(height: 12),
                  _CampoIos(
                    controller: ciController,
                    label: 'CI',
                    icono: Icons.badge_rounded,
                  ),
                  const SizedBox(height: 12),
                  _CampoIos(
                    controller: edadController,
                    label: 'Edad',
                    icono: Icons.cake_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  _CampoIos(
                    controller: motivoController,
                    label: 'Motivo de internacion',
                    icono: Icons.medical_information_rounded,
                  ),
                  const SizedBox(height: 12),
                  _CampoIos(
                    controller: areaController,
                    label: 'Area medica',
                    icono: Icons.local_hospital_rounded,
                  ),
                  const SizedBox(height: 12),
                  _SelectorPrioridad(
                    prioridad: prioridad,
                    onChanged: (value) {
                      setDialogState(() {
                        prioridad = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _CampoIos(
                    controller: medicoController,
                    label: 'Medico responsable',
                    icono: Icons.health_and_safety_rounded,
                  ),
                  const SizedBox(height: 12),
                  _FechaRango(
                    fechaInicio: inicioCompleto,
                    fechaFin: finCompleto,
                    onFechaInicio: () async {
                      final nuevaFecha = await showDatePicker(
                        context: context,
                        initialDate: fechaInicio,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );

                      if (nuevaFecha != null) {
                        setDialogState(() {
                          fechaInicio = nuevaFecha;

                          final nuevoInicio = DateTime(
                            fechaInicio.year,
                            fechaInicio.month,
                            fechaInicio.day,
                            horaInicio.hour,
                            horaInicio.minute,
                          );

                          final nuevoFin = DateTime(
                            fechaFin.year,
                            fechaFin.month,
                            fechaFin.day,
                            horaFin.hour,
                            horaFin.minute,
                          );

                          if (nuevoFin.isBefore(nuevoInicio)) {
                            fechaFin = fechaInicio;
                          }
                        });
                      }
                    },
                    onHoraInicio: () async {
                      final nuevaHora = await showTimePicker(
                        context: context,
                        initialTime: horaInicio,
                      );

                      if (nuevaHora != null) {
                        setDialogState(() {
                          horaInicio = nuevaHora;
                        });
                      }
                    },
                    onFechaFin: () async {
                      final nuevaFecha = await showDatePicker(
                        context: context,
                        initialDate: fechaFin,
                        firstDate: fechaInicio,
                        lastDate: DateTime(2035),
                      );

                      if (nuevaFecha != null) {
                        setDialogState(() {
                          fechaFin = nuevaFecha;
                        });
                      }
                    },
                    onHoraFin: () async {
                      final nuevaHora = await showTimePicker(
                        context: context,
                        initialTime: horaFin,
                      );

                      if (nuevaHora != null) {
                        setDialogState(() {
                          horaFin = nuevaHora;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  _CampoIos(
                    controller: observacionesController,
                    label: 'Observaciones',
                    icono: Icons.notes_rounded,
                    minLines: 2,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 20),
                  _BotonPrincipal(
                    texto: 'Asignar paciente',
                    color: AppColors.vino,
                    icono: Icons.check_circle_rounded,
                    onTap: () {
                      Navigator.pop(context, true);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (resultado == true) {
      final nombre = nombreController.text.trim();
      final ci = ciController.text.trim();
      final edadTexto = edadController.text.trim();
      final motivo = motivoController.text.trim();
      final area = areaController.text.trim();
      final medico = medicoController.text.trim();
      final observaciones = observacionesController.text.trim();

      if (nombre.isEmpty ||
          ci.isEmpty ||
          edadTexto.isEmpty ||
          motivo.isEmpty ||
          area.isEmpty ||
          medico.isEmpty ||
          observaciones.isEmpty) {
        mensaje('Debes llenar todos los campos.', AppColors.hospitalRojo);
        return;
      }

      final edad = int.tryParse(edadTexto);

      if (edad == null || edad < 0) {
        mensaje('La edad debe ser un numero valido.', AppColors.hospitalRojo);
        return;
      }

      final inicio = DateTime(
        fechaInicio.year,
        fechaInicio.month,
        fechaInicio.day,
        horaInicio.hour,
        horaInicio.minute,
      );

      final fin = DateTime(
        fechaFin.year,
        fechaFin.month,
        fechaFin.day,
        horaFin.hour,
        horaFin.minute,
      );

      if (fin.isBefore(inicio)) {
        mensaje(
          'La fecha de fin no puede ser anterior a la fecha de inicio.',
          AppColors.hospitalRojo,
        );
        return;
      }

      final ok = widget.service.ocuparCama(
        sala: sala,
        cama: cama,
        pacienteNombre: nombre,
        ci: ci,
        edad: edad,
        motivoInternacion: motivo,
        areaMedica: area,
        prioridad: prioridad,
        medicoResponsable: medico,
        fechaInicio: inicio,
        fechaFin: fin,
        observaciones: observaciones,
      );

      if (!ok) {
        mensaje('No se pudo ocupar la cama.', AppColors.hospitalRojo);
        return;
      }

      setState(() {
        salaAbierta = sala.nombre;
      });

      mensaje('Paciente asignado correctamente.', AppColors.hospitalVerde);
    }

    nombreController.dispose();
    ciController.dispose();
    edadController.dispose();
    motivoController.dispose();
    areaController.dispose();
    medicoController.dispose();
    observacionesController.dispose();
  }

  Future<void> liberarCama(Sala sala, Cama cama) async {
    final ok = widget.service.liberarCama(sala, cama);

    if (!ok) {
      mensaje('No se pudo liberar la cama.', AppColors.hospitalRojo);
      return;
    }

    setState(() {
      salaAbierta = sala.nombre;
    });

    mensaje('Cama liberada y enviada a limpieza.', AppColors.hospitalNaranja);
  }

  Future<void> cambiarEstado(Sala sala, Cama cama, EstadoCama estado) async {
    if (estado == EstadoCama.mantenimiento &&
        cama.estado == EstadoCama.ocupada) {
      mensaje(
        'Primero debes liberar la cama ocupada.',
        AppColors.hospitalRojo,
      );
      return;
    }

    if (estado == EstadoCama.reservada && cama.estado != EstadoCama.disponible) {
      mensaje(
        'Solo puedes reservar camas disponibles.',
        AppColors.hospitalRojo,
      );
      return;
    }

    final ok = widget.service.cambiarEstadoCama(cama, estado);

    if (!ok) {
      mensaje('No se pudo cambiar el estado.', AppColors.hospitalRojo);
      return;
    }

    setState(() {
      salaAbierta = sala.nombre;
    });

    mensaje(
      'Estado actualizado: ${textoEstadoCama(estado)}.',
      AppColors.estado(estado),
    );
  }

  Future<void> habilitarLimpieza(Sala sala, Cama cama) async {
    final ok = widget.service.pasarLimpiezaADisponible(cama);

    if (!ok) {
      mensaje('Solo puedes habilitar camas en limpieza.', AppColors.hospitalRojo);
      return;
    }

    setState(() {
      salaAbierta = sala.nombre;
    });

    mensaje('Cama habilitada correctamente.', AppColors.hospitalVerde);
  }

  Future<void> eliminarSala(Sala sala) async {
    final okConfirmar = await confirmar(
      titulo: 'Eliminar sala',
      mensaje: 'Deseas eliminar la sala ${sala.nombre}?',
      color: AppColors.hospitalRojo,
    );

    if (!okConfirmar) {
      return;
    }

    final ok = widget.service.eliminarSala(sala);

    if (!ok) {
      mensaje(
        'No puedes eliminar una sala con camas ocupadas.',
        AppColors.hospitalRojo,
      );
      return;
    }

    setState(() {
      salaAbierta = null;
      filtroSala = 'Todas';
    });

    mensaje('Sala eliminada correctamente.', AppColors.hospitalRojo);
  }

  Future<void> verHistorial(Cama cama) async {
    final historial = [...cama.historial];
    historial.sort((a, b) => b.fechaInicio.compareTo(a.fechaInicio));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _PanelFormulario(
          titulo: 'Historial Cama ${cama.numero}',
          icono: Icons.history_rounded,
          color: AppColors.hospitalAzul,
          alto: 0.82,
          child: historial.isEmpty
              ? const Center(
            child: Text(
              'Esta cama aun no tiene historial.',
              style: TextStyle(
                color: AppColors.textoSuave,
                fontWeight: FontWeight.w800,
              ),
            ),
          )
              : Column(
            children: historial.map((registro) {
              final color = AppColors.prioridad(registro.prioridad);

              return GlassCard(
                radius: 22,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 10),
                tintColor: color,
                glow: false,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${registro.pacienteNombre}\nCI: ${registro.ci}\nPrioridad: ${textoPrioridad(registro.prioridad)}\nInicio: ${fecha(registro.fechaInicio)}\nFin: ${fecha(registro.fechaFin)}\nEstado: ${registro.activo ? 'Activo' : 'Alta registrada'}',
                        style: const TextStyle(
                          color: AppColors.texto,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> cargarDatosPrueba() async {
    widget.service.cargarDatosPrueba();

    setState(() {
      salaAbierta = widget.service.salas.isEmpty ? null : widget.service.salas[0].nombre;
      filtroSala = 'Todas';
      filtroEstado = 'Todos';
      filtroPrioridad = 'Todas';
      busquedaController.clear();
    });

    mensaje('Datos de prueba cargados.', AppColors.hospitalAzul);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.service,
      builder: (context, _) {
        final opcionesSala = [
          'Todas',
          ...widget.service.salas.map((sala) => sala.nombre),
        ];

        if (!opcionesSala.contains(filtroSala)) {
          filtroSala = 'Todas';
        }

        final salas = salasFiltradas();
        final filtroActivo = hayFiltroActivo();
        final totalResultados = salas.fold<int>(
          0,
              (total, sala) => total + camasFiltradas(sala).length,
        );

        return Stack(
          children: [
            const LiquidBackground(),
            SafeArea(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
                children: [
                  _HeaderControl(
                    total: widget.service.totalCamas,
                    ocupadas: widget.service.camasOcupadas,
                    disponibles: widget.service.camasDisponibles,
                    porcentaje: widget.service.porcentajeOcupacionGeneral,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _BotonAccion(
                          texto: 'Nueva sala',
                          icono: Icons.add_rounded,
                          color: AppColors.vino,
                          onTap: mostrarCrearSala,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BotonAccion(
                          texto: 'Datos prueba',
                          icono: Icons.dataset_rounded,
                          color: AppColors.hospitalAzul,
                          onTap: cargarDatosPrueba,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _PanelFiltros(
                    controller: busquedaController,
                    mostrarFiltros: mostrarFiltros,
                    filtroSala: filtroSala,
                    filtroEstado: filtroEstado,
                    filtroPrioridad: filtroPrioridad,
                    opcionesSala: opcionesSala,
                    filtroActivo: filtroActivo,
                    totalResultados: totalResultados,
                    onBuscar: (_) {
                      refrescar();
                    },
                    onToggle: () {
                      setState(() {
                        mostrarFiltros = !mostrarFiltros;
                      });
                    },
                    onSala: (valor) {
                      setState(() {
                        filtroSala = valor;
                        salaAbierta = null;
                      });
                    },
                    onEstado: (valor) {
                      setState(() {
                        filtroEstado = valor;
                        salaAbierta = null;
                      });
                    },
                    onPrioridad: (valor) {
                      setState(() {
                        filtroPrioridad = valor;
                        salaAbierta = null;
                      });
                    },
                    onLimpiar: () {
                      setState(() {
                        filtroSala = 'Todas';
                        filtroEstado = 'Todos';
                        filtroPrioridad = 'Todas';
                        salaAbierta = null;
                        busquedaController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const _TituloSeccion(
                    titulo: 'Salas hospitalarias',
                    subtitulo: 'El filtro muestra solo las camas que coinciden.',
                  ),
                  const SizedBox(height: 12),
                  if (salas.isEmpty)
                    _MensajeVacio(
                      texto: filtroActivo
                          ? 'No se encontro ninguna cama con esos datos.'
                          : 'No hay salas registradas.',
                    ),
                  ...salas.map((sala) {
                    final camas = camasFiltradas(sala);
                    final abierta = filtroActivo || salaAbierta == sala.nombre;

                    return _SalaCard(
                      sala: sala,
                      camas: camas,
                      abierta: abierta,
                      fecha: fecha,
                      onToggle: () {
                        setState(() {
                          salaAbierta = abierta && !filtroActivo ? null : sala.nombre;
                        });
                      },
                      onAgregarCama: () async {
                        await agregarCama(sala);
                      },
                      onEliminarSala: () async {
                        await eliminarSala(sala);
                      },
                      onEliminarCama: eliminarCama,
                      onOcupar: ocuparCama,
                      onLiberar: liberarCama,
                      onCambiarEstado: cambiarEstado,
                      onHistorial: verHistorial,
                      onHabilitar: habilitarLimpieza,
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeaderControl extends StatelessWidget {
  final int total;
  final int ocupadas;
  final int disponibles;
  final double porcentaje;

  const _HeaderControl({
    required this.total,
    required this.ocupadas,
    required this.disponibles,
    required this.porcentaje,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 34,
      padding: const EdgeInsets.all(18),
      tintColor: AppColors.vino,
      intense: true,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: AppColors.gradientePrincipal,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.bed_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Control de camas',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Gestion rapida de salas y pacientes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _MiniHeaderStat(
                  titulo: 'Total',
                  valor: total.toString(),
                  icono: Icons.apps_rounded,
                ),
                const SizedBox(width: 10),
                _MiniHeaderStat(
                  titulo: 'Ocupadas',
                  valor: ocupadas.toString(),
                  icono: Icons.person_rounded,
                ),
                const SizedBox(width: 10),
                _MiniHeaderStat(
                  titulo: 'Libres',
                  valor: disponibles.toString(),
                  icono: Icons.check_circle_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: porcentaje,
                minHeight: 13,
                color: porcentaje >= 0.8
                    ? AppColors.hospitalRojo
                    : AppColors.hospitalVerde,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniHeaderStat extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;

  const _MiniHeaderStat({
    required this.titulo,
    required this.valor,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 88,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(23),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.24),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 76,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icono,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(height: 5),
                Text(
                  valor,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonAccion extends StatelessWidget {
  final String texto;
  final IconData icono;
  final Color color;
  final Future<void> Function() onTap;

  const _BotonAccion({
    required this.texto,
    required this.icono,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () async {
        await onTap();
      },
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: Colors.white),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                texto,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelFiltros extends StatelessWidget {
  final TextEditingController controller;
  final bool mostrarFiltros;
  final String filtroSala;
  final String filtroEstado;
  final String filtroPrioridad;
  final List<String> opcionesSala;
  final bool filtroActivo;
  final int totalResultados;
  final void Function(String) onBuscar;
  final VoidCallback onToggle;
  final void Function(String) onSala;
  final void Function(String) onEstado;
  final void Function(String) onPrioridad;
  final VoidCallback onLimpiar;

  const _PanelFiltros({
    required this.controller,
    required this.mostrarFiltros,
    required this.filtroSala,
    required this.filtroEstado,
    required this.filtroPrioridad,
    required this.opcionesSala,
    required this.filtroActivo,
    required this.totalResultados,
    required this.onBuscar,
    required this.onToggle,
    required this.onSala,
    required this.onEstado,
    required this.onPrioridad,
    required this.onLimpiar,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      tintColor: AppColors.hospitalAzul,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CupertinoSearchTextField(
                  controller: controller,
                  placeholder: 'Buscar paciente, CI o cama',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.vino,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.vino.withValues(alpha: 0.10),
                    ),
                  ),
                  onChanged: onBuscar,
                ),
              ),
              const SizedBox(width: 10),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: onToggle,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: mostrarFiltros ? AppColors.vino : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.vino.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    color: mostrarFiltros ? Colors.white : AppColors.vino,
                  ),
                ),
              ),
            ],
          ),
          if (filtroActivo) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.vino.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.vino.withValues(alpha: 0.10),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_alt_rounded,
                    color: AppColors.vino,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$totalResultados cama${totalResultados == 1 ? '' : 's'} encontrada${totalResultados == 1 ? '' : 's'}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.vino,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(26, 26),
                    onPressed: onLimpiar,
                    child: const Text(
                      'Limpiar',
                      style: TextStyle(
                        color: AppColors.hospitalRojo,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compacto = constraints.maxWidth < 390;

                  if (compacto) {
                    return Column(
                      children: [
                        _SelectorFiltro(
                          label: 'Sala',
                          valor: filtroSala,
                          opciones: opcionesSala,
                          onChanged: onSala,
                        ),
                        const SizedBox(height: 10),
                        _SelectorFiltro(
                          label: 'Estado',
                          valor: filtroEstado,
                          opciones: const [
                            'Todos',
                            'Disponible',
                            'Ocupada',
                            'En limpieza',
                            'Mantenimiento',
                            'Reservada',
                          ],
                          onChanged: onEstado,
                        ),
                        const SizedBox(height: 10),
                        _SelectorFiltro(
                          label: 'Prioridad',
                          valor: filtroPrioridad,
                          opciones: const [
                            'Todas',
                            'Baja',
                            'Media',
                            'Alta',
                            'Critica',
                          ],
                          onChanged: onPrioridad,
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _SelectorFiltro(
                        label: 'Sala',
                        valor: filtroSala,
                        opciones: opcionesSala,
                        onChanged: onSala,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _SelectorFiltro(
                              label: 'Estado',
                              valor: filtroEstado,
                              opciones: const [
                                'Todos',
                                'Disponible',
                                'Ocupada',
                                'En limpieza',
                                'Mantenimiento',
                                'Reservada',
                              ],
                              onChanged: onEstado,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SelectorFiltro(
                              label: 'Prioridad',
                              valor: filtroPrioridad,
                              opciones: const [
                                'Todas',
                                'Baja',
                                'Media',
                                'Alta',
                                'Critica',
                              ],
                              onChanged: onPrioridad,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            crossFadeState: mostrarFiltros
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

class _SelectorFiltro extends StatelessWidget {
  final String label;
  final String valor;
  final List<String> opciones;
  final void Function(String) onChanged;

  const _SelectorFiltro({
    required this.label,
    required this.valor,
    required this.opciones,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final valorSeguro = opciones.contains(valor) ? valor : opciones.first;

    return DropdownButtonFormField<String>(
      initialValue: valorSeguro,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.88),
        prefixIcon: Icon(
          label == 'Sala'
              ? Icons.meeting_room_rounded
              : label == 'Estado'
              ? Icons.fact_check_rounded
              : Icons.priority_high_rounded,
          color: AppColors.vino,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      items: opciones.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const _TituloSeccion({
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.vino.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.local_hospital_rounded,
            color: AppColors.vino,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: AppColors.vino,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                subtitulo,
                style: const TextStyle(
                  color: AppColors.textoSuave,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SalaCard extends StatelessWidget {
  final Sala sala;
  final List<Cama> camas;
  final bool abierta;
  final String Function(DateTime valor) fecha;
  final VoidCallback onToggle;
  final Future<void> Function() onAgregarCama;
  final Future<void> Function() onEliminarSala;
  final Future<void> Function(Sala sala, Cama cama) onEliminarCama;
  final Future<void> Function(Sala sala, Cama cama) onOcupar;
  final Future<void> Function(Sala sala, Cama cama) onLiberar;
  final Future<void> Function(Sala sala, Cama cama, EstadoCama estado)
  onCambiarEstado;
  final Future<void> Function(Cama cama) onHistorial;
  final Future<void> Function(Sala sala, Cama cama) onHabilitar;

  const _SalaCard({
    required this.sala,
    required this.camas,
    required this.abierta,
    required this.fecha,
    required this.onToggle,
    required this.onAgregarCama,
    required this.onEliminarSala,
    required this.onEliminarCama,
    required this.onOcupar,
    required this.onLiberar,
    required this.onCambiarEstado,
    required this.onHistorial,
    required this.onHabilitar,
  });

  @override
  Widget build(BuildContext context) {
    final ocupacion = sala.porcentajeOcupacion();

    return GlassCard(
      radius: 32,
      padding: EdgeInsets.zero,
      tintColor: AppColors.vino,
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientePrincipal,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: Colors.white,
                      size: 31,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sala.nombre,
                          style: const TextStyle(
                            color: AppColors.vino,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${sala.area} - ${sala.camas.length} camas',
                          style: const TextStyle(
                            color: AppColors.textoSuave,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: LinearProgressIndicator(
                            value: ocupacion,
                            minHeight: 8,
                            color: ocupacion >= 0.8
                                ? AppColors.hospitalRojo
                                : AppColors.hospitalVerde,
                            backgroundColor:
                            AppColors.vino.withValues(alpha: 0.10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  AnimatedRotation(
                    turns: abierta ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.vino.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.vino,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  _ResumenSala(sala: sala),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniBoton(
                          texto: 'Agregar cama',
                          icono: Icons.add_rounded,
                          color: AppColors.hospitalAzul,
                          onTap: onAgregarCama,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniBoton(
                          texto: 'Eliminar sala',
                          icono: Icons.delete_rounded,
                          color: AppColors.hospitalRojo,
                          onTap: onEliminarSala,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (camas.isEmpty)
                    const _MensajeVacio(
                      texto: 'No hay camas que coincidan con los filtros.',
                    )
                  else
                    ...camas.map((cama) {
                      return _CamaCard(
                        sala: sala,
                        cama: cama,
                        fecha: fecha,
                        onEliminarCama: onEliminarCama,
                        onOcupar: onOcupar,
                        onLiberar: onLiberar,
                        onCambiarEstado: onCambiarEstado,
                        onHistorial: onHistorial,
                        onHabilitar: onHabilitar,
                      );
                    }),
                ],
              ),
            ),
            crossFadeState:
            abierta ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeOutCubic,
          ),
        ],
      ),
    );
  }
}

class _ResumenSala extends StatelessWidget {
  final Sala sala;

  const _ResumenSala({
    required this.sala,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _EstadoPill(
          label: 'D',
          valor: sala.contarEstado(EstadoCama.disponible),
          color: AppColors.hospitalVerde,
        ),
        _EstadoPill(
          label: 'O',
          valor: sala.contarEstado(EstadoCama.ocupada),
          color: AppColors.hospitalRojo,
        ),
        _EstadoPill(
          label: 'L',
          valor: sala.contarEstado(EstadoCama.limpieza),
          color: AppColors.hospitalNaranja,
        ),
        _EstadoPill(
          label: 'M',
          valor: sala.contarEstado(EstadoCama.mantenimiento),
          color: AppColors.hospitalGris,
        ),
        _EstadoPill(
          label: 'R',
          valor: sala.contarEstado(EstadoCama.reservada),
          color: AppColors.hospitalAzul,
        ),
      ],
    );
  }
}

class _EstadoPill extends StatelessWidget {
  final String label;
  final int valor;
  final Color color;

  const _EstadoPill({
    required this.label,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          '$label $valor',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _CamaCard extends StatelessWidget {
  final Sala sala;
  final Cama cama;
  final String Function(DateTime valor) fecha;
  final Future<void> Function(Sala sala, Cama cama) onEliminarCama;
  final Future<void> Function(Sala sala, Cama cama) onOcupar;
  final Future<void> Function(Sala sala, Cama cama) onLiberar;
  final Future<void> Function(Sala sala, Cama cama, EstadoCama estado)
  onCambiarEstado;
  final Future<void> Function(Cama cama) onHistorial;
  final Future<void> Function(Sala sala, Cama cama) onHabilitar;

  const _CamaCard({
    required this.sala,
    required this.cama,
    required this.fecha,
    required this.onEliminarCama,
    required this.onOcupar,
    required this.onLiberar,
    required this.onCambiarEstado,
    required this.onHistorial,
    required this.onHabilitar,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.estado(cama.estado);

    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      tintColor: color,
      glow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.bed_rounded,
                  color: color,
                  size: 29,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cama ${cama.numero}',
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                onPressed: () async {
                  await onEliminarCama(sala, cama);
                },
                icon: const Icon(Icons.delete_rounded),
                color: AppColors.hospitalRojo,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              textoEstadoCama(cama.estado),
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            cama.ocupacionActual == null
                ? 'Sin paciente'
                : cama.ocupacionActual!.pacienteNombre,
            style: const TextStyle(
              color: AppColors.texto,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (cama.ocupacionActual != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'CI: ${cama.ocupacionActual!.ci}\nPrioridad: ${textoPrioridad(cama.ocupacionActual!.prioridad)}\nInicio: ${fecha(cama.ocupacionActual!.fechaInicio)}\nFin: ${fecha(cama.ocupacionActual!.fechaFin)}',
                style: const TextStyle(
                  color: AppColors.textoSuave,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ),
          const SizedBox(height: 12),
          _MiniBoton(
            texto: 'Asignar',
            icono: Icons.person_add_alt_1_rounded,
            color: AppColors.vino,
            onTap: () async {
              await onOcupar(sala, cama);
            },
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _MiniBoton(
                  texto: 'Liberar',
                  icono: Icons.logout_rounded,
                  color: AppColors.hospitalVerde,
                  onTap: () async {
                    await onLiberar(sala, cama);
                  },
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _MiniBoton(
                  texto: 'Historial',
                  icono: Icons.history_rounded,
                  color: AppColors.hospitalAzul,
                  onTap: () async {
                    await onHistorial(cama);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _MiniBoton(
                  texto: 'Reservar',
                  icono: Icons.event_available_rounded,
                  color: AppColors.hospitalAzul,
                  onTap: () async {
                    await onCambiarEstado(sala, cama, EstadoCama.reservada);
                  },
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _MiniBoton(
                  texto: 'Mant.',
                  icono: Icons.build_rounded,
                  color: AppColors.hospitalGris,
                  onTap: () async {
                    await onCambiarEstado(sala, cama, EstadoCama.mantenimiento);
                  },
                ),
              ),
            ],
          ),
          if (cama.estado == EstadoCama.limpieza) ...[
            const SizedBox(height: 7),
            _MiniBoton(
              texto: 'Habilitar limpieza',
              icono: Icons.cleaning_services_rounded,
              color: AppColors.hospitalNaranja,
              onTap: () async {
                await onHabilitar(sala, cama);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniBoton extends StatelessWidget {
  final String texto;
  final IconData icono;
  final Color color;
  final Future<void> Function() onTap;

  const _MiniBoton({
    required this.texto,
    required this.icono,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () async {
        await onTap();
      },
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icono,
              color: color,
              size: 17,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                texto,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelFormulario extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final IconData icono;
  final Color color;
  final Widget child;
  final double alto;

  const _PanelFormulario({
    required this.titulo,
    this.subtitulo,
    required this.icono,
    required this.color,
    required this.child,
    this.alto = 0.65,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * alto,
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(34),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  icono,
                  color: color,
                  size: 31,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        color: color,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (subtitulo != null)
                      Text(
                        subtitulo!,
                        style: const TextStyle(
                          color: AppColors.textoSuave,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _CampoIos extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icono;
  final TextInputType? keyboardType;
  final int minLines;
  final int maxLines;

  const _CampoIos({
    required this.controller,
    required this.label,
    required this.icono,
    this.keyboardType,
    this.minLines = 1,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      placeholder: label,
      prefix: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Icon(
          icono,
          color: AppColors.vino,
          size: 21,
        ),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.vino.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}

class _SelectorPrioridad extends StatelessWidget {
  final PrioridadPaciente prioridad;
  final void Function(PrioridadPaciente value) onChanged;

  const _SelectorPrioridad({
    required this.prioridad,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.all(12),
      tintColor: AppColors.hospitalAzul,
      glow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Prioridad',
            style: TextStyle(
              color: AppColors.vino,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          CupertinoSlidingSegmentedControl<PrioridadPaciente>(
            groupValue: prioridad,
            thumbColor: AppColors.prioridad(prioridad),
            backgroundColor: Colors.white.withValues(alpha: 0.90),
            onValueChanged: (value) {
              if (value != null) {
                onChanged(value);
              }
            },
            children: const {
              PrioridadPaciente.baja: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('Baja'),
              ),
              PrioridadPaciente.media: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('Media'),
              ),
              PrioridadPaciente.alta: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('Alta'),
              ),
              PrioridadPaciente.critica: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('Critica'),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _FechaRango extends StatelessWidget {
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final Future<void> Function() onFechaInicio;
  final Future<void> Function() onHoraInicio;
  final Future<void> Function() onFechaFin;
  final Future<void> Function() onHoraFin;

  const _FechaRango({
    required this.fechaInicio,
    required this.fechaFin,
    required this.onFechaInicio,
    required this.onHoraInicio,
    required this.onFechaFin,
    required this.onHoraFin,
  });

  String formato(DateTime valor) {
    final d = valor.day.toString().padLeft(2, '0');
    final m = valor.month.toString().padLeft(2, '0');
    final y = valor.year.toString();
    final h = valor.hour.toString().padLeft(2, '0');
    final min = valor.minute.toString().padLeft(2, '0');

    return '$d/$m/$y $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 20,
      padding: EdgeInsets.zero,
      tintColor: AppColors.hospitalAzul,
      glow: false,
      child: Column(
        children: [
          _FechaFila(
            icono: Icons.play_circle_fill_rounded,
            titulo: 'Inicio',
            valor: formato(fechaInicio),
            onTap: onFechaInicio,
          ),
          _FechaFila(
            icono: Icons.access_time_rounded,
            titulo: 'Hora inicio',
            valor:
            '${fechaInicio.hour.toString().padLeft(2, '0')}:${fechaInicio.minute.toString().padLeft(2, '0')}',
            onTap: onHoraInicio,
          ),
          _FechaFila(
            icono: Icons.stop_circle_rounded,
            titulo: 'Fin',
            valor: formato(fechaFin),
            onTap: onFechaFin,
          ),
          _FechaFila(
            icono: Icons.access_time_filled_rounded,
            titulo: 'Hora fin',
            valor:
            '${fechaFin.hour.toString().padLeft(2, '0')}:${fechaFin.minute.toString().padLeft(2, '0')}',
            onTap: onHoraFin,
          ),
        ],
      ),
    );
  }
}

class _FechaFila extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final Future<void> Function() onTap;

  const _FechaFila({
    required this.icono,
    required this.titulo,
    required this.valor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () async {
        await onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.vino.withValues(alpha: 0.08),
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icono,
              color: AppColors.vino,
              size: 21,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titulo,
                style: const TextStyle(
                  color: AppColors.texto,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Flexible(
              child: Text(
                valor,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textoSuave,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BotonPrincipal extends StatelessWidget {
  final String texto;
  final Color color;
  final IconData icono;
  final VoidCallback onTap;

  const _BotonPrincipal({
    required this.texto,
    required this.color,
    required this.icono,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icono,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                texto,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MensajeVacio extends StatelessWidget {
  final String texto;

  const _MensajeVacio({
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      tintColor: AppColors.hospitalGris,
      glow: false,
      child: Row(
        children: [
          const Icon(
            Icons.info_rounded,
            color: AppColors.hospitalGris,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                color: AppColors.textoSuave,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}