import '../models/cama.dart';
import '../models/sala.dart';

class HospitalData {
  static List<Sala> salasIniciales() {
    return [
      Sala(
        nombre: 'Emergencias',
        area: 'Atencion inmediata',
        camas: List.generate(6, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Medicina Interna',
        area: 'Hospitalizacion general',
        camas: List.generate(6, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Pediatria',
        area: 'Atencion infantil',
        camas: List.generate(5, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Maternidad',
        area: 'Atencion materna',
        camas: List.generate(4, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Cirugia',
        area: 'Pre y post operatorio',
        camas: List.generate(5, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Terapia Intensiva',
        area: 'Cuidados criticos',
        camas: List.generate(4, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Observacion',
        area: 'Control y seguimiento',
        camas: List.generate(5, (index) => Cama(numero: index + 1)),
      ),
      Sala(
        nombre: 'Traumatologia',
        area: 'Lesiones y recuperacion',
        camas: List.generate(4, (index) => Cama(numero: index + 1)),
      ),
    ];
  }
}