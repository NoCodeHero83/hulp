import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:talento_hulp/registro/hoja_vida_registro.dart';
import 'package:talento_hulp/registro/registro_proveedor_datos.dart';

HojaVidaRegistro foto() => HojaVidaRegistro(
      nombre: 'documento.png',
      bytes: Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
    );

void main() {
  test('la cédula exige ambas caras y un contacto distinto al propio', () {
    final datos = RegistroProveedorDatos()
      ..nacimiento = DateTime(1990, 1, 1)
      ..expedicion = DateTime(2010, 1, 1)
      ..frente = foto()
      ..contacto = 'Contacto de prueba'
      ..parentesco = 'Otro'
      ..telefono = '+57 300 000 0000';

    expect(datos.validarIdentidad('Cédula de ciudadanía', '3000000000'),
        contains('frente y el reverso'));
    datos.reverso = foto();
    expect(datos.validarIdentidad('Cédula de ciudadanía', '3000000000'),
        contains('distinto'));
    datos.telefono = '3000000001';
    expect(
        datos.validarIdentidad('Cédula de ciudadanía', '3000000000'), isNull);
  });

  test(
      'la cuenta de un tercero requiere identificación, relación y consentimientos',
      () {
    final datos = RegistroProveedorDatos()
      ..cuentaPropia = false
      ..certificado = foto();

    expect(datos.validarBanco(), contains('cédula del titular'));
    datos
      ..cedulaTitular = foto()
      ..relacionTitular = 'Familiar'
      ..autorizaDatos = true;
    expect(datos.validarBanco(), contains('autorizaciones'));
    datos.autorizaAntecedentes = true;
    expect(datos.validarBanco(), isNull);
    expect(datos.datos('Pasaporte')['relacion_titular'], 'Familiar');
    datos.cuentaPropia = true;
    expect(datos.datos('Pasaporte')['relacion_titular'], isNull);
  });
}
