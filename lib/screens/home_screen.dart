import 'dart:math';
import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../services/hospital_service.dart';
import '../widgets/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/metric_card.dart';

class HomeScreen extends StatelessWidget {
  final HospitalService service;

  const HomeScreen({
    super.key,
    required this.service,
  });

  String porcentaje(double valor) {
    return '${(valor * 100).toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final alertas = service.alertasAdministrativas();
    final ocupacionGeneral = service.porcentajeOcupacionGeneral;

    return Stack(
      children: [
        const _FondoLiquidHospital(),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
            child: Column(
              children: [
                GlassCard(
                  radius: 34,
                  padding: const EdgeInsets.all(18),
                  tintColor: AppColors.vino,
                  intense: true,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientePrincipal,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.vino.withValues(alpha: 0.28),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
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
                            Icons.local_hospital_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'MAS-IPSP Camas',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Simulador de Control de Camas y Salas Hospitalarias',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          porcentaje(ocupacionGeneral),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 38,
                                            fontWeight: FontWeight.w900,
                                            height: 1,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Ocupacion general',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Container(
                                    width: 74,
                                    height: 74,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.14),
                                      border: Border.all(
                                        color:
                                        Colors.white.withValues(alpha: 0.22),
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        ocupacionGeneral >= 0.80
                                            ? Icons.warning_rounded
                                            : Icons.verified_rounded,
                                        color: Colors.white,
                                        size: 42,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(100),
                                child: LinearProgressIndicator(
                                  value: ocupacionGeneral,
                                  minHeight: 16,
                                  color: ocupacionGeneral >= 0.80
                                      ? AppColors.hospitalRojo
                                      : AppColors.hospitalVerde,
                                  backgroundColor:
                                  Colors.white.withValues(alpha: 0.24),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (ocupacionGeneral >= 0.80)
                  GlassCard(
                    radius: 26,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 14),
                    tintColor: AppColors.hospitalRojo,
                    intense: true,
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.hospitalRojo,
                                AppColors.hospitalRojo.withValues(alpha: 0.72),
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Alerta: la ocupacion general supera el 80%. Se recomienda habilitar camas o revisar salas criticas.',
                            style: TextStyle(
                              color: AppColors.hospitalRojo,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                      titulo: 'Salas',
                      valor: service.totalSalas.toString(),
                      icono: Icons.meeting_room_rounded,
                      color: AppColors.vino,
                    ),
                    MetricCard(
                      titulo: 'Total camas',
                      valor: service.totalCamas.toString(),
                      icono: Icons.bed_rounded,
                      color: AppColors.hospitalAzul,
                    ),
                    MetricCard(
                      titulo: 'Disponibles',
                      valor: service.camasDisponibles.toString(),
                      icono: Icons.check_circle_rounded,
                      color: AppColors.hospitalVerde,
                    ),
                    MetricCard(
                      titulo: 'Ocupadas',
                      valor: service.camasOcupadas.toString(),
                      icono: Icons.person_rounded,
                      color: AppColors.hospitalRojo,
                    ),
                    MetricCard(
                      titulo: 'Limpieza',
                      valor: service.camasLimpieza.toString(),
                      icono: Icons.cleaning_services_rounded,
                      color: AppColors.hospitalNaranja,
                    ),
                    MetricCard(
                      titulo: 'Mantenimiento',
                      valor: service.camasMantenimiento.toString(),
                      icono: Icons.build_circle_rounded,
                      color: AppColors.hospitalGris,
                    ),
                    MetricCard(
                      titulo: 'Reservadas',
                      valor: service.camasReservadas.toString(),
                      icono: Icons.event_available_rounded,
                      color: AppColors.hospitalAzul,
                    ),
                    MetricCard(
                      titulo: 'Pacientes activos',
                      valor: service.pacientesActivos.toString(),
                      icono: Icons.monitor_heart_rounded,
                      color: AppColors.vino,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GlassCard(
                  radius: 30,
                  padding: const EdgeInsets.all(18),
                  tintColor: alertas.isEmpty
                      ? AppColors.hospitalVerde
                      : AppColors.hospitalRojo,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.notifications_active_rounded,
                            color: AppColors.vino,
                            size: 30,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Alertas administrativas',
                              style: TextStyle(
                                color: AppColors.vino,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (alertas.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.hospitalVerde
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                color: AppColors.hospitalVerde,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'No existen alertas administrativas en este momento.',
                                  style: TextStyle(
                                    color: AppColors.hospitalVerde,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ...alertas.map((alerta) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.hospitalRojo
                                .withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.hospitalRojo
                                  .withValues(alpha: 0.20),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_rounded,
                                color: AppColors.hospitalRojo,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  alerta,
                                  style: const TextStyle(
                                    color: AppColors.hospitalRojo,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                  ),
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
                  tintColor: AppColors.hospitalAzul,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Distribucion por salas',
                        style: TextStyle(
                          color: AppColors.vino,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...service.salas.map((sala) {
                        final porcentajeSala = sala.porcentajeOcupacion();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.82),
                                AppColors.vino.withValues(alpha: 0.04),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.vino.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color:
                                      AppColors.vino.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: const Icon(
                                      Icons.local_hospital_rounded,
                                      color: AppColors.vino,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      sala.nombre,
                                      style: const TextStyle(
                                        color: AppColors.vino,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    porcentaje(porcentajeSala),
                                    style: TextStyle(
                                      color: porcentajeSala >= 0.80
                                          ? AppColors.hospitalRojo
                                          : AppColors.hospitalVerde,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(100),
                                child: LinearProgressIndicator(
                                  value: porcentajeSala,
                                  minHeight: 12,
                                  color: porcentajeSala >= 0.80
                                      ? AppColors.hospitalRojo
                                      : AppColors.hospitalVerde,
                                  backgroundColor:
                                  AppColors.vino.withValues(alpha: 0.10),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _MiniEstado(
                                    label: 'D',
                                    valor: sala.contarEstado(
                                      EstadoCama.disponible,
                                    ),
                                    color: AppColors.hospitalVerde,
                                  ),
                                  _MiniEstado(
                                    label: 'O',
                                    valor: sala.contarEstado(
                                      EstadoCama.ocupada,
                                    ),
                                    color: AppColors.hospitalRojo,
                                  ),
                                  _MiniEstado(
                                    label: 'L',
                                    valor: sala.contarEstado(
                                      EstadoCama.limpieza,
                                    ),
                                    color: AppColors.hospitalNaranja,
                                  ),
                                  _MiniEstado(
                                    label: 'M',
                                    valor: sala.contarEstado(
                                      EstadoCama.mantenimiento,
                                    ),
                                    color: AppColors.hospitalGris,
                                  ),
                                  _MiniEstado(
                                    label: 'R',
                                    valor: sala.contarEstado(
                                      EstadoCama.reservada,
                                    ),
                                    color: AppColors.hospitalAzul,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniEstado extends StatelessWidget {
  final String label;
  final int valor;
  final Color color;

  const _MiniEstado({
    required this.label,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          '$label: $valor',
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

class _FondoLiquidHospital extends StatelessWidget {
  const _FondoLiquidHospital();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LiquidBackgroundPainter(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.fondoHospital,
        ),
      ),
    );
  }
}

class _LiquidBackgroundPainter extends CustomPainter {
  const _LiquidBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.vino.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.08, size.height * 0.16),
          radius: max(size.width, size.height) * 0.36,
        ),
      );

    final paint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.hospitalAzul.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.92, size.height * 0.34),
          radius: max(size.width, size.height) * 0.34,
        ),
      );

    final paint3 = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.hospitalVerde.withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.32, size.height * 0.86),
          radius: max(size.width, size.height) * 0.32,
        ),
      );

    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.16),
      max(size.width, size.height) * 0.36,
      paint1,
    );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.34),
      max(size.width, size.height) * 0.34,
      paint2,
    );
    canvas.drawCircle(
      Offset(size.width * 0.32, size.height * 0.86),
      max(size.width, size.height) * 0.32,
      paint3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}