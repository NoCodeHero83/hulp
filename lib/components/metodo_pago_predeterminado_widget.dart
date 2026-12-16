import 'package:flutter/material.dart';

import '/backend/metodo_pago_predeterminado.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';

class InsigniaMetodoPredeterminado extends StatelessWidget {
  const InsigniaMetodoPredeterminado({
    super.key,
    required this.predeterminado,
    required this.tipo,
    this.id,
  });

  final Future<MetodoPagoPredeterminado?> predeterminado;
  final String tipo;
  final String? id;

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<MetodoPagoPredeterminado?>(
        future: predeterminado,
        builder: (context, snapshot) {
          final actual = snapshot.data;
          if (actual == null ||
              actual.tipo != tipo ||
              (id != null && actual.id != id)) {
            return const SizedBox.shrink();
          }
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD8EBE0),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('Predeterminado',
                style:
                    HulpTextStyles.compact.copyWith(color: HulpColors.brand)),
          );
        },
      );
}

class BotonMetodoPredeterminado extends StatefulWidget {
  const BotonMetodoPredeterminado({
    super.key,
    required this.predeterminado,
    required this.id,
    required this.tipo,
    required this.alGuardar,
  });

  final Future<MetodoPagoPredeterminado?> predeterminado;
  final String id;
  final String tipo;
  final VoidCallback alGuardar;

  @override
  State<BotonMetodoPredeterminado> createState() =>
      _BotonMetodoPredeterminadoState();
}

class _BotonMetodoPredeterminadoState extends State<BotonMetodoPredeterminado> {
  bool _guardando = false;

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    try {
      await MetodoPagoPredeterminado.establecer(
          id: widget.id, tipo: widget.tipo);
      if (!mounted) return;
      widget.alGuardar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Método predeterminado actualizado.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No pudimos cambiar el método predeterminado.')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<MetodoPagoPredeterminado?>(
        future: widget.predeterminado,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done ||
              snapshot.hasError) {
            return const SizedBox.shrink();
          }
          final actual = snapshot.data;
          if (actual?.id == widget.id && actual?.tipo == widget.tipo) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: HulpColors.brand,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  textStyle: HulpTextStyles.primaryAction,
                ),
                onPressed: _guardando ? null : _guardar,
                child: Text(
                    _guardando ? 'Guardando…' : 'Usar como predeterminado',
                    textAlign: TextAlign.center),
              ),
            ),
          );
        },
      );
}
