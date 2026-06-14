# App Avanzada: Simulador de Control de Camas y Salas

## Grupo
Grupo 10 - Los Ponchos Rojos De Senkata

## Area
Hospitales y Centros de Salud

## Proyecto
M.A.S.-I.P.S.P.  
Modulo de Administracion en Salud e Integracion de Pacientes, Salas y Procedimientos

## Integrante
Jose Alejandro Diaz Ali  
Numero de lista: 64  
Carrera: Informatica  
Materia: INF-245 Programacion de Dispositivos

## Descripcion
Esta aplicacion movil fue desarrollada en Flutter y permite simular el control de camas y salas dentro de un hospital o centro de salud.

La aplicacion funciona sin conexion a internet, no utiliza base de datos y maneja toda la informacion en memoria.

## Pantallas principales
1. Inicio
2. Control de Camas
3. Resumen General
4. Grupo

## Funcionalidades
- Mostrar salas hospitalarias.
- Mostrar camas por cada sala.
- Cambiar el estado de cada cama.
- Registrar una cama como disponible.
- Registrar una cama como ocupada.
- Registrar una cama en mantenimiento.
- Actualizar el resumen general automaticamente.
- Reiniciar todo el sistema.
- Mostrar informacion del grupo.

## Estados de camas
- Disponible
- Ocupada
- Mantenimiento

## Widgets utilizados
- MaterialApp
- Scaffold
- AppBar
- BottomNavigationBar
- Container
- Column
- Row
- Text
- Icon
- ListView
- SingleChildScrollView
- ElevatedButton
- LinearProgressIndicator
- CircleAvatar

## Logica usada
La aplicacion utiliza clases modelo para representar salas y camas. Cada sala contiene una lista de camas. Cada cama tiene numero, estado y paciente asignado.

Cuando el usuario presiona un boton, se utiliza setState para actualizar el estado de la cama y refrescar la interfaz. El resumen general se calcula automaticamente contando las camas disponibles, ocupadas y en mantenimiento.

## Ejecucion
flutter pub get
flutter run

## Generar APK
flutter clean
flutter pub get
flutter build apk

## Archivo APK
build/app/outputs/flutter-apk/app-release.apk