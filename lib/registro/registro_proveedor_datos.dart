import 'package:uuid/uuid.dart';

import '/backend/supabase/supabase.dart';
import '/flutter_flow/tipo_documento.dart';
import 'hoja_vida_registro.dart';

const bucketRegistroProveedor = 'registro-proveedores';
const versionAutorizacionesRegistro = '1';
const parentescosEmergencia = [
  'Madre / padre',
  'Pareja',
  'Hermana / hermano',
  'Hija / hijo',
  'Otro familiar',
  'Amistad',
  'Otro',
];

String tipoDocumentoInicialRegistro(String? tipo) {
  final guardado = normalizarTipoDocumento(tipo);
  return guardado == null || guardado.isEmpty
      ? 'Cédula de ciudadanía'
      : guardado;
}

bool requiereCedulaRegistro(String? tipo) {
  final normalizado = normalizarTipoDocumento(tipo);
  return normalizado == 'Cédula de ciudadanía' ||
      normalizado == 'Cédula de extranjería';
}

bool numeroDocumentoRegistroAlfanumerico(String? tipo) =>
    normalizarTipoDocumento(tipo) == 'Pasaporte';

String? validarNumeroDocumentoRegistro(String? tipo, String? valor) {
  if (valor == null || valor.isEmpty) {
    return 'El nro de documento es obligatorio';
  }

  switch (normalizarTipoDocumento(tipo)) {
    case 'Cédula de ciudadanía':
    case 'Cédula de extranjería':
      if (!RegExp(r'^\d+$').hasMatch(valor)) {
        return 'El documento solo debe contener dígitos.';
      }
      if (valor.length < 6 || valor.length > 10) {
        return 'El documento debe tener entre 6 y 10 dígitos.';
      }
      return null;
    case 'Pasaporte':
      if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(valor)) {
        return 'El pasaporte solo debe contener letras y dígitos.';
      }
      if (valor.length < 5 || valor.length > 20) {
        return 'El pasaporte debe tener entre 5 y 20 caracteres.';
      }
      return null;
    case 'NIT':
      if (!RegExp(r'^\d+$').hasMatch(valor)) {
        return 'El NIT solo debe contener dígitos.';
      }
      if (valor.length != 9 && valor.length != 10) {
        return 'El NIT debe tener 9 dígitos, o 10 si incluyes el dígito de verificación.';
      }
      return null;
    case 'PPT':
      if (!RegExp(r'^\d+$').hasMatch(valor)) {
        return 'El PPT solo debe contener dígitos.';
      }
      if (valor.length > 8) {
        return 'El PPT debe tener entre 1 y 8 dígitos.';
      }
      return null;
    default:
      return valor.length > 25 ? '25 caracteres maximos' : null;
  }
}

String normalizarNumeroDocumentoRegistro(String? tipo, String valor) {
  final limpio = valor.trim();
  return normalizarTipoDocumento(tipo) == 'Pasaporte'
      ? limpio.toUpperCase()
      : limpio;
}

String normalizarTelefonoEmergencia(String telefono) {
  final digitos = telefono.replaceAll(RegExp(r'\D'), '');
  return digitos.length == 12 && digitos.startsWith('57')
      ? digitos.substring(2)
      : digitos;
}

String? validarTelefonoContactoRegistro(
  String? telefono,
  String? telefonoPropio, {
  required String etiqueta,
}) {
  final normalizado = normalizarTelefonoEmergencia(telefono ?? '');
  if (normalizado.length < 7 || normalizado.length > 15) {
    return 'Escribe un teléfono $etiqueta válido.';
  }
  if (telefonoPropio != null &&
      telefonoPropio.isNotEmpty &&
      normalizado == normalizarTelefonoEmergencia(telefonoPropio)) {
    return 'El teléfono $etiqueta debe ser distinto al tuyo.';
  }
  return null;
}

String? validarAnosExperienciaRegistro(String? valor) {
  final limpio = valor?.trim() ?? '';
  if (limpio.isEmpty) {
    return 'Los años de experiencia son obligatorios.';
  }
  if (!RegExp(r'^\d+$').hasMatch(limpio)) {
    return 'Escribe los años usando solo números enteros.';
  }
  if (limpio.length > 2 || int.parse(limpio) > 99) {
    return 'Los años de experiencia deben estar entre 0 y 99.';
  }
  return null;
}

String? validarCampoObligatorioRegistro(String? valor, String campo) =>
    valor == null || valor.trim().isEmpty ? 'Completa $campo.' : null;

