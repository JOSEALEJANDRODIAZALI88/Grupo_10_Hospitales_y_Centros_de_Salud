import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../services/hospital_service.dart';
import '../widgets/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/liquid_background.dart';

class EstadisticasScreen extends StatelessWidget {
  final HospitalService service;

  const EstadisticasScreen({
    super.key,
    required this.service,
  });

  String porcentaje(double valor) {
    return '${(valor * 100).toStringAsFixed(1)}%';
  }

  int contarPrioridad(PrioridadPaciente prioridad) {
    int total = 0;

    for (final sala in service.salas) {
      for (final cama in sala.camas) {
        if (cama.ocupacionActual?.prioridad == prioridad) {
          total++;
        }
      }
    }

    return total;
  }

  int totalHistorial() {
    int total = 0;

    for (final sala in service.salas) {
      for (final cama in sala.camas) {
        total += cama.historial.length;
      }
    }

    return total;
  }

  int totalActivos() {
    int total = 0;

    for (final sala in service.salas) {
      for (final cama in sala.camas) {
        if (cama.ocupacionActual != null) {
          total++;
        }
      }
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final total = service.totalCamas;
        final ocupadas = service.camasOcupadas;
        final disponibles = service.camasDisponibles;
        final ocupacion = service.porcentajeOcupacionGeneral;
        final historial = totalHistorial();
        final activos = totalActivos();

        return Stack(
          children: [
            const LiquidBackground(),
            SafeArea(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
                children: [
                  _HeaderEstadisticas(
                    total: total,
                    ocupadas: ocupadas,
                    disponibles: disponibles,
                    porcentajeTexto: porcentaje(ocupacion),
                    porcentajeValor: ocupacion,
                  ),
                  const SizedBox(height: 16),
                  const _TituloSeccion(
                    titulo: 'Indicadores principales',
                    subtitulo: 'Resumen administrativo del hospital.',
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compacto = constraints.maxWidth < 390;

                      if (compacto) {
                        return Column(
                          children: [
                            _IndicadorCard(
                              titulo: 'Camas totales',
                              valor: total.toString(),
                              icono: Icons.bed_rounded,
                              color: AppColors.vino,
                            ),
                            _IndicadorCard(
                              titulo: 'Pacientes activos',
                              valor: activos.toString(),
                              icono: Icons.person_rounded,
                              color: AppColors.hospitalRojo,
                            ),
                            _IndicadorCard(
                              titulo: 'Disponibles',
                              valor: disponibles.toString(),
                              icono: Icons.check_circle_rounded,
                              color: AppColors.hospitalVerde,
                            ),
                            _IndicadorCard(
                              titulo: 'Historial',
                              valor: historial.toString(),
                              icono: Icons.history_rounded,
                              color: AppColors.hospitalAzul,
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _IndicadorCard(
                                  titulo: 'Camas totales',
                                  valor: total.toString(),
                                  icono: Icons.bed_rounded,
                                  color: AppColors.vino,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _IndicadorCard(
                                  titulo: 'Pacientes activos',
                                  valor: activos.toString(),
                                  icono: Icons.person_rounded,
                                  color: AppColors.hospitalRojo,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: _IndicadorCard(
                                  titulo: 'Disponibles',
                                  valor: disponibles.toString(),
                                  icono: Icons.check_circle_rounded,
                                  color: AppColors.hospitalVerde,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _IndicadorCard(
                                  titulo: 'Historial',
                                  valor: historial.toString(),
                                  icono: Icons.history_rounded,
                                  color: AppColors.hospitalAzul,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const _TituloSeccion(
                    titulo: 'Prioridad de pacientes',
                    subtitulo: 'Distribucion de pacientes activos.',
                  ),
                  const SizedBox(height: 12),
                  _PrioridadPanel(
                    baja: contarPrioridad(PrioridadPaciente.baja),
                    media: contarPrioridad(PrioridadPaciente.media),
                    alta: contarPrioridad(PrioridadPaciente.alta),
                    critica: contarPrioridad(PrioridadPaciente.critica),
                  ),
                  const SizedBox(height: 16),
                  const _TituloSeccion(
                    titulo: 'Ocupacion por sala',
                    subtitulo: 'Porcentaje de uso de camas por area.',
                  ),
                  const SizedBox(height: 12),
                  if (service.salas.isEmpty)
                    const _MensajeVacio(
                      texto: 'No hay salas registradas.',
                    )
                  else
                    ...service.salas.map((sala) {
                      return _SalaEstadisticaCard(
                        nombre: sala.nombre,
                        area: sala.area,
                        total: sala.camas.length,
                        ocupadas: sala.contarEstado(EstadoCama.ocupada),
                        disponibles: sala.contarEstado(EstadoCama.disponible),
                        limpieza: sala.contarEstado(EstadoCama.limpieza),
                        mantenimiento:
                        sala.contarEstado(EstadoCama.mantenimiento),
                        reservadas: sala.contarEstado(EstadoCama.reservada),
                        porcentajeValor: sala.porcentajeOcupacion(),
                        porcentajeTexto: porcentaje(sala.porcentajeOcupacion()),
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

class _HeaderEstadisticas extends StatelessWidget {
  final int total;
  final int ocupadas;
  final int disponibles;
  final String porcentajeTexto;
  final double porcentajeValor;

  const _HeaderEstadisticas({
    required this.total,
    required this.ocupadas,
    required this.disponibles,
    required this.porcentajeTexto,
    required this.porcentajeValor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 34,
      padding: const EdgeInsets.all(18),
      tintColor: AppColors.hospitalVerde,
      intense: true,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.hospitalVerde,
              AppColors.hospitalAzul,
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
                    Icons.analytics_rounded,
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
                        'Estadisticas',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Indicadores y ocupacion por sala',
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
                  icono: Icons.apps_rounded,
                ),
                const SizedBox(width: 10),
                _MiniStat(
                  titulo: 'Ocupadas',
                  valor: ocupadas.toString(),
                  icono: Icons.person_rounded,
                ),
                const SizedBox(width: 10),
                _MiniStat(
                  titulo: 'Libres',
                  valor: disponibles.toString(),
                  icono: Icons.check_circle_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: porcentajeValor,
                      minHeight: 13,
                      color: porcentajeValor >= 0.8
                          ? AppColors.hospitalRojo
                          : Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.24),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  porcentajeTexto,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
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

class _IndicadorCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;

  const _IndicadorCard({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 10),
      tintColor: color,
      glow: false,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Icon(
              icono,
              color: color,
              size: 29,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              titulo,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.texto,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            valor,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrioridadPanel extends StatelessWidget {
  final int baja;
  final int media;
  final int alta;
  final int critica;

  const _PrioridadPanel({
    required this.baja,
    required this.media,
    required this.alta,
    required this.critica,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 28,
      padding: const EdgeInsets.all(15),
      tintColor: AppColors.hospitalAzul,
      glow: false,
      child: Column(
        children: [
          _PrioridadFila(
            titulo: 'Baja',
            valor: baja,
            color: AppColors.prioridad(PrioridadPaciente.baja),
          ),
          _PrioridadFila(
            titulo: 'Media',
            valor: media,
            color: AppColors.prioridad(PrioridadPaciente.media),
          ),
          _PrioridadFila(
            titulo: 'Alta',
            valor: alta,
            color: AppColors.prioridad(PrioridadPaciente.alta),
          ),
          _PrioridadFila(
            titulo: 'Critica',
            valor: critica,
            color: AppColors.prioridad(PrioridadPaciente.critica),
          ),
        ],
      ),
    );
  }
}

class _PrioridadFila extends StatelessWidget {
  final String titulo;
  final int valor;
  final Color color;

  const _PrioridadFila({
    required this.titulo,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(
            Icons.priority_high_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titulo,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            valor.toString(),
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _SalaEstadisticaCard extends StatelessWidget {
  final String nombre;
  final String area;
  final int total;
  final int ocupadas;
  final int disponibles;
  final int limpieza;
  final int mantenimiento;
  final int reservadas;
  final String porcentajeTexto;
  final double porcentajeValor;

  const _SalaEstadisticaCard({
    required this.nombre,
    required this.area,
    required this.total,
    required this.ocupadas,
    required this.disponibles,
    required this.limpieza,
    required this.mantenimiento,
    required this.reservadas,
    required this.porcentajeTexto,
    required this.porcentajeValor,
  });

  @override
  Widget build(BuildContext context) {
    final color = porcentajeValor >= 0.8
        ? AppColors.hospitalRojo
        : AppColors.hospitalVerde;

    return GlassCard(
      radius: 28,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      tintColor: color,
      glow: false,
      child: Column(
        children: [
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
                  Icons.local_hospital_rounded,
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
                      nombre,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '$area - $total camas',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textoSuave,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                porcentajeTexto,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: porcentajeValor,
              minHeight: 11,
              color: color,
              backgroundColor: color.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              _EstadoPill(
                texto: 'O $ocupadas',
                color: AppColors.hospitalRojo,
              ),
              _EstadoPill(
                texto: 'D $disponibles',
                color: AppColors.hospitalVerde,
              ),
              _EstadoPill(
                texto: 'L $limpieza',
                color: AppColors.hospitalNaranja,
              ),
              _EstadoPill(
                texto: 'M $mantenimiento',
                color: AppColors.hospitalGris,
              ),
              _EstadoPill(
                texto: 'R $reservadas',
                color: AppColors.hospitalAzul,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EstadoPill extends StatelessWidget {
  final String texto;
  final Color color;

  const _EstadoPill({
    required this.texto,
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
          texto,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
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
            Icons.insights_rounded,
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