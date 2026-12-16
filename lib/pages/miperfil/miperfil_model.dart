import '/backend/supabase/supabase.dart';
import '/components/men_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'miperfil_widget.dart' show MiperfilWidget;
import 'package:flutter/material.dart';

class MiperfilModel extends FlutterFlowModel<MiperfilWidget> {
  Future<List<UsuariosRow>>? containerSupabaseFuture;

  late MenModel menModel;

  @override
  void initState(BuildContext context) {
    menModel = createModel(context, () => MenModel());
  }

  @override
  void dispose() {
    menModel.dispose();
  }
}
