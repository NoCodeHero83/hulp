import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';

enum FormaPagoReserva { app, directo }

class FormaPagoReservaPage extends StatefulWidget {
  const FormaPagoReservaPage({
    super.key,
    required this.servicio,
    required this.precio,
    required this.inicial,
  });

  final String servicio;
  final num precio;
  final FormaPagoReserva inicial;

  @override
  State<FormaPagoReservaPage> createState() => _FormaPagoReservaPageState();
}

class _FormaPagoReservaPageState extends State<FormaPagoReservaPage> {
  late FormaPagoReserva _seleccion = widget.inicial;

  String _cop(num valor) => '\$${NumberFormat.decimalPatternDigits(
        locale: 'es_CO',
        decimalDigits: valor % 1 == 0 ? 0 : 2,
      ).format(valor)}';

  @override
  Widget build(BuildContext context) {
    final recargo = (widget.precio * 5).round() / 100;
    final totalApp = widget.precio + recargo;
    final conApp = _seleccion == FormaPagoReserva.app;
    return Scaffold(
      backgroundColor: HulpColors.surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BackButton(color: HulpColors.textPrimary),
            ),
            Text('¿Cómo quieres pagar?', style: HulpTextStyles.header),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _importe(widget.servicio, widget.precio,
                  importeEnNegrita: true),
            ),
            const SizedBox(height: 12),
            _opcion(
              FormaPagoReserva.app,
              'Pagar por el app',
              'Pagas con tu método predeterminado al terminar el servicio. +5 %.',
              totalApp,
            ),
            const SizedBox(height: 10),
            _opcion(
              FormaPagoReserva.directo,
              'Pago directo',
              'Transferencia o Bre-B a Hulp.\nConfirmas por WhatsApp.',
              widget.precio,
            ),
            const Divider(height: 20, color: HulpColors.border),
            _importe('Servicio', widget.precio),
            if (conApp) ...[
              const SizedBox(height: 5),
              _importe('Recargo por pagar en el app (5 %)', recargo),
            ],
            const SizedBox(height: 5),
            _importe('Total al terminar', conApp ? totalApp : widget.precio,
                destacado: true),
          ]),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: () => Navigator.of(context).pop(_seleccion),
          style: FilledButton.styleFrom(
            backgroundColor: HulpColors.brand,
            minimumSize: const Size.fromHeight(52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: HulpTextStyles.primaryAction,
          ),
          child: const Text('Agendar'),
        ),
      ),
    );
  }

  Widget _opcion(
      FormaPagoReserva valor, String titulo, String descripcion, num precio) {
    final activa = _seleccion == valor;
    final borde = RoundedRectangleBorder(
      side: BorderSide(color: activa ? HulpColors.brand : HulpColors.border),
      borderRadius: BorderRadius.circular(12),
    );
    return Semantics(
      checked: activa,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: activa ? const Color(0xFFEEF7F1) : HulpColors.surface,
        shape: borde,
        child: InkWell(
          customBorder: borde,
          onTap: () => setState(() => _seleccion = valor),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(activa ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: HulpColors.brand, size: 20),
              const SizedBox(width: 8),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    _importe(titulo, precio, destacado: true),
                    const SizedBox(height: 4),
                    Text(descripcion,
                        style: HulpTextStyles.body
                            .copyWith(color: HulpColors.textMuted)),
                  ])),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _importe(String etiqueta, num valor,
      {bool destacado = false, bool importeEnNegrita = false}) {
    final estilo =
        destacado ? HulpTextStyles.secondaryAction : HulpTextStyles.body;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 3, child: Text(etiqueta, style: estilo)),
      const SizedBox(width: 10),
      Expanded(
        flex: 2,
        child: Text(_cop(valor),
            textAlign: TextAlign.right,
            style: importeEnNegrita ? HulpTextStyles.secondaryAction : estilo),
      ),
    ]);
  }
}