String? fechaRegistro(DateTime? fecha) {
  if (fecha == null) return null;
  return '${fecha.year.toString().padLeft(4, '0')}-'
      '${fecha.month.toString().padLeft(2, '0')}-'
      '${fecha.day.toString().padLeft(2, '0')}';
}

class RegistroProveedorDatos {
  final envio = const Uuid().v4();
  DateTime? expedicion;
  DateTime? nacimiento;
  HojaVidaRegistro? frente;
  HojaVidaRegistro? reverso;
  String contacto = '';
  String? parentesco;
  String telefono = '';
  bool? cuentaPropia;
  HojaVidaRegistro? certificado;
  HojaVidaRegistro? cedulaTitular;
  String relacionTitular = '';
  String eps = '';
  String arl = '';
  String pension = '';
  bool autorizaDatos = false;
  bool autorizaAntecedentes = false;

  String? validarIdentidad(String? tipo, String telefonoPropio) {
    final ahora = DateTime.now().toUtc().subtract(const Duration(hours: 5));
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final anioMinimo = hoy.year - 18;
    final ultimoDia = DateTime(anioMinimo, hoy.month + 1, 0).day;
    final edadMinima =
        DateTime(anioMinimo, hoy.month, hoy.day.clamp(1, ultimoDia));
    if (nacimiento == null || nacimiento!.isAfter(edadMinima)) {
      return 'Selecciona una fecha de nacimiento válida. Debes tener 18 años cumplidos.';
    }
    if (requiereCedulaRegistro(tipo)) {
      if (expedicion == null ||
          expedicion!.isAfter(hoy) ||
          expedicion!.isBefore(nacimiento!)) {
        return 'Selecciona una fecha de expedición válida.';
      }
      if (frente == null || reverso == null) {
        return 'Adjunta el frente y el reverso de la cédula.';
      }
    }
    if (contacto.trim().isEmpty || parentesco == null) {
      return 'Completa el nombre y el parentesco del contacto de emergencia.';
    }
    final errorTelefono = validarTelefonoContactoRegistro(
      telefono,
      telefonoPropio,
      etiqueta: 'de emergencia',
    );
    if (errorTelefono != null) return errorTelefono;
    return null;
  }

  String? validarBanco() {
    if (certificado == null) return 'Adjunta el certificado bancario.';
    if (cuentaPropia == null) return 'Indica si la cuenta está a tu nombre.';
    if (cuentaPropia == false &&
        (cedulaTitular == null || relacionTitular.trim().isEmpty)) {
      return 'Adjunta la cédula del titular y escribe su relación contigo.';
    }
    if (!autorizaDatos || !autorizaAntecedentes) {
      return 'Marca las dos autorizaciones para continuar.';
    }
    return null;
  }

  Map<String, Object?> datos(String? tipo) => {
        'nacimiento': fechaRegistro(nacimiento),
        'expedicion':
            requiereCedulaRegistro(tipo) ? fechaRegistro(expedicion) : null,
        'emergencia_nombre': contacto.trim(),
        'emergencia_parentesco': parentesco,
        'emergencia_telefono': normalizarTelefonoEmergencia(telefono),
        'cuenta_propia': cuentaPropia,
        'relacion_titular':
            cuentaPropia == false ? relacionTitular.trim() : null,
        'eps': eps.trim(),
        'arl': arl.trim(),
        'pension': pension.trim(),
        'autoriza_datos': autorizaDatos,
        'autoriza_antecedentes': autorizaAntecedentes,
        'version_textos': versionAutorizacionesRegistro,
      };

  Future<Map<String, String>> subirDocumentos(
    SupabaseClient client,
    String titular,
    String? tipo,
  ) async {
    final archivos = {
      if (requiereCedulaRegistro(tipo)) 'cedula_frente': frente!,
      if (requiereCedulaRegistro(tipo)) 'cedula_reverso': reverso!,
      'certificado_bancario': certificado!,
      if (cuentaPropia == false) 'cedula_titular': cedulaTitular!,
    };
    final rutas = <String, String>{};
    for (final entry in archivos.entries) {
      final archivo = entry.value;
      final ruta = '$titular/$envio/${entry.key}.${archivo.extension}';
      await client.storage.from(bucketRegistroProveedor).uploadBinary(
            ruta,
            archivo.bytes,
            fileOptions: FileOptions(contentType: archivo.mime, upsert: true),
          );
      rutas[entry.key] = ruta;
    }
    return rutas;
  }
}
