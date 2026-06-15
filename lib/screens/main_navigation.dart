import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/hospital_service.dart';
import '../widgets/app_colors.dart';
import 'about_screen.dart';
import 'control_screen.dart';
import 'estadisticas_screen.dart';
import 'historial_screen.dart';
import 'home_screen.dart';
import 'reportes_screen.dart';

class MainNavigation extends StatefulWidget {
  final HospitalService service;

  const MainNavigation({
    super.key,
    required this.service,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int indice = 0;

  late final List<_NavItemData> items = [
    _NavItemData(
      titulo: 'Inicio',
      icono: Icons.home_rounded,
      pantalla: HomeScreen(service: widget.service),
    ),
    _NavItemData(
      titulo: 'Control',
      icono: Icons.bed_rounded,
      pantalla: ControlScreen(service: widget.service),
    ),
    _NavItemData(
      titulo: 'Reportes',
      icono: Icons.picture_as_pdf_rounded,
      pantalla: ReportesScreen(service: widget.service),
    ),
    _NavItemData(
      titulo: 'Historial',
      icono: Icons.history_rounded,
      pantalla: HistorialScreen(service: widget.service),
    ),
    _NavItemData(
      titulo: 'Stats',
      icono: Icons.analytics_rounded,
      pantalla: EstadisticasScreen(service: widget.service),
    ),
    _NavItemData(
      titulo: 'Acerca',
      icono: Icons.groups_rounded,
      pantalla: AboutScreen(service: widget.service),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey(indice),
          child: items[indice].pantalla,
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.vino.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 6);
                  },
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final activo = indice == index;

                    return _NavItem(
                      titulo: item.titulo,
                      icono: item.icono,
                      activo: activo,
                      onTap: () {
                        setState(() {
                          indice = index;
                        });
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final String titulo;
  final IconData icono;
  final Widget pantalla;

  const _NavItemData({
    required this.titulo,
    required this.icono,
    required this.pantalla,
  });
}

class _NavItem extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final bool activo;
  final VoidCallback onTap;

  const _NavItem({
    required this.titulo,
    required this.icono,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: activo ? 104 : 74,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: activo
              ? AppColors.vino.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(
            color: activo
                ? AppColors.vino.withValues(alpha: 0.20)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icono,
              color: activo ? AppColors.vino : AppColors.textoSuave,
              size: activo ? 23 : 22,
            ),
            if (activo) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  titulo,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.vino,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}