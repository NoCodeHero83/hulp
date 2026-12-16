import 'package:flutter/material.dart';

import '/flutter_flow/flutter_flow_util.dart';
import 'busquedas_widget.dart' show BusquedasWidget;

class BusquedasModel extends FlutterFlowModel<BusquedasWidget> {
  late final TextEditingController textController;

  @override
  void initState(BuildContext context) {
    textController = TextEditingController();
  }

  @override
  void dispose() {
    textController.dispose();
  }
}
