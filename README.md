# M.A.S.-I.P.S.P. - MAS-IPSP Camas

## App Avanzada - Control Hospitalario de Camas y Salas

Aplicación móvil desarrollada en **Flutter + Dart** para la materia **Programación para Dispositivos Móviles I - INF-245** de la Carrera de Informática de la Universidad Mayor de San Andrés.

El proyecto pertenece al área asignada **Hospitales y Centros de Salud** y corresponde al nivel de **APK Avanzada** del sistema **M.A.S.-I.P.S.P.**, cuyo significado es:

**Módulo Administrativo de Salud e Integración de Pacientes, Salas y Procedimientos**

La aplicación simula un sistema administrativo hospitalario para controlar salas, camas, pacientes, ocupación, historial, reportes y estadísticas, funcionando de manera local, sin conexión a internet y sin base de datos externa.

---

## Datos del proyecto

**Universidad:** Universidad Mayor de San Andrés
**Carrera:** Informática
**Materia:** Programación para Dispositivos Móviles I
**Sigla:** INF-245
**Docente:** Lic. Marcelo Aruquipa
**Área asignada:** Hospitales y Centros de Salud
**Grupo:** 10
**Nombre del grupo:** Los Ponchos Rojos de Senkata
**Gestión:** 2026

---

## Integrantes

| Nro | Integrante                      | Celular  |
| --: | ------------------------------- | -------- |
|  64 | Jose Alejandro Diaz Ali         | 64232489 |
| 127 | Diego Anderson Quisbert Condori | 62432771 |
| 130 | Camila Susana Quispe Lopez      | 69864581 |
| 137 | Eynar Aaron Tarifa Duran        | 77505766 |
| 141 | Ariel Alejandro Terrazas Zalles | 71516271 |

---

## Descripción general

**MAS-IPSP Camas** es una aplicación avanzada orientada a la administración hospitalaria. Permite controlar la disponibilidad de camas por sala, asignar pacientes, liberar camas, cambiar estados, consultar historiales, generar reportes y visualizar estadísticas generales.

La aplicación fue construida con una interfaz moderna tipo **liquid glass**, usando tarjetas redondeadas, colores hospitalarios, navegación inferior personalizada, filtros dinámicos y actualización inmediata de los datos.

El sistema trabaja con información almacenada en memoria mediante listas internas, cumpliendo con la consigna de funcionar sin internet y sin servicios externos.

---

## Objetivo general

Desarrollar una aplicación móvil avanzada en Flutter para simular el control administrativo de camas, salas y pacientes dentro de un hospital o centro de salud, aplicando navegación entre pantallas, manejo de estados, formularios, filtros, reportes, historial y estadísticas.

---

## Objetivos específicos

* Administrar salas hospitalarias.
* Agregar y eliminar camas dentro de cada sala.
* Asignar pacientes a camas disponibles.
* Registrar información médica básica del paciente.
* Controlar los estados de las camas.
* Liberar camas ocupadas y enviarlas a limpieza.
* Habilitar camas luego de limpieza.
* Buscar camas por paciente, CI o número de cama.
* Filtrar información por sala, estado y prioridad.
* Consultar historial general de ocupación.
* Visualizar indicadores principales del sistema.
* Mostrar estadísticas de ocupación por sala.
* Generar reportes administrativos.
* Mantener funcionamiento local sin internet ni base de datos externa.

---

## Tecnologías utilizadas

| Tecnología        | Uso                                    |
| ----------------- | -------------------------------------- |
| Flutter           | Desarrollo de la aplicación móvil      |
| Dart              | Lenguaje de programación               |
| Material Design   | Widgets visuales principales           |
| Cupertino         | Componentes con estilo iOS             |
| PDF               | Generación de reportes                 |
| Printing          | Vista e impresión de reportes          |
| Listas en memoria | Almacenamiento local temporal de datos |

---

## Funciones principales

### 1. Gestión de salas

La aplicación permite crear salas hospitalarias con nombre y descripción o área. Cada sala contiene una lista de camas asociadas.

Funciones disponibles:

* Crear nueva sala.
* Ver salas registradas.
* Desplegar camas de una sala.
* Eliminar sala si no contiene camas ocupadas.
* Mostrar porcentaje de ocupación por sala.

---

### 2. Gestión de camas

