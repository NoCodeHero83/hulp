import 'dart:typed_data';

import 'package:mime/mime.dart';

import '/backend/supabase/supabase.dart';
import '/flutter_flow/upload_data.dart';

class HojaVidaRegistro {
  HojaVidaRegistro({
    required this.nombre,
    required this.bytes,
  }) : mime = lookupMimeType('', headerBytes: bytes) {
    if (bytes.isEmpty || bytes.length > limiteBytes) {
      throw const FormatException(
          'El archivo debe pesar entre 1 byte y 10 MB.');
    }
    final extensionOriginal = nombre.split('.').last.toLowerCase();
    if (_tipos[extensionOriginal] != mime || mime == null) {
      throw const FormatException(
          'Selecciona un PDF o una foto JPG, PNG o WebP.');
    }
  }

  static const limiteBytes = 10 * 1024 * 1024;
  static const bucket = 'hojas-de-vida';
  static const _tipos = {
    'pdf': 'application/pdf',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  final String nombre;
  final Uint8List bytes;
  final String? mime;

  String get extension {
    final valor = nombre.split('.').last.toLowerCase();
    return valor == 'jpeg' ? 'jpg' : valor;
  }

  static Future<HojaVidaRegistro?> seleccionar(
      {bool soloImagen = false}) async {
    final archivo = await selectFile(
      allowedExtensions:
          _tipos.keys.where((tipo) => !soloImagen || tipo != 'pdf').toList(),
    );
    if (archivo == null) return null;
    return HojaVidaRegistro(
      nombre: archivo.originalFilename,
      bytes: archivo.bytes,
    );
  }

  String rutaPara(String uid) {
    return '$uid/hoja-de-vida.$extension';
  }

  Future<String> subir(SupabaseClient client, String uid) async {
    final ruta = rutaPara(uid);
    final registrada = await client
        .from('hojas_vida_proveedor')
        .select('ruta')
        .eq('proveedor_id', uid)
        .maybeSingle();
    if (registrada != null) {
      // Si se perdió la respuesta del alta, el documento ya quedó guardado.
      return registrada['ruta'] as String;
    }
    await client.storage.from(bucket).uploadBinary(
          ruta,
          bytes,
          fileOptions: FileOptions(contentType: mime, upsert: true),
        );
    return ruta;
  }
}
