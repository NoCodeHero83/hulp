import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '/backend/supabase/supabase.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/registro/pages/subcategorias/subcategorias_widget.dart';

/// Las categorías de la portada, pintadas **a partir de las que hay**.
///
/// Lo que había antes eran seis tarjetas fijas que leían la lista por índice
/// (`elementAtOrNull(0..5)`), cada una con un nombre y una imagen de reserva
/// escritos a mano: 'Plomería', 'Electricidad', 'Cerrajería', 'Mecánica',
/// 'Instalación'. Con menos de seis categorías reales el cliente veía oficios
/// que no existen, y no eran adornos: al tocarlos navegaba, con el parámetro
/// vacío, a una pantalla titulada «-» que listaba subcategorías de otra
/// categoría.
///
/// Aquí no hay reservas de ningún tipo. Si no hay categorías no se pinta
/// ninguna tarjeta, que es la verdad: es preferible a inventarse el catálogo.
class CuadriculaCategoriasWidget extends StatefulWidget {
  const CuadriculaCategoriasWidget({
    super.key,
    this.maximo = 6,
    this.categorias,
  });

  /// Cuántas caben en la portada. El resto se ve en «Ver todos».
  final int maximo;
  final Future<List<CategoriasRow>>? categorias;

  @override
  State<CuadriculaCategoriasWidget> createState() =>
      _CuadriculaCategoriasWidgetState();
}

class _CuadriculaCategoriasWidgetState
    extends State<CuadriculaCategoriasWidget> {
  // En un State y no en build(): un FutureBuilder que crea el future dentro de
  // build vuelve a consultar en cada repintado.
  late final Future<List<CategoriasRow>> _categorias;

  @override
  void initState() {
    super.initState();
    _categorias = widget.categorias ??
        CategoriasTable().queryRows(
          queryFn: (q) =>
              q.eq('estado', 'activo').order('nombre', ascending: true),
          limit: widget.maximo,
        );
  }

  void _abrir(CategoriasRow categoria) {
    context.pushNamed(
      SubcategoriasWidget.routeName,
      queryParameters: {
        'rowcategoria': serializeParam(categoria, ParamType.SupabaseRow),
      }.withoutNulls,
      extra: <String, dynamic>{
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
    final tema = FlutterFlowTheme.of(context);
    final escala = MediaQuery.textScalerOf(context).scale(14);
    final alto = (24 + escala * 3 * 1.2).clamp(74.0, 140.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
      child: FutureBuilder<List<CategoriasRow>>(
        future: _categorias,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No pudimos cargar las categorías.',
                textAlign: TextAlign.center,
                style: HulpTextStyles.body.copyWith(
                  color: HulpColors.textMuted,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return _CuadriculaCategoriasSkeleton(
              maximo: widget.maximo,
              alto: alto,
            );
          }

          final categorias = snapshot.data!;
          if (categorias.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Text(
                'Todavía no hay categorías disponibles.',
                textAlign: TextAlign.center,
                style: tema.bodyMedium.override(
                  font: GoogleFonts.inter(),
                  color: tema.secondaryText,
                  fontSize: 14.0,
                  letterSpacing: 0.0,
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: alto,
                ),
                itemCount: categorias.length,
                itemBuilder: (context, i) => _TarjetaCategoria(
                  categoria: categorias[i],
                  onTap: () => _abrir(categorias[i]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CuadriculaCategoriasSkeleton extends StatefulWidget {
  const _CuadriculaCategoriasSkeleton({
    required this.maximo,
    required this.alto,
  });

  final int maximo;
  final double alto;

  @override
  State<_CuadriculaCategoriasSkeleton> createState() =>
      _CuadriculaCategoriasSkeletonState();
}

class _CuadriculaCategoriasSkeletonState
    extends State<_CuadriculaCategoriasSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animacion,
      builder: (context, child) => Opacity(
        opacity: 0.55 + (_animacion.value * 0.3),
        child: child,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: widget.alto,
            ),
            itemCount: widget.maximo,
            itemBuilder: (context, index) => const _TarjetaCategoriaSkeleton(),
          ),
        ),
      ),
    );
  }
}

class _TarjetaCategoriaSkeleton extends StatelessWidget {
  const _TarjetaCategoriaSkeleton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HulpColors.surface,
      elevation: 1,
      shadowColor: const Color(0x14242424),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: HulpColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 10, 10),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 32,
              decoration: BoxDecoration(
                color: HulpColors.brandSoft,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: HulpColors.brandSoft,
              ),
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: _BarraCategoriaSkeleton(width: 78, height: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarraCategoriaSkeleton extends StatelessWidget {
  const _BarraCategoriaSkeleton({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: HulpColors.border,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}

class _TarjetaCategoria extends StatelessWidget {
  const _TarjetaCategoria({required this.categoria, required this.onTap});

  final CategoriasRow categoria;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imagen = categoria.imagenUrl?.trim() ?? '';

    return Semantics(
      button: true,
      label: categoria.nombre,
      child: Material(
        color: HulpColors.surface,
        elevation: 1,
        shadowColor: const Color(0x14242424),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: const BorderSide(color: HulpColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 10, 10),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 32,
                  decoration: BoxDecoration(
                    color: HulpColors.brand,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: HulpColors.brandSoft,
                  child: imagen.isEmpty
                      ? _SinImagen(nombre: categoria.nombre)
                      : Image.network(
                          imagen,
                          width: 25,
                          height: 25,
                          fit: BoxFit.contain,
                          color: HulpColors.brand,
                          colorBlendMode: BlendMode.srcIn,
                          errorBuilder: (_, __, ___) =>
                              _SinImagen(nombre: categoria.nombre),
                        ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      categoria.nombre,
                      maxLines: 1,
                      softWrap: false,
                      style: HulpTextStyles.inter(
                        14,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SinImagen extends StatelessWidget {
  const _SinImagen({required this.nombre});
  final String nombre;

  @override
  Widget build(BuildContext context) {
    final lower = nombre.toLowerCase();
    final icon = switch (lower) {
      'acabados' => Icons.home_repair_service_outlined,
      'cerrajería' => Icons.lock_outline,
      'electricidad' => Icons.bolt_outlined,
      'electrodomésticos' => Icons.kitchen_outlined,
      'jardinería' => Icons.yard_outlined,
      'limpieza' => Icons.cleaning_services_outlined,
      _ => Icons.category_outlined,
    };
    return Icon(icon, color: HulpColors.brand, size: 24);
  }
}
