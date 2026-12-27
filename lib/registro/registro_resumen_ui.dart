import 'package:flutter/material.dart';

import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/hulp_colors.dart';

/// Superficie compartida por las secciones del resumen de registro.
class TarjetaResumenRegistro extends StatelessWidget {
  const TarjetaResumenRegistro({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: HulpColors.surface,
          border: Border.all(color: HulpColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      );
}

/// Una etiqueta y un valor que pueden ocupar varias líneas sin recortes.
class FilaResumenRegistro extends StatelessWidget {
  const FilaResumenRegistro({
    super.key,
    required this.etiqueta,
    required this.valor,
    this.separador = true,
  });

  final String etiqueta;
  final Widget valor;
  final bool separador;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: separador
            ? const Border(bottom: BorderSide(color: HulpColors.border))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text('$etiqueta:',
                style: tema.bodyMedium.copyWith(color: tema.secondaryText)),
          ),
          const SizedBox(width: 12),
          Expanded(flex: 5, child: valor),
        ],
      ),
    );
  }
}

class EncabezadoResumenRegistro extends StatelessWidget {
  const EncabezadoResumenRegistro({
    super.key,
    required this.titulo,
    this.editar,
  });

  final String titulo;
  final VoidCallback? editar;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(titulo,
                style: tema.titleMedium.copyWith(
                  color: tema.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                )),
          ),
          if (editar != null) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: editar,
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Editar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: tema.primary,
                side: BorderSide(color: tema.primary),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                visualDensity: VisualDensity.compact,
                shape: const StadiumBorder(),
                textStyle:
                    tema.labelMedium.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
