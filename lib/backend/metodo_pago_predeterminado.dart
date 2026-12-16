import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';

class MetodoPagoPredeterminado {
  const MetodoPagoPredeterminado({required this.id, required this.tipo});

  final String id;
  final String tipo;

  static Future<MetodoPagoPredeterminado?> consultar() async {
    if (currentUserUid.isEmpty) return null;
    final fila = await SupaFlow.client
        .rpc('metodo_pago_predeterminado_v1', params: const {}, get: true)
        .maybeSingle();
    if (fila == null) return null;
    return MetodoPagoPredeterminado(
      id: fila['id'] as String,
      tipo: fila['tipo'] as String,
    );
  }

  static Future<void> establecer(
      {required String id, required String tipo}) async {
    await SupaFlow.client
        .rpc<Object?>('establecer_metodo_pago_predeterminado', params: {
      'p_id': id,
      'p_tipo': tipo,
    });
  }
}
