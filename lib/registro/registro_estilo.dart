import 'package:flutter/material.dart';

import '/flutter_flow/flutter_flow_theme.dart';

/// Etiqueta visible y asociada semánticamente a un campo existente.
class EtiquetaCampoRegistro extends StatelessWidget {
  const EtiquetaCampoRegistro({
    super.key,
    required this.etiqueta,
    required this.child,
  });

  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child:
                Text(etiqueta, style: FlutterFlowTheme.of(context).labelMedium),
          ),
          const SizedBox(height: 6),
          Semantics(label: etiqueta, child: child),
        ],
      );
}
