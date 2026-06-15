import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../services/hospital_service.dart';
import '../services/pdf_service.dart';
import '../widgets/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/liquid_background.dart';
import '../widgets/metric_card.dart';

class ReportesScreen extends StatefulWidget {
  final HospitalService service;

  const ReportesScreen({
    super.key,
    required this.service,
  });

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  String filtroSala = 'Todas';
  String filtroPrioridad = 'Todas';

  late DateTime fechaInicio;
  late DateTime fechaFin;

  @override
  void initState() {
    super.initState();

    final hoy = DateTime.now();
    fechaInicio = DateTime(hoy.year, hoy.month, 1);
    fechaFin = DateTime(hoy.year, hoy.month, hoy.day);
  }

  String fechaTexto(DateTime valor) {
    final d = valor.day.toString().padLeft(2, '0');
    final m = valor.month.toString().padLeft(2, '0');
    final y = valor.year.toString();

    return '$d/$m/$y';
  }

  String fechaHoraTexto(DateTime valor) {
    final d = valor.day.toString().padLeft(2, '0');
    final m = valor.month.toString().padLeft(2, '0');
    final y = valor.year.toString();
    final h = valor.hour.toString().padLeft(2, '0');
    final min = valor.minute.toString().padLeft(2, '0');

    return '$d/$m/$y $h:$min';
  }

