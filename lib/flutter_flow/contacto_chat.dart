/// Detecta datos de contacto en el chat sin confundir fechas con teléfonos.
bool contieneDatosContacto(String input) {
  var texto = input.trim();
  final fechaIso = RegExp(r'(?<!\d)(\d{4})([/.-])(\d{1,2})\2(\d{1,2})(?!\d)');
  final fechaDiaMes =
      RegExp(r'(?<!\d)(\d{1,2})([/.-])(\d{1,2})\2(\d{4}|\d{2})(?!\d)');

  bool fechaValida(int anio, int mes, int dia) {
    if (anio < 100 || mes < 1 || mes > 12 || dia < 1 || dia > 31) {
      return false;
    }
    final fecha = DateTime(anio, mes, dia);
    return fecha.year == anio && fecha.month == mes && fecha.day == dia;
  }

  // El separador impide unir números que estén a ambos lados de una fecha.
  texto = texto.replaceAllMapped(fechaIso, (m) {
    return fechaValida(int.parse(m[1]!), int.parse(m[3]!), int.parse(m[4]!))
        ? '|'
        : m[0]!;
  });
  texto = texto.replaceAllMapped(fechaDiaMes, (m) {
    final anio = int.parse(m[4]!);
    return fechaValida(m[4]!.length == 2 ? 2000 + anio : anio,
            int.parse(m[3]!), int.parse(m[1]!))
        ? '|'
        : m[0]!;
  });

  final email = RegExp(r'\b[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}\b');
  final web = RegExp(
    r'\b(?:https?://)?(?:[a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}\b',
    caseSensitive: false,
  );
  const separador = r'[\s().-]*';
  final telefonoColombia = RegExp(
    r'(?<!\d)(?:\+?57' + separador + r')?\(?(?:3(?:' +
        separador + r'\d){9}|60[1-8](?:' + separador + r'\d){7})(?!\d)',
  );
  final internacional = RegExp(
    r'\+(?:[1-9])(?:' + separador + r'\d){7,14}(?!\d)',
  );
  final telefonoLocalConEtiqueta = RegExp(
    r'\b(?:tel[eé]fono|celular|tel|cel)\s*[:#.]?\s*\(?\d(?:' +
        separador + r'\d){6,9}(?!\d)',
    caseSensitive: false,
  );
  return email.hasMatch(texto) ||
      web.hasMatch(texto) ||
      telefonoColombia.hasMatch(texto) ||
      internacional.hasMatch(texto) ||
      telefonoLocalConEtiqueta.hasMatch(texto);
}
