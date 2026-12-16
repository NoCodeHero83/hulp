import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '/backend/supabase/supabase.dart';
import '/components/menu_bar_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import '/registro/pages/servicios/servicios_widget.dart';

export 'subcategorias_model.dart';

class SubcategoriasWidget extends StatefulWidget {
  const SubcategoriasWidget({
    super.key,
    required this.rowcategoria,
    this.cargarSubcategorias,
  });

  final CategoriasRow? rowcategoria;
  final Future<List<SubcategoriasRow>> Function(String categoriaId)?
      cargarSubcategorias;

  static String routeName = 'subcategorias';
  static String routePath = '/subcategorias';

  @override
  State<SubcategoriasWidget> createState() => _SubcategoriasWidgetState();
}

class _SubcategoriasWidgetState extends State<SubcategoriasWidget> {
  late Future<List<SubcategoriasRow>> _subcategorias;

  @override
  void initState() {
    super.initState();
    _subcategorias = _cargarCatalogo();
  }

  @override
  void didUpdateWidget(covariant SubcategoriasWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rowcategoria?.id != widget.rowcategoria?.id) {
      _subcategorias = _cargarCatalogo();
    }
  }

  Future<List<SubcategoriasRow>> _cargarCatalogo() async {
    final categoriaId = widget.rowcategoria?.id;
    if (categoriaId == null) return [];

    return widget.cargarSubcategorias?.call(categoriaId) ??
        SubcategoriasTable().queryRows(
          queryFn: (q) => q.eq('categoria_id', categoriaId),
        );
  }

  void _abrirServicios(SubcategoriasRow subcategoria) {
    context.pushNamed(
      ServiciosWidget.routeName,
      queryParameters: {
        'subcategoria': serializeParam(subcategoria.id, ParamType.String),
      }.withoutNulls,
      extra: const <String, dynamic>{
        '__transition_info__': TransitionInfo(
          hasTransition: true,
          transitionType: PageTransitionType.fade,
          duration: Duration(milliseconds: 500),
        ),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HulpColors.background,
      appBar: AppBar(
        backgroundColor: HulpColors.background,
        foregroundColor: HulpColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark
            .copyWith(statusBarColor: Colors.transparent),
        toolbarHeight: 64,
        centerTitle: true,
        leading: BackButton(onPressed: context.safePop),
        title: Text(
          widget.rowcategoria?.nombre.trim() ?? 'Subcategorías',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: HulpTextStyles.header.copyWith(color: HulpColors.textPrimary),
        ),
      ),
      bottomNavigationBar: const MenuBarWidget(index: 0),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: FutureBuilder<List<SubcategoriasRow>>(
            future: _subcategorias,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: HulpColors.brand),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'No pudimos cargar las subcategorías.',
                          style: HulpTextStyles.body,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _subcategorias = _cargarCatalogo();
                          }),
                          style: TextButton.styleFrom(
                            foregroundColor: HulpColors.brand,
                          ),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final subcategorias = snapshot.requireData;
              if (subcategorias.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Todavía no hay subcategorías disponibles.',
                      style: HulpTextStyles.body,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                itemCount: subcategorias.length,
                separatorBuilder: (_, __) => const SizedBox(height: 11),
                itemBuilder: (context, index) {
                  final subcategoria = subcategorias[index];
                  return _TarjetaSubcategoria(
                    subcategoria: subcategoria,
                    alPulsar: () => _abrirServicios(subcategoria),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TarjetaSubcategoria extends StatelessWidget {
  const _TarjetaSubcategoria({
    required this.subcategoria,
    required this.alPulsar,
  });

  final SubcategoriasRow subcategoria;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: HulpColors.surface,
          elevation: 1,
          shadowColor: const Color(0x20000000),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: HulpColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: alPulsar,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(9, 10, 9, 10),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 56,
                    decoration: BoxDecoration(
                      color: HulpColors.brand,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _FotoSubcategoria(url: subcategoria.imagenUrl),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subcategoria.nombre.trim(),
                          style: HulpTextStyles.inter(
                            17,
                            color: HulpColors.brand,
                            weight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          valueOrDefault<String>(
                            subcategoria.descripcion?.trim(),
                            'Sin descripción',
                          ),
                          style: HulpTextStyles.body.copyWith(
                            color: HulpColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: HulpColors.brand,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FotoSubcategoria extends StatelessWidget {
  const _FotoSubcategoria({required this.url});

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
      dimension: 86,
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
