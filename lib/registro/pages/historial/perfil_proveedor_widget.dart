import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';

class PerfilProveedor {
  PerfilProveedor.fromJson(Map<String, dynamic> json)
      : nombre = json['nombre'] as String,
        foto = json['foto'] as String?,
        tipoDocumento = json['tipo_documento'] as String?,
        numeroDocumento = json['numero_documento'] as String?;

  final String nombre;
  final String? foto;
  final String? tipoDocumento;
  final String? numeroDocumento;

  String get documento {
    final numero = numeroDocumento?.trim() ?? '';
    if (numero.isEmpty) return 'Documento no registrado';

    final tipo = tipoDocumento?.trim() ?? '';
    final etiqueta = switch (tipo.toLowerCase()) {
      'cc' || 'c.c.' => 'CC',
      final t when t.contains('ciudadan') => 'CC',
      'ce' || 'c.e.' => 'CE',
      final t when t.contains('extranjer') => 'CE',
      '' => 'Documento',
      _ => tipo,
    };
    final numeroVisible = etiqueta == 'CC' && RegExp(r'^\d+$').hasMatch(numero)
        ? numero.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')
        : numero;
    return '$etiqueta $numeroVisible';
  }
}

class TarjetaPerfilProveedor extends StatelessWidget {
  const TarjetaPerfilProveedor({
    super.key,
    required this.nombre,
    required this.onVerPerfil,
  });

  final String nombre;
  final VoidCallback onVerPerfil;

  @override
  Widget build(BuildContext context) {
    final accion = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Ver perfil',
            style: HulpTextStyles.secondaryAction
                .copyWith(color: HulpColors.brand)),
        const SizedBox(width: 6),
        const Icon(Icons.chevron_right, color: HulpColors.brand, size: 20),
      ],
    );
    final textoNombre = Text(nombre,
        style: HulpTextStyles.section.copyWith(fontWeight: FontWeight.w700));

    return Material(
      color: HulpColors.brandSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: Color(0xFFB7D3C4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onVerPerfil,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: LayoutBuilder(builder: (context, constraints) {
            final compacta = constraints.maxWidth < 235 ||
                MediaQuery.textScalerOf(context).scale(14) > 19;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.work_outline,
                      color: HulpColors.brand, size: 20),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text('Proveedora asignada',
                        style: HulpTextStyles.label
                            .copyWith(color: HulpColors.brand)),
                  ),
                ]),
                const SizedBox(height: 6),
                if (compacta) ...[
                  textoNombre,
                  const SizedBox(height: 4),
                  Align(alignment: Alignment.centerRight, child: accion),
                ] else
                  Row(children: [
                    Expanded(child: textoNombre),
                    const SizedBox(width: 10),
                    accion,
                  ]),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class PanelPerfilProveedor extends StatefulWidget {
  const PanelPerfilProveedor({
    super.key,
    required this.consultar,
    required this.servicio,
    required this.ticket,
    required this.iconoServicio,
    required this.onAbrirChat,
  });

  static const fondo = Color(0xFFF5F5F4);

  final Future<PerfilProveedor?> Function() consultar;
  final String servicio;
  final int? ticket;
  final IconData iconoServicio;
  final VoidCallback? onAbrirChat;

  @override
  State<PanelPerfilProveedor> createState() => _PanelPerfilProveedorState();
}

