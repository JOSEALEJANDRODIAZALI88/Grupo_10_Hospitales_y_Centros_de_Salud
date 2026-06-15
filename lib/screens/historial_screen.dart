import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../services/hospital_service.dart';
import '../widgets/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/liquid_background.dart';

class HistorialScreen extends StatefulWidget {
  final HospitalService service;

  const HistorialScreen({
    super.key,
    required this.service,
  });

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final TextEditingController busquedaController = TextEditingController();

  String filtroPrioridad = 'Todas';
  String filtroEstado = 'Todos';

  @override
  void dispose() {
    busquedaController.dispose();
    super.dispose();
  }

  String fecha(DateTime valor) {
    final d = valor.day.toString().padLeft(2, '0');
    final m = valor.month.toString().padLeft(2, '0');
    final y = valor.year.toString();
    final h = valor.hour.toString().padLeft(2, '0');
    final min = valor.minute.toString().padLeft(2, '0');

    return '$d/$m/$y $h:$min';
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

  List<RegistroOcupacion> registrosFiltrados() {
    final texto = busquedaController.text.trim().toLowerCase();
    final prioridad = prioridadDesdeFiltro();

    final registros = <RegistroOcupacion>[];

    for (final sala in widget.service.salas) {
      for (final cama in sala.camas) {
        registros.addAll(cama.historial);
      }
    }

    final filtrados = registros.where((registro) {
      final coincideTexto = texto.isEmpty ||
          registro.pacienteNombre.toLowerCase().contains(texto) ||
          registro.ci.toLowerCase().contains(texto) ||
          registro.salaNombre.toLowerCase().contains(texto) ||
          registro.camaNumero.toString().contains(texto);

      final coincidePrioridad =
          prioridad == null || registro.prioridad == prioridad;

      final coincideEstado = filtroEstado == 'Todos' ||
          (filtroEstado == 'Activos' && registro.activo) ||
          (filtroEstado == 'Altas' && !registro.activo);

      return coincideTexto && coincidePrioridad && coincideEstado;
    }).toList();

    filtrados.sort((a, b) => b.fechaInicio.compareTo(a.fechaInicio));

    return filtrados;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.service,
      builder: (context, _) {
        final registros = registrosFiltrados();
        final activos = registros.where((registro) => registro.activo).length;
        final altas = registros.where((registro) => !registro.activo).length;

        return Stack(
          children: [
            const LiquidBackground(),
            SafeArea(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
                children: [
                  _HeaderHistorial(
                    total: registros.length,
                    activos: activos,
                    altas: altas,
                  ),
                  const SizedBox(height: 14),
                  _PanelBusquedaHistorial(
                    controller: busquedaController,
                    filtroPrioridad: filtroPrioridad,
                    filtroEstado: filtroEstado,
                    onBuscar: (_) {
                      setState(() {});
                    },
                    onPrioridad: (valor) {
                      setState(() {
                        filtroPrioridad = valor;
                      });
                    },
                    onEstado: (valor) {
                      setState(() {
                        filtroEstado = valor;
                      });
                    },
                    onLimpiar: () {
                      setState(() {
                        busquedaController.clear();
                        filtroPrioridad = 'Todas';
                        filtroEstado = 'Todos';
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const _TituloSeccion(
                    titulo: 'Historial general',
                    subtitulo: 'Registros de pacientes por cama y sala.',
                  ),
                  const SizedBox(height: 12),
                  if (registros.isEmpty)
                    const _MensajeVacio(
                      texto: 'No hay registros en el historial.',
                    )
                  else
                    ...registros.map((registro) {
                      return _RegistroCard(
                        registro: registro,
                        fecha: fecha,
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

class _HeaderHistorial extends StatelessWidget {
  final int total;
  final int activos;
  final int altas;

  const _HeaderHistorial({
    required this.total,
    required this.activos,
    required this.altas,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 34,
      padding: const EdgeInsets.all(18),
      tintColor: AppColors.hospitalAzul,
      intense: true,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.hospitalAzul,
              AppColors.vino,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Historial',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pacientes atendidos y activos',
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
                _MiniStat(
                  titulo: 'Total',
                  valor: total.toString(),
                  icono: Icons.folder_rounded,
                ),
                const SizedBox(width: 10),
                _MiniStat(
                  titulo: 'Activos',
                  valor: activos.toString(),
                  icono: Icons.person_rounded,
                ),
                const SizedBox(width: 10),
                _MiniStat(
                  titulo: 'Altas',
                  valor: altas.toString(),
                  icono: Icons.verified_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;

  const _MiniStat({
    required this.titulo,
    required this.valor,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 86,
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

class _PanelBusquedaHistorial extends StatelessWidget {
  final TextEditingController controller;
  final String filtroPrioridad;
  final String filtroEstado;
  final void Function(String) onBuscar;
  final void Function(String) onPrioridad;
  final void Function(String) onEstado;
  final VoidCallback onLimpiar;

  const _PanelBusquedaHistorial({
    required this.controller,
    required this.filtroPrioridad,
    required this.filtroEstado,
    required this.onBuscar,
    required this.onPrioridad,
    required this.onEstado,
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
          CupertinoSearchTextField(
            controller: controller,
            placeholder: 'Buscar paciente, CI, sala o cama',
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
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final compacto = constraints.maxWidth < 390;

              if (compacto) {
                return Column(
                  children: [
                    _SelectorFiltro(
                      label: 'Estado',
                      valor: filtroEstado,
                      opciones: const [
                        'Todos',
                        'Activos',
                        'Altas',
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

              return Row(
                children: [
                  Expanded(
                    child: _SelectorFiltro(
                      label: 'Estado',
                      valor: filtroEstado,
                      opciones: const [
                        'Todos',
                        'Activos',
                        'Altas',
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
              );
            },
          ),
          const SizedBox(height: 12),
          _BotonFiltro(
            texto: 'Limpiar filtros',
            icono: Icons.cleaning_services_rounded,
            color: AppColors.hospitalRojo,
            onTap: onLimpiar,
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
          label == 'Estado'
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

class _BotonFiltro extends StatelessWidget {
  final String texto;
  final IconData icono;
  final Color color;
  final VoidCallback onTap;

  const _BotonFiltro({
    required this.texto,
    required this.icono,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icono,
              color: color,
              size: 18,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                texto,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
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

class _RegistroCard extends StatelessWidget {
  final RegistroOcupacion registro;
  final String Function(DateTime valor) fecha;

  const _RegistroCard({
    required this.registro,
    required this.fecha,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.prioridad(registro.prioridad);

    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 12),
      tintColor: color,
      glow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Icon(
                  registro.activo
                      ? Icons.person_rounded
                      : Icons.verified_rounded,
                  color: color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      registro.pacienteNombre,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${registro.salaNombre} - Cama ${registro.camaNumero}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textoSuave,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  registro.activo ? 'Activo' : 'Alta',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _LineaDato(
            icono: Icons.badge_rounded,
            texto: 'CI: ${registro.ci} - Edad: ${registro.edad}',
          ),
          _LineaDato(
            icono: Icons.priority_high_rounded,
            texto: 'Prioridad: ${textoPrioridad(registro.prioridad)}',
          ),
          _LineaDato(
            icono: Icons.medical_information_rounded,
            texto: 'Motivo: ${registro.motivoInternacion}',
          ),
          _LineaDato(
            icono: Icons.local_hospital_rounded,
            texto: 'Area: ${registro.areaMedica}',
          ),
          _LineaDato(
            icono: Icons.health_and_safety_rounded,
            texto: 'Medico: ${registro.medicoResponsable}',
          ),
          _LineaDato(
            icono: Icons.play_circle_fill_rounded,
            texto: 'Inicio: ${fecha(registro.fechaInicio)}',
          ),
          _LineaDato(
            icono: Icons.stop_circle_rounded,
            texto: 'Fin: ${fecha(registro.fechaFin)}',
          ),
          if (registro.fechaAlta != null)
            _LineaDato(
              icono: Icons.verified_rounded,
              texto: 'Alta: ${fecha(registro.fechaAlta!)}',
            ),
          _LineaDato(
            icono: Icons.notes_rounded,
            texto: 'Obs: ${registro.observaciones}',
          ),
        ],
      ),
    );
  }
}

class _LineaDato extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _LineaDato({
    required this.icono,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icono,
            color: AppColors.vino,
            size: 17,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                color: AppColors.texto,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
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
            Icons.folder_rounded,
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