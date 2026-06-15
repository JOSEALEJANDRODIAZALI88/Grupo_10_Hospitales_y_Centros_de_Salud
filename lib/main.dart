import 'package:flutter/material.dart';
import 'services/hospital_service.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(const MasIpspCamasApp());
}

class MasIpspCamasApp extends StatefulWidget {
  const MasIpspCamasApp({super.key});

  @override
  State<MasIpspCamasApp> createState() => _MasIpspCamasAppState();
}

class _MasIpspCamasAppState extends State<MasIpspCamasApp> {
  late final HospitalService hospitalService;

  @override
  void initState() {
    super.initState();
    hospitalService = HospitalService();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MAS-IPSP Camas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xFFF3F7F8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7B1E3A),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          foregroundColor: Colors.white,
        ),
      ),
      home: MainNavigation(service: hospitalService),
    );
  }
}