class _PanelPerfilProveedorState extends State<PanelPerfilProveedor> {
  static const _verde = Color(0xFF005E49);
  static const _verdeOscuro = Color(0xFF035444);
  static const _menta = Color(0xFFD5EBE1);
  late Future<PerfilProveedor?> _perfil = widget.consultar();

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: PanelPerfilProveedor.fondo,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: FutureBuilder<PerfilProveedor?>(
              future: _perfil,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return _estado(const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: CircularProgressIndicator(color: _verde),
                  ));
                }
                if (snapshot.hasError) {
                  return _estado(Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No pudimos cargar el perfil.'),
                      TextButton(
                        onPressed: () =>
                            setState(() => _perfil = widget.consultar()),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ));
                }
                final perfil = snapshot.data;
                if (perfil == null) {
                  return _estado(
                      const Text('Este perfil ya no está disponible.'));
                }
                return _contenido(perfil);
              },
            ),
          ),
        ),
      );

  Widget _cerrar(Color color) => IconButton(
        tooltip: 'Cerrar',
        onPressed: () => Navigator.of(context).pop(),
        icon: Icon(Icons.close, color: color, size: 26),
      );

  Widget _estado(Widget contenido) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerRight, child: _cerrar(_verde)),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            child: Center(child: contenido),
          ),
        ],
      );

  Widget _contenido(PerfilProveedor perfil) => LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final diametroFoto = (ancho * 0.41).clamp(110.0, 170.0).toDouble();
          final ticket = widget.ticket;
          final servicio = ticket == null
              ? widget.servicio
              : '${widget.servicio} · #$ticket';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned.fill(
                    child: ClipPath(
                      clipper: _CurvaPerfil(diametroFoto),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_verde, _verdeOscuro],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 54),
                          child: Text(
                            'Hulp',
                            textAlign: TextAlign.center,
                            style: HulpTextStyles.inter(
                              36,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.08,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            servicio,
                            textAlign: TextAlign.center,
                            style: HulpTextStyles.inter(
                              15,
                              weight: FontWeight.w600,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 11),
                        _foto(perfil, diametroFoto),
                      ],
                    ),
                  ),
                  Positioned(top: 7, right: 6, child: _cerrar(Colors.white)),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: ancho * 0.70),
                  child: Text(
                    perfil.nombre,
                    textAlign: TextAlign.center,
                    style: HulpTextStyles.inter(
                      28,
                      weight: FontWeight.w800,
                      color: const Color(0xFF151821),
                      height: 1.05,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 22),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 19, vertical: 5),
                  decoration: BoxDecoration(
                    color: _menta,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    perfil.documento,
                    textAlign: TextAlign.center,
                    style: HulpTextStyles.inter(
                      16,
                      weight: FontWeight.w500,
                      color: const Color(0xFF151821),
                      height: 1.18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 34),
              Center(
                child: FaIcon(
                  widget.iconoServicio,
                  color: HulpTextStyles.link,
                  size: 39,
                ),
              ),
              if (widget.onAbrirChat != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 30, 18, 11),
                  child: FilledButton.icon(
                    onPressed: widget.onAbrirChat,
                    icon: const FaIcon(FontAwesomeIcons.comment, size: 21),
                    label: const Text('Abrir chat'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _verde,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: HulpTextStyles.inter(
                        17,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 26),
            ],
          );
        },
      );

  Widget _foto(PerfilProveedor perfil, double diametro) {
    const alternativa = ColoredBox(
      color: HulpColors.brandSoft,
      child: Icon(Icons.person_outline, size: 58, color: HulpColors.brand),
    );
    final url = perfil.foto?.trim();
    return Container(
      width: diametro,
      height: diametro,
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: url == null || url.isEmpty
            ? alternativa
            : Image.network(
                url,
                semanticLabel: 'Foto de la proveedora',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => alternativa,
              ),
      ),
    );
  }
}

class _CurvaPerfil extends CustomClipper<Path> {
  const _CurvaPerfil(this.diametroFoto);

  final double diametroFoto;

  @override
  Path getClip(Size size) {
    final borde = size.height - diametroFoto * 0.66;
    return Path()
      ..lineTo(0, borde)
      ..quadraticBezierTo(
        size.width / 2,
        borde + diametroFoto * 0.69,
        size.width,
        borde,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(_CurvaPerfil oldClipper) =>
      oldClipper.diametroFoto != diametroFoto;
}
