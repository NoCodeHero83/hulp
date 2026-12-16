import 'package:flutter_test/flutter_test.dart';
import 'package:talento_hulp/flutter_flow/custom_functions.dart' as functions;

void main() {
  test('permite fechas y números de solicitudes sin datos de contacto', () {
    for (final texto in [
      'Nos vemos el 14-12-2026',
      'La visita es el 2026-12-14 a las 10:30',
      'El 14/12/2026 y el 15.12.2026',
      'Ticket 1294, precio 20000',
      'Cantidad 1.5 y total 3000',
    ]) {
      expect(functions.verifyUrlPhoneEmail(texto), isFalse, reason: texto);
    }
  });

  test('bloquea teléfonos, correos y enlaces, incluso junto a una fecha', () {
    for (final texto in [
      'Mi celular es 3001234567',
      'Llámame al +57 300 123 4567',
      'Teléfono: 601 234 5678',
      'Tel: 234 5678',
      'Escríbeme al +1 (212) 555-1234',
      'Correo nombre@ejemplo.com',
      'Visita https://ejemplo.com',
      'Nos vemos el 14-12-2026, mi celular es 3001234567',
      'Nos vemos el 2026-12-14, correo nombre@ejemplo.com',
    ]) {
      expect(functions.verifyUrlPhoneEmail(texto), isTrue, reason: texto);
    }
  });
}
