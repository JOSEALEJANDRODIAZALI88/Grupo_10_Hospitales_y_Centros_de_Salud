import 'package:flutter/material.dart';
import '../models/cama.dart';
import '../models/sala.dart';
import 'home_screen.dart';
import 'control_screen.dart';
import 'resumen_screen.dart';
import 'grupo_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int paginaActual = 0;

  final Color colorVino = const Color(0xFF7B1E3A);

  late List<Sala> salas;

  @override
  void initState() {
    super.initState();

    salas = [
      Sala(
        nombre: 'Emergencias',
        area: 'Atencion inmediata',
        camas: List.generate(4, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Internacion',
        area: 'Pacientes hospitalizados',
        camas: List.generate(5, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Terapia Intensiva',
        area: 'Cuidados criticos',
        camas: List.generate(3, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Pediatria',
        area: 'Atencion infantil',
        camas: List.generate(4, (index) => Cama(numero: index + 1)),
      ),
    ];
  }

  int get totalCamas {
    int total = 0;

    for (var sala in salas) {
      total += sala.camas.length;
    }

    return total;
  }

  int contarPorEstado(EstadoCama estado) {
    int total = 0;

    for (var sala in salas) {
      for (var cama in sala.camas) {
        if (cama.estado == estado) {
          total++;
        }
      }
    }

    return total;
  }

  void cambiarEstado(Cama cama, EstadoCama estado) {
    setState(() {
      cama.estado = estado;

      if (estado != EstadoCama.ocupada) {
        cama.paciente = '';
      }
    });
  }

  void ocuparCama(Cama cama) {
    setState(() {
      cama.estado = EstadoCama.ocupada;
      cama.paciente = 'Paciente asignado';
    });
  }

  void reiniciarSistema() {
    setState(() {
      for (var sala in salas) {
        for (var cama in sala.camas) {
          cama.estado = EstadoCama.disponible;
          cama.paciente = '';
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> titulos = [
      'Inicio',
      'Control de Camas',
      'Resumen General',
      'Grupo 10',
    ];

    final int disponibles = contarPorEstado(EstadoCama.disponible);
    final int ocupadas = contarPorEstado(EstadoCama.ocupada);
    final int mantenimiento = contarPorEstado(EstadoCama.mantenimiento);

    final List<Widget> paginas = [
      HomeScreen(
        totalCamas: totalCamas,
        disponibles: disponibles,
        ocupadas: ocupadas,
        mantenimiento: mantenimiento,
      ),
      ControlScreen(
        salas: salas,
        cambiarEstado: cambiarEstado,
        ocuparCama: ocuparCama,
      ),
      ResumenScreen(
        totalCamas: totalCamas,
        disponibles: disponibles,
        ocupadas: ocupadas,
        mantenimiento: mantenimiento,
      ),
      const GrupoScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorVino,
        centerTitle: true,
        title: Text(
          titulos[paginaActual],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: reiniciarSistema,
            icon: const Icon(
              Icons.restart_alt,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: paginas[paginaActual],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: paginaActual,
        selectedItemColor: colorVino,
        unselectedItemColor: Colors.black54,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            paginaActual = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bed),
            label: 'Control',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Resumen',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups),
            label: 'Grupo',
          ),
        ],
      ),
    );
  }
}