import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '/backend/supabase/supabase.dart';
import '/components/menu_bar_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import '/registro/pages/subcategorias/subcategorias_widget.dart';

import 'categorias_model.dart';
export 'categorias_model.dart';

class CategoriasWidget extends StatefulWidget {
  const CategoriasWidget({super.key, this.cargarCategorias});

  static String routeName = 'categorias';
  static String routePath = '/categorias';

  final Future<List<CategoriasRow>> Function()? cargarCategorias;

  @override
  State<CategoriasWidget> createState() => _CategoriasWidgetState();
}

class _CategoriasWidgetState extends State<CategoriasWidget> {
  final _busqueda = TextEditingController();
  final _desplazamiento = ScrollController();
  late final CategoriasModel _model;
  late Future<List<CategoriasRow>> _categorias;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CategoriasModel());
    _categorias = _cargarCatalogo();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    _desplazamiento.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<List<CategoriasRow>> _cargarCatalogo() async {
    final categorias = await (widget.cargarCategorias?.call() ??
        CategoriasTable().queryRows(
          queryFn: (q) => q.eq('estado', 'activo'),
        ));
    return categorias.toList()
      ..sort((a, b) => _buscarComo(a.nombre).compareTo(_buscarComo(b.nombre)));
  }

  void _actualizarBusqueda() {
    if (_desplazamiento.hasClients) _desplazamiento.jumpTo(0);
    setState(() {});
  }

  void _limpiarBusqueda() {
    _busqueda.clear();
    _actualizarBusqueda();
  }

  void _abrirCategoria(CategoriasRow categoria) {
    FocusScope.of(context).unfocus();
    context.pushNamed(
      SubcategoriasWidget.routeName,
      queryParameters: {
        'rowcategoria': serializeParam(categoria, ParamType.SupabaseRow),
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
    final tecladoVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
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
        title: Text('Servicios', style: HulpTextStyles.header),
      ),
      bottomNavigationBar: tecladoVisible
          ? null
          : wrapWithModel(
              model: _model.menuBarModel,
              updateCallback: () => safeSetState(() {}),
              child: const MenuBarWidget(index: 0),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: TextField(
                  controller: _busqueda,
                  onChanged: (_) => _actualizarBusqueda(),
                  textInputAction: TextInputAction.search,
                  style: HulpTextStyles.input.copyWith(
                    color: HulpColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Busca una categoría...',
                    hintStyle: HulpTextStyles.input.copyWith(
                      color: HulpColors.textMuted,
                    ),
                    prefixIcon: const Icon(Icons.search_rounded),
                    prefixIconColor: WidgetStateColor.resolveWith(
                      (states) => states.contains(WidgetState.focused)
                          ? HulpColors.brand
                          : HulpColors.textMuted,
                    ),
                    suffixIcon: _busqueda.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar búsqueda',
                            onPressed: _limpiarBusqueda,
                            icon: const Icon(Icons.close_rounded),
                            color: HulpColors.textMuted,
                          ),
                    filled: true,
                    fillColor: HulpColors.surface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: _bordeBuscador(HulpColors.border),
                    focusedBorder: _bordeBuscador(HulpColors.brand),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<CategoriasRow>>(
                  future: _categorias,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(
                        child:
                            CircularProgressIndicator(color: HulpColors.brand),
                      );
                    }
                    if (snapshot.hasError) {
                      return _EstadoCatalogo(
                        mensaje: 'No pudimos cargar las categorías.',
                        accion: 'Reintentar',
                        alPulsar: () => setState(() {
                          _categorias = _cargarCatalogo();
                        }),
                      );
                    }

                    final categorias = snapshot.requireData;
                    if (categorias.isEmpty) {
                      return const _EstadoCatalogo(
                        mensaje: 'Todavía no hay categorías disponibles.',
                      );
                    }

                    final consulta = _buscarComo(_busqueda.text);
                    final visibles = consulta.isEmpty
                        ? categorias
                        : categorias
                            .where((fila) =>
                                _buscarComo(fila.nombre).contains(consulta))
                            .toList();
                    if (visibles.isEmpty) {
                      return _EstadoCatalogo(
                        mensaje: 'No encontramos categorías con ese nombre.',
                        accion: 'Limpiar búsqueda',
                        alPulsar: _limpiarBusqueda,
                      );
                    }
                    return _cuadricula(visibles);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cuadricula(List<CategoriasRow> categorias) {
    const margen = 10.0;
    const separacion = 9.0;
    final estiloNombre = HulpTextStyles.inter(
      17,
      color: HulpColors.textPrimary,
      weight: FontWeight.w700,
      height: 1.2,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final anchoTarjeta =
            (constraints.maxWidth - 2 * margen - separacion) / 2;
        final medirTexto = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        );
        var altoNombre = 0.0;
        for (final categoria in categorias) {
          medirTexto.text =
              TextSpan(text: categoria.nombre, style: estiloNombre);
          medirTexto.layout(
              maxWidth: anchoTarjeta - 2 * _TarjetaCategoria.padding);
          altoNombre = math.max(altoNombre, medirTexto.height);
        }
        medirTexto.dispose();
        final altoTarjeta = math.max(
          anchoTarjeta / 1.1,
          _TarjetaCategoria.altoSinTexto + altoNombre,
        );

        return GridView.builder(
          controller: _desplazamiento,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(margen, 24, margen, 18),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: separacion,
            mainAxisSpacing: separacion,
            mainAxisExtent: altoTarjeta,
          ),
          itemCount: categorias.length,
          itemBuilder: (context, i) {
            final categoria = categorias[i];
            return _TarjetaCategoria(
              categoria: categoria,
              estiloNombre: estiloNombre,
              alPulsar: () => _abrirCategoria(categoria),
            );
          },
        );
      },
    );
  }
}