Cada cama pertenece a una sala y puede cambiar de estado según su situación.

Estados disponibles:

| Estado        | Descripción                                  |
| ------------- | -------------------------------------------- |
| Disponible    | La cama puede recibir un paciente            |
| Ocupada       | La cama tiene un paciente asignado           |
| Limpieza      | La cama fue liberada y requiere limpieza     |
| Mantenimiento | La cama no puede ser utilizada temporalmente |
| Reservada     | La cama está apartada para uso posterior     |

Funciones disponibles:

* Agregar cama.
* Eliminar cama si no está ocupada.
* Asignar paciente.
* Liberar cama.
* Reservar cama.
* Enviar cama a mantenimiento.
* Habilitar cama en limpieza.
* Consultar historial individual.

---

### 3. Asignación de pacientes

Cuando una cama está disponible, se puede asignar un paciente mediante un formulario.

Datos registrados:

| Dato                  | Descripción                     |
| --------------------- | ------------------------------- |
| Nombre del paciente   | Nombre completo del paciente    |
| CI                    | Documento de identidad          |
| Edad                  | Edad del paciente               |
| Motivo de internación | Razón de la atención            |
| Área médica           | Área o especialidad asignada    |
| Prioridad             | Baja, media, alta o crítica     |
| Médico responsable    | Profesional asignado            |
| Fecha de inicio       | Fecha y hora de ingreso         |
| Fecha de fin          | Fecha y hora estimada de salida |
| Observaciones         | Información adicional           |

Al asignar un paciente, la cama cambia automáticamente a estado **ocupada**.

---

### 4. Búsqueda y filtros

La pantalla de control permite buscar y filtrar información de forma rápida.

Opciones de búsqueda:

* Nombre del paciente.
* CI del paciente.
* Número de cama.

Filtros disponibles:

* Sala.
* Estado de cama.
* Prioridad del paciente.

Cuando se realiza una búsqueda, la aplicación muestra únicamente la cama que coincide con los datos ingresados y abre automáticamente la sala correspondiente.

---

### 5. Reportes

La pantalla de reportes permite consultar información administrativa del sistema.

Incluye:

* Resumen de ocupación.
* Total de camas.
* Camas ocupadas.
* Camas disponibles.
* Información por sala.
* Generación de reporte administrativo en PDF.

---

### 6. Historial

La pantalla de historial muestra los registros de ocupación de camas.

Permite consultar:

* Pacientes activos.
* Pacientes dados de alta.
* Sala utilizada.
* Número de cama.
* CI.
* Edad.
* Prioridad.
* Motivo de internación.
* Médico responsable.
* Fecha de inicio.
* Fecha de fin.
* Fecha de alta.
* Observaciones.

También permite buscar por paciente, CI, sala o cama.

---

### 7. Estadísticas

La pantalla de estadísticas muestra indicadores principales del sistema.

Incluye:

* Total de camas.
* Camas ocupadas.
* Camas disponibles.
* Pacientes activos.
* Total de registros históricos.
* Distribución por prioridad.
* Ocupación por sala.
* Barras de progreso visuales.

---

### 8. Acerca

La pantalla Acerca muestra información del proyecto, grupo, integrantes, materia, área asignada y descripción general de la aplicación.

---

## Pantallas de la aplicación

La aplicación avanzada cuenta con las siguientes pantallas principales:

| Pantalla     | Descripción                                  |
| ------------ | -------------------------------------------- |
| Inicio       | Presentación general e indicadores iniciales |
| Control      | Administración de salas, camas y pacientes   |
| Reportes     | Reporte administrativo y generación de PDF   |
| Historial    | Registros de ocupación y altas               |
| Estadísticas | Indicadores y ocupación por sala             |
| Acerca       | Información del proyecto y grupo             |

---

## Navegación

La aplicación utiliza una barra de navegación inferior personalizada con estilo liquid glass.

Opciones de navegación:

* Inicio
* Control
* Reportes
* Historial
* Stats
* Acerca

La navegación se encuentra implementada en:

```text
lib/screens/main_navigation.dart
```

---

## Estructura del proyecto

