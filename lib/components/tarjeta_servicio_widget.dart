import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '/backend/supabase/supabase.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';

class TarjetaServicioWidget extends StatelessWidget {
  const TarjetaServicioWidget({
    super.key,
    required this.servicio,
    required this.alVerDetalle,
    required this.alAgendar,
  });

  static final _formatoPrecio = NumberFormat.decimalPattern('es_CO');

  final ServiciosRow servicio;
  final VoidCallback alVerDetalle;
  final VoidCallback alAgendar;

  @override
  Widget build(BuildContext context) {
    final precio = _formatoPrecio.format(servicio.precio);
    final descripcion = servicio.descripcion.trim();
    final estiloBoton = HulpTextStyles.secondaryAction;

    return Card(
      margin: EdgeInsets.zero,
      color: HulpColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shadowColor: const Color(0x24000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: HulpColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 12, 13, 8),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FotoServicio(url: servicio.fotos.firstOrNull),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        servicio.nombre.trim(),
                        style: HulpTextStyles.inter(
                          15,
                          color: HulpColors.brand,
                          weight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      if (descripcion.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          descripcion,
                          style: HulpTextStyles.body.copyWith(
                            color: HulpColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 5),
                      Text(
                        'Desde \$$precio COP',
                        style: HulpTextStyles.inter(
                          15,
                          color: HulpColors.brand,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: alVerDetalle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: HulpColors.brand,
                      side: const BorderSide(color: HulpColors.borderStrong),
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      visualDensity: VisualDensity.standard,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      shape: const StadiumBorder(),
                      textStyle: estiloBoton,
                    ),
                    child: const Text('Más información',
                        textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: alAgendar,
                    style: FilledButton.styleFrom(
                      backgroundColor: HulpColors.brand,
                      foregroundColor: HulpColors.surface,
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      visualDensity: VisualDensity.standard,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      shape: const StadiumBorder(),
                      textStyle: estiloBoton,
                    ),
                    child: const Text('Agendar', textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FotoServicio extends StatelessWidget {
  const _FotoServicio({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url?.trim() ?? '');
    final tieneFoto = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    const respaldo = ColoredBox(
      color: HulpColors.brandSoft,
      child: Center(
        child: Icon(Icons.image_outlined, size: 32, color: HulpColors.brand),
      ),
    );

    return SizedBox.square(
      dimension: 90,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: tieneFoto
            ? Image.network(
                uri.toString(),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                frameBuilder: (_, imagen, frame, __) =>
                    frame == null ? respaldo : imagen,
                errorBuilder: (_, __, ___) => respaldo,
              )
            : respaldo,
      ),
    );
  }
}