OutlineInputBorder _bordeBuscador(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: color),
    );

String _buscarComo(String texto) => texto
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[áàäâ]'), 'a')
    .replaceAll(RegExp('[éèëê]'), 'e')
    .replaceAll(RegExp('[íìïî]'), 'i')
    .replaceAll(RegExp('[óòöô]'), 'o')
    .replaceAll(RegExp('[úùüû]'), 'u')
    .replaceAll(RegExp(r'[\u0300-\u0302\u0308]'), '');

class _TarjetaCategoria extends StatelessWidget {
  const _TarjetaCategoria({
    required this.categoria,
    required this.estiloNombre,
    required this.alPulsar,
  });

  static const padding = 16.0;
  static const _diametroIcono = 66.0;
  static const _espacioTexto = 12.0;
  static const altoSinTexto = padding * 2 + _diametroIcono + _espacioTexto;

  final CategoriasRow categoria;
  final TextStyle estiloNombre;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: categoria.nombre,
      onTap: alPulsar,
      excludeSemantics: true,
      child: Material(
        color: HulpColors.surface,
        elevation: 1,
        shadowColor: const Color(0x26000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: const BorderSide(color: HulpColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: alPulsar,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PositionedDirectional(
                start: 8,
                top: 26,
                bottom: 26,
                width: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: HulpColors.brand,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(padding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: _diametroIcono / 2,
                      backgroundColor: HulpColors.brandSoft,
                      child: _IconoCategoria(categoria: categoria),
                    ),
                    const SizedBox(height: _espacioTexto),
                    SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          categoria.nombre,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.center,
                          style: estiloNombre,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconoCategoria extends StatelessWidget {
  const _IconoCategoria({required this.categoria});

  final CategoriasRow categoria;

  // Convierte la luminancia a tonos verdes que contrastan con el círculo.
  // La última fila conserva la transparencia de las imágenes.
  static const _tinte = ColorFilter.matrix([
    59 / 255 * .2126,
    59 / 255 * .7152,
    59 / 255 * .0722,
    0,
    9,
    48 / 255 * .2126,
    48 / 255 * .7152,
    48 / 255 * .0722,
    0,
    78,
    48 / 255 * .2126,
    48 / 255 * .7152,
    48 / 255 * .0722,
    0,
    54,
    0,
    0,
    0,
    1,
    0,
  ]);

  @override
  Widget build(BuildContext context) {
    final url = Uri.tryParse(categoria.imagenUrl?.trim() ?? '');
    final icono = switch (_buscarComo(categoria.nombre)) {
      'acabados' => Icons.home_outlined,
      'cerrajeria' => Icons.lock_outline,
      'electricidad' => Icons.bolt_outlined,
      'electrodomesticos' => Icons.local_laundry_service_outlined,
      'jardineria' => Icons.yard_outlined,
      'limpieza' => Icons.cleaning_services_outlined,
      'maestro de obra' => Icons.engineering_outlined,
      'plomeria' => Icons.plumbing_outlined,
      'todero' => Icons.handyman_outlined,
      _ => Icons.category_outlined,
    };
    final respaldo = Icon(icono, size: 36, color: HulpColors.brand);
    if (url == null ||
        (url.scheme != 'https' && url.scheme != 'http') ||
        url.host.isEmpty) {
      return respaldo;
    }

    return Image.network(
      url.toString(),
      width: 38,
      height: 38,
      fit: BoxFit.contain,
      frameBuilder: (_, imagen, __, ___) => ColorFiltered(
        colorFilter: _tinte,
        child: imagen,
      ),
      errorBuilder: (_, __, ___) => respaldo,
    );
  }
}

class _EstadoCatalogo extends StatelessWidget {
  const _EstadoCatalogo({required this.mensaje, this.accion, this.alPulsar});

  final String mensaje;
  final String? accion;
  final VoidCallback? alPulsar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style:
                  HulpTextStyles.body.copyWith(color: HulpColors.textSecondary),
            ),
            if (accion != null)
              TextButton(
                onPressed: alPulsar,
                style: TextButton.styleFrom(foregroundColor: HulpColors.brand),
                child: Text(accion!),
              ),
          ],
        ),
      ),
    );
  }
}
