import 'package:flutter/material.dart';
import '../services/hospital_service.dart';
import '../widgets/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/liquid_background.dart';

class AboutScreen extends StatelessWidget {
  final HospitalService service;

  const AboutScreen({
    super.key,
    required this.service,
  });

  final List<Map<String, String>> participantes = const [
    {
      'nro': '64',
      'nombre': 'Jose Alejandro Diaz Ali',
      'celular': '64232489',
    },
    {
      'nro': '127',
      'nombre': 'Diego Anderson Quisbert Condori',
      'celular': '62432771',
    },
    {
      'nro': '130',
      'nombre': 'Camila Susana Quispe Lopez',
      'celular': '69864581',
    },
    {
      'nro': '137',
      'nombre': 'Eynar Aaron Tarifa Duran',
      'celular': '77505766',
    },
    {
      'nro': '141',
      'nombre': 'Ariel Alejandro Terrazas Zalles',
      'celular': '71516271',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const LiquidBackground(),
        SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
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
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.health_and_safety_rounded,
                          color: Colors.white,
                          size: 62,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'M.A.S.-I.P.S.P.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 31,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Modulo Administrativo de Salud e Integracion de Pacientes, Salas y Procedimientos',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  radius: 30,
                  padding: const EdgeInsets.all(18),
                  tintColor: AppColors.hospitalAzul,
                  child: const Column(
                    children: [
                      _InfoTile(
                        icono: Icons.apps_rounded,
                        titulo: 'App avanzada',
                        valor:
                        'MAS-IPSP Camas - Simulador de Control de Camas y Salas Hospitalarias',
                        color: AppColors.vino,
                      ),
                      _InfoTile(
                        icono: Icons.local_hospital_rounded,
                        titulo: 'Area',
                        valor: 'Hospitales y Centros de Salud',
                        color: AppColors.hospitalVerde,
                      ),
                      _InfoTile(
                        icono: Icons.code_rounded,
                        titulo: 'Tecnologia',
                        valor: 'Flutter + Dart',
                        color: AppColors.hospitalAzul,
                      ),
                      _InfoTile(
                        icono: Icons.groups_rounded,
                        titulo: 'Grupo',
                        valor: 'Grupo 10 - Los Ponchos Rojos de Senkata',
                        color: AppColors.hospitalRojo,
                      ),
                      _InfoTile(
                        icono: Icons.wifi_off_rounded,
                        titulo: 'Funcionamiento',
                        valor:
                        'La app funciona sin internet y sin base de datos externa. Todo se maneja en memoria con listas locales en Dart.',
                        color: AppColors.hospitalNaranja,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  radius: 30,
                  padding: const EdgeInsets.all(18),
                  tintColor: AppColors.vino,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Participantes',
                        style: TextStyle(
                          color: AppColors.vino,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Grupo 10 - Los Ponchos Rojos de Senkata',
                        style: TextStyle(
                          color: AppColors.textoSuave,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...participantes.map((item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.vino.withValues(alpha: 0.10),
                                Colors.white.withValues(alpha: 0.78),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.vino.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.vino,
                                  borderRadius: BorderRadius.circular(17),
                                ),
                                child: Center(
                                  child: Text(
                                    item['nro']!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['nombre']!,
                                      style: const TextStyle(
                                        color: AppColors.texto,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Celular: ${item['celular']}',
                                      style: const TextStyle(
                                        color: AppColors.textoSuave,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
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
                  tintColor: AppColors.hospitalVerde,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Funciones implementadas',
                        style: TextStyle(
                          color: AppColors.vino,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 12),
                      _FuncionItem(
                        texto: 'Panel principal con indicadores generales.',
                      ),
                      _FuncionItem(
                        texto: 'Control de salas y camas hospitalarias.',
                      ),
                      _FuncionItem(
                        texto:
                        'Estados: disponible, ocupada, limpieza, mantenimiento y reservada.',
                      ),
                      _FuncionItem(
                        texto: 'Registro completo de ocupacion de pacientes.',
                      ),
                      _FuncionItem(
                        texto: 'Validaciones administrativas.',
                      ),
                      _FuncionItem(
                        texto: 'Busqueda por nombre y CI.',
                      ),
                      _FuncionItem(
                        texto: 'Filtros por sala, estado y prioridad.',
                      ),
                      _FuncionItem(
                        texto: 'Reportes por rango de fechas.',
                      ),
                      _FuncionItem(
                        texto: 'Alertas administrativas automaticas.',
                      ),
                      _FuncionItem(
                        texto: 'Reportes administrativos y PDF local.',
                      ),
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

class _InfoTile extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final Color color;

  const _InfoTile({
    required this.icono,
    required this.titulo,
    required this.valor,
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
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icono,
              color: Colors.white,
              size: 29,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  valor,
                  style: const TextStyle(
                    color: AppColors.texto,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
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

class _FuncionItem extends StatelessWidget {
  final String texto;

  const _FuncionItem({
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      tintColor: AppColors.hospitalVerde,
      glow: false,
      margin: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.hospitalVerde,
            size: 23,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                color: AppColors.texto,
                fontSize: 14,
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