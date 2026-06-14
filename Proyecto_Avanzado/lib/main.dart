import 'package:flutter/material.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(const ControlHospitalApp());
}

class ControlHospitalApp extends StatelessWidget {
  const ControlHospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Camas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        colorSchemeSeed: const Color(0xFF7B1E3A),
        scaffoldBackgroundColor: const Color(0xFFF9EEF2),
      ),
      home: const MainNavigation(),
    );
  }
}