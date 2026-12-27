import '/flutter_flow/tipo_documento.dart';

/// El documento sigue siendo opcional en el alta de clientes.
/// Si se ingresa, se valida con las mismas reglas que el registro de talentos.
String? validarNumeroDocumentoUsuario(String? tipo, String? valor) {
  if (valor == null || valor.isEmpty) return null;

  final tipoNormalizado = normalizarTipoDocumento(tipo);
  if (tipoNormalizado == null || tipoNormalizado.isEmpty) {
    return 'Selecciona un tipo de documento.';
  }

  switch (tipoNormalizado) {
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
    default:
      return valor.length > 25 ? '25 caracteres maximos' : null;
  }
}

String? validarTelefonoUsuario(String? valor) {
  if (valor == null || valor.isEmpty) {
    return 'El teléfono es obligatorio.';
  }
  if (!RegExp(r'^[0-9]{10}$').hasMatch(valor)) {
    return 'Escribe un teléfono de 10 dígitos.';
  }
  return null;
}
