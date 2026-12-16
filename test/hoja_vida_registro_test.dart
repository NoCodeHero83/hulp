import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:talento_hulp/registro/hoja_vida_registro.dart';

void main() {
  test('admite un PDF y conserva una ruta estable para reintentar', () {
    final cv = HojaVidaRegistro(
      nombre: 'Perfil.PDF',
      bytes: Uint8List.fromList(ascii.encode('%PDF-1.7\n')),
    );
    expect(cv.mime, 'application/pdf');
    expect(cv.rutaPara('titular'), 'titular/hoja-de-vida.pdf');
  });

  test('admite una foto JPEG y normaliza su extensión', () {
    final cv = HojaVidaRegistro(
      nombre: 'Perfil.jpeg',
      bytes: Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0, 0x00]),
    );
    expect(cv.mime, 'image/jpeg');
    expect(cv.rutaPara('titular'), 'titular/hoja-de-vida.jpg');
  });

  test('rechaza archivos vacíos, grandes y con extensión cambiada', () {
    for (final bytes in [
      Uint8List(0),
      Uint8List(HojaVidaRegistro.limiteBytes + 1),
      Uint8List.fromList(ascii.encode('sin cabecera PDF')),
    ]) {
      expect(
        () => HojaVidaRegistro(nombre: 'Perfil.pdf', bytes: bytes),
        throwsFormatException,
      );
    }
  });
}