```text
lib/
├── main.dart
├── models/
│   ├── cama.dart
│   └── sala.dart
├── screens/
│   ├── main_navigation.dart
│   ├── home_screen.dart
│   ├── control_screen.dart
│   ├── reportes_screen.dart
│   ├── historial_screen.dart
│   ├── estadisticas_screen.dart
│   └── about_screen.dart
├── widgets/
│   ├── app_colors.dart
│   ├── glass_card.dart
│   ├── metric_card.dart
│   └── liquid_background.dart
├── data/
│   └── hospital_data.dart
└── services/
    ├── hospital_service.dart
    └── pdf_service.dart
```

---

## Descripción de carpetas

### lib/models/

Contiene las clases principales del sistema.

* `cama.dart`: define los estados de cama, prioridad de paciente, registro de ocupación y modelo de cama.
* `sala.dart`: define el modelo de sala hospitalaria y métodos para contar camas por estado.

### lib/screens/

Contiene las pantallas principales de la aplicación.

* `main_navigation.dart`: navegación inferior principal.
* `home_screen.dart`: pantalla de inicio.
* `control_screen.dart`: control de salas, camas y pacientes.
* `reportes_screen.dart`: reportes administrativos.
* `historial_screen.dart`: historial general de pacientes.
* `estadisticas_screen.dart`: indicadores y ocupación por sala.
* `about_screen.dart`: información del proyecto.

### lib/widgets/

Contiene componentes reutilizables de diseño.

* `app_colors.dart`: paleta de colores del sistema.
* `glass_card.dart`: tarjetas con estilo glass.
* `metric_card.dart`: tarjetas de indicadores.
* `liquid_background.dart`: fondo visual tipo liquid glass.

### lib/data/

Contiene datos locales iniciales o de prueba.

### lib/services/

Contiene la lógica de negocio.

* `hospital_service.dart`: administra salas, camas, estados, pacientes e indicadores.
* `pdf_service.dart`: genera reportes en PDF.

---

## Entorno de desarrollo

El proyecto fue desarrollado y probado en el siguiente entorno:

| Elemento              | Descripción              |
| --------------------- | ------------------------ |
| Sistema operativo     | Windows                  |
| Editor                | Visual Studio Code       |
| Framework             | Flutter                  |
| Lenguaje              | Dart                     |
| Tipo de app           | Aplicación móvil Android |
| Modo de datos         | Local en memoria         |
| Internet              | No requerido             |
| Base de datos externa | No utilizada             |

---

## Dependencias principales

El archivo `pubspec.yaml` utiliza dependencias como:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  pdf: ^3.11.3
  printing: ^5.14.2
```

Las versiones exactas pueden variar según el entorno local.

---

## Requisitos para ejecutar

Antes de ejecutar el proyecto se debe tener instalado:

* Flutter SDK.
* Dart SDK.
* Android Studio o emulador Android.
* Visual Studio Code.
* Extensiones de Flutter y Dart en VS Code.
* Un dispositivo Android físico o emulador.
* Modo desarrollador activado en Windows si Flutter lo solicita.

---

## Activar modo desarrollador en Windows

Si aparece el mensaje:

```text
Building with plugins requires symlink support.
Please enable Developer Mode in your system settings.
```

Ejecutar en PowerShell:

```powershell
start ms-settings:developers
```

Luego activar:

```text
Modo de desarrollador / Developer Mode
```

Después volver a la terminal y continuar con los comandos de Flutter.

---

## Instalación y ejecución

### 1. Entrar a la carpeta del proyecto

```powershell
cd C:\Users\DIAZ\Documents\FlutterProjects\grupo_pochos_rojos_avanzado
```

### 2. Limpiar archivos generados

```powershell
flutter clean
```

### 3. Descargar dependencias

```powershell
flutter pub get
```

### 4. Analizar el proyecto

```powershell
flutter analyze
```

Resultado esperado:

```text
No issues found!
```

### 5. Ejecutar la aplicación

```powershell
flutter run
```

---

## Construcción de APK

Para generar una APK liviana en modo release:

```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

La APK generada se encuentra en:

```text
build\app\outputs\flutter-apk\
```

Para celulares Android actuales normalmente se utiliza:

```text
app-arm64-v8a-release.apk
```

---

## Comandos principales