  String porcentaje(double valor) {
    return '${(valor * 100).toStringAsFixed(1)}%';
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

  List<RegistroOcupacion> historialFiltrado() {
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

    final prioridad = prioridadDesdeFiltro();

    final registros = widget.service.historialGeneral.where((registro) {
      final coincideSala =
          filtroSala == 'Todas' || registro.salaNombre == filtroSala;

      final coincidePrioridad =
          prioridad == null || registro.prioridad == prioridad;

      final cruzaRango = !registro.fechaInicio.isAfter(fin) &&
          !registro.fechaFin.isBefore(inicio);

      return coincideSala && coincidePrioridad && cruzaRango;
    }).toList();

    registros.sort((a, b) => b.fechaInicio.compareTo(a.fechaInicio));

    return registros;
  }

  Future<void> seleccionarFechaInicio() async {
    final nuevaFecha = await showDatePicker(
      context: context,
      initialDate: fechaInicio,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (nuevaFecha != null) {
      setState(() {
        fechaInicio = nuevaFecha;

        if (fechaFin.isBefore(fechaInicio)) {
          fechaFin = fechaInicio;
        }
      });
    }
  }

  Future<void> seleccionarFechaFin() async {
    final nuevaFecha = await showDatePicker(
      context: context,
      initialDate: fechaFin,
      firstDate: fechaInicio,
      lastDate: DateTime(2035),
    );

    if (nuevaFecha != null) {
      setState(() {
        fechaFin = nuevaFecha;
      });
    }
  }

  int contarActivos(List<RegistroOcupacion> registros) {
    return registros.where((item) => item.activo).length;
  }

  int contarAltas(List<RegistroOcupacion> registros) {
    return registros.where((item) => !item.activo).length;
  }

  String salaMayorMovimiento(List<RegistroOcupacion> registros) {
    if (registros.isEmpty) {
      return 'Sin datos';
    }

    final mapa = <String, int>{};

    for (final item in registros) {
      mapa[item.salaNombre] = (mapa[item.salaNombre] ?? 0) + 1;
    }

    var mayor = mapa.entries.first;

    for (final item in mapa.entries) {
      if (item.value > mayor.value) {
        mayor = item;
      }
    }

    return '${mayor.key} (${mayor.value})';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.service,
      builder: (context, _) {
        final historial = historialFiltrado();
        final mayor = widget.service.salaConMayorOcupacion();
        final menor = widget.service.salaConMenorOcupacion();

        final opcionesSala = [
          'Todas',
          ...widget.service.salas.map((sala) => sala.nombre),
        ];

        if (!opcionesSala.contains(filtroSala)) {
          filtroSala = 'Todas';
        }

        return Stack(
          children: [
            const LiquidBackground(),
            SafeArea(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
                children: [
                  _HeaderReportes(
                    fechaInicio: fechaInicio,
                    fechaFin: fechaFin,
                    fechaTexto: fechaTexto,
                    onFechaInicio: seleccionarFechaInicio,
                    onFechaFin: seleccionarFechaFin,
                    onPdf: () async {
                      await PdfService.generarReporteAdministrativo(
                        service: widget.service,
                        fechaInicio: fechaInicio,
                        fechaFin: fechaFin,
                        filtroSala: filtroSala,
                        filtroPrioridad: prioridadDesdeFiltro(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _FiltrosReportes(
                    filtroSala: filtroSala,
                    filtroPrioridad: filtroPrioridad,
                    opcionesSala: opcionesSala,
                    onSala: (value) {
                      setState(() {
                        filtroSala = value;
                      });
                    },
                    onPrioridad: (value) {
                      setState(() {
                        filtroPrioridad = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount:
                    MediaQuery.of(context).size.width > 650 ? 4 : 2,
                    childAspectRatio: 1.0,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: [
                      MetricCard(
                        titulo: 'Registros',
                        valor: historial.length.toString(),
                        icono: Icons.manage_search_rounded,
                        color: AppColors.vino,
                      ),
                      MetricCard(
                        titulo: 'Activos',
                        valor: contarActivos(historial).toString(),
                        icono: Icons.monitor_heart_rounded,
                        color: AppColors.hospitalRojo,
                      ),
                      MetricCard(
                        titulo: 'Altas',
                        valor: contarAltas(historial).toString(),
                        icono: Icons.check_circle_rounded,
                        color: AppColors.hospitalVerde,
                      ),
                      MetricCard(
                        titulo: 'Ocupacion',
                        valor: porcentaje(
                          widget.service.porcentajeOcupacionGeneral,
                        ),
                        icono: Icons.percent_rounded,
                        color: AppColors.hospitalAzul,
                        progreso: widget.service.porcentajeOcupacionGeneral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: 30,
                    padding: const EdgeInsets.all(18),
                    tintColor: AppColors.vino,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _TituloReporte(
                          titulo: 'Indicadores principales',
                          subtitulo: 'Resumen actual del hospital.',
                          icono: Icons.insights_rounded,
                        ),
                        const SizedBox(height: 12),
                        _IndicadorReporte(
                          titulo: 'Mayor ocupacion actual',
                          valor: mayor == null
                              ? 'Sin datos'
                              : '${mayor.nombre} - ${porcentaje(mayor.porcentajeOcupacion())}',
                          icono: Icons.trending_up_rounded,
                          color: AppColors.hospitalRojo,
                        ),
                        _IndicadorReporte(
                          titulo: 'Menor ocupacion actual',
                          valor: menor == null
                              ? 'Sin datos'
                              : '${menor.nombre} - ${porcentaje(menor.porcentajeOcupacion())}',
                          icono: Icons.trending_down_rounded,
                          color: AppColors.hospitalVerde,
                        ),
                        _IndicadorReporte(
                          titulo: 'Mayor movimiento del rango',
                          valor: salaMayorMovimiento(historial),
                          icono: Icons.local_hospital_rounded,
                          color: AppColors.hospitalAzul,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: 30,
                    padding: const EdgeInsets.all(18),
                    tintColor: AppColors.hospitalVerde,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _TituloReporte(
                          titulo: 'Ocupacion por sala',
                          subtitulo: 'Porcentaje actual de cada sala.',
                          icono: Icons.bar_chart_rounded,
                        ),
                        const SizedBox(height: 12),
                        ...widget.service.salas.map((sala) {
                          final valor = sala.porcentajeOcupacion();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.80),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.vino.withValues(alpha: 0.10),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        sala.nombre,
                                        style: const TextStyle(
                                          color: AppColors.texto,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      porcentaje(valor),
                                      style: TextStyle(
                                        color: valor >= 0.80
                                            ? AppColors.hospitalRojo
                                            : AppColors.hospitalVerde,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(100),
                                  child: LinearProgressIndicator(
                                    value: valor,
                                    minHeight: 11,
                                    color: valor >= 0.80
                                        ? AppColors.hospitalRojo
                                        : AppColors.hospitalVerde,
                                    backgroundColor:
                                    AppColors.vino.withValues(alpha: 0.10),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: 30,
                    padding: const EdgeInsets.all(18),
                    tintColor: AppColors.hospitalNaranja,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TituloReporte(
                          titulo: 'Historial (${historial.length})',
                          subtitulo:
                          'Pacientes registrados dentro del rango seleccionado.',
                          icono: Icons.history_rounded,
                        ),
                        const SizedBox(height: 12),
                        if (historial.isEmpty)
                          const _MensajeVacioReporte(
                            texto:
                            'No existen registros con el rango y filtros seleccionados.',
                          ),
                        ...historial.map((registro) {
                          return _RegistroReporteCard(
                            registro: registro,
                            fecha: fechaHoraTexto,
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeaderReportes extends StatelessWidget {
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final String Function(DateTime valor) fechaTexto;
  final VoidCallback onFechaInicio;
  final VoidCallback onFechaFin;
  final Future<void> Function() onPdf;

  const _HeaderReportes({
    required this.fechaInicio,
    required this.fechaFin,
    required this.fechaTexto,
    required this.onFechaInicio,
    required this.onFechaFin,
    required this.onPdf,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 34,
      padding: const EdgeInsets.all(18),
      tintColor: AppColors.vino,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AppColors.gradientePrincipal,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.26),
                ),
              ),
              child: const Icon(
                Icons.analytics_rounded,
                color: Colors.white,
                size: 48,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Reportes administrativos',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${fechaTexto(fechaInicio)} hasta ${fechaTexto(fechaFin)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _BotonHeaderReporte(
                    texto: 'Desde',
                    icono: Icons.date_range_rounded,
                    onTap: onFechaInicio,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BotonHeaderReporte(
                    texto: 'Hasta',
                    icono: Icons.event_rounded,
                    onTap: onFechaFin,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                onPressed: () async {
                  await onPdf();
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.picture_as_pdf_rounded,
                      color: AppColors.vino,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Generar PDF',
                      style: TextStyle(
                        color: AppColors.vino,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BotonHeaderReporte extends StatelessWidget {
  final String texto;
  final IconData icono;
  final VoidCallback onTap;

  const _BotonHeaderReporte({
    required this.texto,
    required this.icono,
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
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icono,
              color: AppColors.vino,
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              texto,
              style: const TextStyle(
                color: AppColors.vino,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltrosReportes extends StatelessWidget {
  final String filtroSala;
  final String filtroPrioridad;
  final List<String> opcionesSala;
  final void Function(String value) onSala;
  final void Function(String value) onPrioridad;

  const _FiltrosReportes({
    required this.filtroSala,
    required this.filtroPrioridad,
    required this.opcionesSala,
    required this.onSala,
    required this.onPrioridad,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      tintColor: AppColors.hospitalAzul,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TituloReporte(
            titulo: 'Filtros',
            subtitulo: 'Selecciona sala y prioridad.',
            icono: Icons.tune_rounded,
          ),
          const SizedBox(height: 12),
          _SelectorReporte(
            label: 'Sala',
            valor: filtroSala,
            opciones: opcionesSala,
            onChanged: onSala,
          ),
          const SizedBox(height: 10),
          _SelectorReporte(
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
      ),
    );
  }
}

class _SelectorReporte extends StatelessWidget {
  final String label;
  final String valor;
  final List<String> opciones;
  final void Function(String value) onChanged;

  const _SelectorReporte({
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
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.88),
        prefixIcon: Icon(
          label == 'Sala'
              ? Icons.meeting_room_rounded
              : Icons.priority_high_rounded,
          color: AppColors.vino,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      items: opciones.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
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

class _TituloReporte extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;

  const _TituloReporte({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.vino.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Icon(
            icono,
            color: AppColors.vino,
            size: 27,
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
                  fontSize: 21,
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

class _IndicadorReporte extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;

  const _IndicadorReporte({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      tintColor: color,
      glow: false,
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              icono,
              color: color,
              size: 28,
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
                    color: AppColors.textoSuave,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  valor,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RegistroReporteCard extends StatelessWidget {
  final RegistroOcupacion registro;
  final String Function(DateTime valor) fecha;

  const _RegistroReporteCard({
    required this.registro,
    required this.fecha,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.prioridad(registro.prioridad);

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(14),
      tintColor: color,
      glow: false,
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.person_rounded,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${registro.pacienteNombre}\nCI: ${registro.ci} | Edad: ${registro.edad}\nSala: ${registro.salaNombre} - Cama ${registro.camaNumero}\nInicio: ${fecha(registro.fechaInicio)}\nFin: ${fecha(registro.fechaFin)}\nPrioridad: ${textoPrioridad(registro.prioridad)}\nEstado: ${registro.activo ? 'Activo' : 'Alta registrada'}',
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
  }
}

class _MensajeVacioReporte extends StatelessWidget {
  final String texto;

  const _MensajeVacioReporte({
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