import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/cama.dart';
import '../widgets/app_colors.dart';
import 'hospital_service.dart';

class PdfService {
  static String fecha(DateTime valor) {
    final d = valor.day.toString().padLeft(2, '0');
    final m = valor.month.toString().padLeft(2, '0');
    final y = valor.year.toString();
    final h = valor.hour.toString().padLeft(2, '0');
    final min = valor.minute.toString().padLeft(2, '0');

    return '$d/$m/$y $h:$min';
  }

  static String soloFecha(DateTime valor) {
    final d = valor.day.toString().padLeft(2, '0');
    final m = valor.month.toString().padLeft(2, '0');
    final y = valor.year.toString();

    return '$d/$m/$y';
  }

  static Future<void> generarReporteAdministrativo({
    required HospitalService service,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required String filtroSala,
    required PrioridadPaciente? filtroPrioridad,
  }) async {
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

    final registrosFiltrados = service.historialGeneral.where((registro) {
      final cruzaRango = !registro.fechaInicio.isAfter(fin) &&
          !registro.fechaFin.isBefore(inicio);

      final coincideSala =
          filtroSala == 'Todas' || registro.salaNombre == filtroSala;

      final coincidePrioridad =
          filtroPrioridad == null || registro.prioridad == filtroPrioridad;

      return cruzaRango && coincideSala && coincidePrioridad;
    }).toList();

    registrosFiltrados.sort(
          (a, b) => b.fechaInicio.compareTo(a.fechaInicio),
    );

    final pdf = pw.Document();

    final colorPrincipal = PdfColor.fromInt(AppColors.vino.toARGB32());
    final colorOscuro = PdfColor.fromInt(AppColors.vinoOscuro.toARGB32());
    final colorFondo = PdfColor.fromHex('#F3F7F8');
    final colorBorde = PdfColor.fromHex('#D1D5DB');

    final mayor = service.salaConMayorOcupacion();
    final menor = service.salaConMenorOcupacion();

    final listadoCamas = <List<String>>[];

    for (var sala in service.salas) {
      if (filtroSala != 'Todas' && sala.nombre != filtroSala) {
        continue;
      }

      for (var cama in sala.camas) {
        listadoCamas.add([
          sala.nombre,
          cama.numero.toString(),
          textoEstadoCama(cama.estado),
          cama.ocupacionActual?.pacienteNombre ?? 'Sin paciente',
          cama.ocupacionActual == null
              ? '-'
              : fecha(cama.ocupacionActual!.fechaInicio),
          cama.ocupacionActual == null
              ? '-'
              : fecha(cama.ocupacionActual!.fechaFin),
        ]);
      }
    }

    final historial = registrosFiltrados.map((registro) {
      return [
        registro.salaNombre,
        registro.camaNumero.toString(),
        registro.pacienteNombre,
        registro.ci,
        textoPrioridad(registro.prioridad),
        fecha(registro.fechaInicio),
        fecha(registro.fechaFin),
        registro.fechaAlta == null ? 'Activo' : fecha(registro.fechaAlta!),
      ];
    }).toList();

    String salaMayorMovimiento() {
      if (registrosFiltrados.isEmpty) {
        return 'Sin datos';
      }

      final mapa = <String, int>{};

      for (final registro in registrosFiltrados) {
        mapa[registro.salaNombre] = (mapa[registro.salaNombre] ?? 0) + 1;
      }

      var mayorSala = mapa.entries.first;

      for (final item in mapa.entries) {
        if (item.value > mayorSala.value) {
          mayorSala = item;
        }
      }

      return '${mayorSala.key} (${mayorSala.value} registros)';
    }

    String conclusion() {
      if (registrosFiltrados.isEmpty) {
        return 'Durante el rango seleccionado no se registraron ocupaciones con los filtros aplicados.';
      }

      return 'Durante el rango seleccionado se registraron ${registrosFiltrados.length} ocupaciones. La sala con mayor movimiento fue ${salaMayorMovimiento()}.';
    }

    pdf.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(28),
        ),
        header: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: colorPrincipal,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'MAS-IPSP Camas',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Reporte administrativo',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
        footer: (context) {
          return pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Funcionamiento local sin internet y sin base de datos externa',
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.Text(
                'Pagina ${context.pageNumber}/${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],
          );
        },
        build: (context) {
          return [
            pw.SizedBox(height: 16),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: colorOscuro,
                borderRadius: pw.BorderRadius.circular(18),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Reporte Administrativo Hospitalario',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'M.A.S.-I.P.S.P. Modulo Administrativo de Salud e Integracion de Pacientes, Salas y Procedimientos',
                    style: const pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 10,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Grupo 10 - Los Ponchos Rojos de Senkata',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(12),
                    ),
                    child: pw.Text(
                      'Rango: ${soloFecha(fechaInicio)} hasta ${soloFecha(fechaFin)} | Sala: $filtroSala | Prioridad: ${filtroPrioridad == null ? 'Todas' : textoPrioridad(filtroPrioridad)}',
                      style: pw.TextStyle(
                        color: colorPrincipal,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Row(
              children: [
                tarjetaPdf(
                  'Salas',
                  service.totalSalas.toString(),
                  colorFondo,
                  colorPrincipal,
                ),
                pw.SizedBox(width: 8),
                tarjetaPdf(
                  'Camas',
                  service.totalCamas.toString(),
                  colorFondo,
                  colorPrincipal,
                ),
                pw.SizedBox(width: 8),
                tarjetaPdf(
                  'Registros',
                  registrosFiltrados.length.toString(),
                  colorFondo,
                  colorPrincipal,
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              children: [
                tarjetaPdf(
                  'Activos',
                  registrosFiltrados
                      .where((item) => item.activo)
                      .length
                      .toString(),
                  colorFondo,
                  colorPrincipal,
                ),
                pw.SizedBox(width: 8),
                tarjetaPdf(
                  'Altas',
                  registrosFiltrados
                      .where((item) => !item.activo)
                      .length
                      .toString(),
                  colorFondo,
                  colorPrincipal,
                ),
                pw.SizedBox(width: 8),
                tarjetaPdf(
                  'Ocupacion',
                  '${(service.porcentajeOcupacionGeneral * 100).toStringAsFixed(1)}%',
                  colorFondo,
                  colorPrincipal,
                ),
              ],
            ),
            pw.SizedBox(height: 16),
            tituloPdf('Resumen administrativo', colorPrincipal),
            datosPdf(
              [
                ['Fecha de generacion', fecha(DateTime.now())],
                ['Rango inicial', soloFecha(fechaInicio)],
                ['Rango final', soloFecha(fechaFin)],
                ['Filtro de sala', filtroSala],
                [
                  'Filtro de prioridad',
                  filtroPrioridad == null
                      ? 'Todas'
                      : textoPrioridad(filtroPrioridad),
                ],
                ['Sala con mayor ocupacion actual', mayor?.nombre ?? 'Sin datos'],
                ['Sala con menor ocupacion actual', menor?.nombre ?? 'Sin datos'],
                ['Sala con mayor movimiento', salaMayorMovimiento()],
                ['Pacientes activos actuales', service.pacientesActivos.toString()],
                ['Registros en rango', registrosFiltrados.length.toString()],
              ],
              colorFondo,
              colorBorde,
            ),
            pw.SizedBox(height: 16),
            tituloPdf('Porcentaje de ocupacion por sala', colorPrincipal),
            tablaPdf(
              ['Sala', 'Camas', 'Ocupadas', 'Porcentaje'],
              service.salas.map((sala) {
                return [
                  sala.nombre,
                  sala.camas.length.toString(),
                  sala.contarEstado(EstadoCama.ocupada).toString(),
                  '${(sala.porcentajeOcupacion() * 100).toStringAsFixed(1)}%',
                ];
              }).toList(),
              colorPrincipal,
              colorBorde,
            ),
            pw.SizedBox(height: 16),
            tituloPdf('Listado actual de camas', colorPrincipal),
            tablaPdf(
              ['Sala', 'Cama', 'Estado', 'Paciente', 'Inicio', 'Fin'],
              listadoCamas,
              colorPrincipal,
              colorBorde,
            ),
            pw.SizedBox(height: 16),
            tituloPdf('Historial de ocupaciones del rango', colorPrincipal),
            if (historial.isEmpty)
              cajaVacia(
                'No existen ocupaciones en el rango seleccionado.',
                colorFondo,
              )
            else
              tablaPdf(
                [
                  'Sala',
                  'Cama',
                  'Paciente',
                  'CI',
                  'Prioridad',
                  'Inicio',
                  'Fin',
                  'Estado',
                ],
                historial,
                colorPrincipal,
                colorBorde,
              ),
            pw.SizedBox(height: 16),
            tituloPdf('Conclusion automatica', colorPrincipal),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: colorFondo,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: colorBorde),
              ),
              child: pw.Text(
                conclusion(),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'MAS_IPSP_Camas_Reporte.pdf',
    );
  }

  static pw.Widget tituloPdf(String texto, PdfColor color) {
    return pw.Text(
      texto,
      style: pw.TextStyle(
        color: color,
        fontSize: 15,
        fontWeight: pw.FontWeight.bold,
      ),
    );
  }

  static pw.Widget tarjetaPdf(
      String titulo,
      String valor,
      PdfColor fondo,
      PdfColor color,
      ) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: fondo,
          borderRadius: pw.BorderRadius.circular(12),
          border: pw.Border.all(color: color),
        ),
        child: pw.Column(
          children: [
            pw.Text(
              valor,
              style: pw.TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              titulo,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget datosPdf(
      List<List<String>> datos,
      PdfColor fondo,
      PdfColor borde,
      ) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: fondo,
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: borde),
      ),
      child: pw.Column(
        children: datos.map((item) {
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 5),
            child: pw.Row(
              children: [
                pw.SizedBox(
                  width: 140,
                  child: pw.Text(
                    item[0],
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 9.5,
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    item[1],
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  static pw.Widget tablaPdf(
      List<String> headers,
      List<List<String>> data,
      PdfColor color,
      PdfColor borde,
      ) {
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      border: pw.TableBorder.all(color: borde, width: 0.6),
      headerDecoration: pw.BoxDecoration(color: color),
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontSize: 7,
        fontWeight: pw.FontWeight.bold,
      ),
      cellStyle: const pw.TextStyle(fontSize: 6.5),
      cellPadding: const pw.EdgeInsets.all(4),
    );
  }

  static pw.Widget cajaVacia(String texto, PdfColor fondo) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: fondo,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Text(
        texto,
        style: const pw.TextStyle(fontSize: 10),
      ),
    );
  }
}