```powershell
flutter clean
flutter pub get
flutter analyze
flutter run
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

---

## Funcionamiento sin internet

La aplicación no necesita conexión a internet. Toda la información se administra localmente mediante listas internas en memoria.

Esto significa que:

* No usa Firebase.
* No usa API externa.
* No usa base de datos remota.
* No requiere servidor.
* No requiere conexión Wi-Fi para funcionar.

---

## Validaciones implementadas

La aplicación incluye validaciones para evitar errores de uso:

* No permite asignar paciente a una cama no disponible.
* No permite eliminar una cama ocupada.
* No permite eliminar una sala con camas ocupadas.
* No permite reservar camas que no estén disponibles.
* No permite pasar a mantenimiento una cama ocupada sin liberarla.
* Valida campos obligatorios al asignar paciente.
* Valida que la edad sea un número correcto.
* Valida que la fecha de fin no sea anterior a la fecha de inicio.

---

## Diseño visual

La interfaz utiliza un estilo moderno inspirado en liquid glass.

Características visuales:

* Fondo degradado suave.
* Tarjetas translúcidas.
* Bordes redondeados.
* Iconografía hospitalaria.
* Colores por estado.
* Barras de progreso.
* Navegación inferior personalizada.
* Diseño adaptable para pantallas pequeñas.
* Animaciones suaves en cambios de pantalla y despliegue de salas.

---

## Colores utilizados

| Color   | Uso                                       |
| ------- | ----------------------------------------- |
| Vino    | Color principal del sistema               |
| Verde   | Camas disponibles y acciones correctas    |
| Rojo    | Camas ocupadas, alertas o eliminaciones   |
| Azul    | Reportes, filtros y acciones informativas |
| Naranja | Limpieza                                  |
| Gris    | Mantenimiento                             |

---

## Flujo general de uso

```text
Inicio
  ↓
Control
  ↓
Crear sala
  ↓
Agregar camas
  ↓
Asignar paciente
  ↓
Cama ocupada
  ↓
Liberar cama
  ↓
Cama en limpieza
  ↓
Habilitar cama
  ↓
Cama disponible
```

Además, el usuario puede consultar:

```text
Reportes
Historial
Estadísticas
Acerca
```

---

## Lógica de estados de cama

```text
Disponible → Ocupada
Ocupada → Limpieza
Limpieza → Disponible
Disponible → Reservada
Disponible → Mantenimiento
Mantenimiento → Disponible
Reservada → Disponible
```

---

## Capturas sugeridas para el informe

Insertar capturas de:

* Pantalla de inicio.
* Barra de navegación inferior.
* Pantalla de control.
* Creación de sala.
* Sala desplegada.
* Agregar cama.
* Asignar paciente.
* Búsqueda por paciente o CI.
* Cambio de estado de cama.
* Pantalla de reportes.
* Pantalla de historial.
* Pantalla de estadísticas.
* Pantalla Acerca.
* Estructura de carpetas `lib/`.
* Código principal o widgets utilizados.

---

## Estado actual del proyecto

El proyecto fue analizado correctamente con:

```powershell
flutter analyze
```

Resultado obtenido:

```text
No issues found!
```

Esto indica que el código no presenta errores de análisis estático.

---

## Observaciones importantes

* El mensaje de paquetes con versiones nuevas no representa un error.
* El proyecto puede compilar aunque Flutter indique que existen versiones más recientes de algunas dependencias.
* Para compilar con plugins en Windows es necesario activar el Modo desarrollador.
* La carpeta `build/` no debe subirse ni incluirse como código fuente.
* Para entrega se recomienda incluir `lib/`, `pubspec.yaml`, `README.md` y capturas.

---

## Carpetas que no se recomienda incluir en la entrega comprimida

```text
build/
.dart_tool/
.gradle/
.idea/
android/
ios/
web/
windows/
linux/
macos/
```

Estas carpetas pueden regenerarse o no son necesarias si solo se solicita el código fuente principal del proyecto Flutter.

---

## Conclusión

MAS-IPSP Camas cumple con el objetivo de una aplicación avanzada para el área de Hospitales y Centros de Salud. La app permite simular un control hospitalario completo mediante salas, camas, pacientes, estados, filtros, historial, reportes y estadísticas.

El proyecto demuestra el uso de Flutter y Dart para construir interfaces móviles organizadas, funcionales y visualmente atractivas, aplicando manejo de estado, navegación, formularios, validaciones, listas en memoria y generación de reportes. Además, cumple con el requisito de funcionar sin conexión a internet y sin base de datos externa.
