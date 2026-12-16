import 'dart:math' as math;

import '/backend/supabase/supabase.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class InicioDestacados extends StatelessWidget {
  const InicioDestacados({
    super.key,
    required this.servicios,
    required this.onOpen,
    required this.onBook,
    required this.onRetry,
  });

  final Future<List<ServiciosRow>> servicios;
  final ValueChanged<ServiciosRow> onOpen;
  final ValueChanged<ServiciosRow> onBook;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ServiciosRow>>(
      future: servicios,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Material(
              color: HulpColors.surface,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Expanded(
                      child:
                          Text('No pudimos cargar los servicios destacados.'),
                    ),
                    TextButton(
                        onPressed: onRetry, child: const Text('Reintentar')),
                  ],
                ),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const _InicioDestacadosSkeleton();
        }
        final rows = snapshot.data!;
        if (rows.isEmpty) return const SizedBox.shrink();
        final cardWidth =
            math.min(MediaQuery.sizeOf(context).width - 32, 460.0);
        final scaledText = MediaQuery.textScalerOf(context).scale(14);
        final narrow =
            scaledText > 19 || MediaQuery.sizeOf(context).width < 350;
        final detailsHeight = rows
            .map((servicio) => InicioDestacadoCard.alturaContenido(
                  context,
                  servicio,
                  cardWidth,
                  narrow: narrow,
                ))
            .reduce(math.max);
        final cardHeight = cardWidth / 2.05 + detailsHeight;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 15),
              child:
                  Text('Servicios destacados', style: HulpTextStyles.section),
            ),
            _CarruselDestacados(
              key: ObjectKey(rows),
              servicios: rows,
              ancho: cardWidth + 32,
              alto: cardHeight,
              onOpen: onOpen,
              onBook: onBook,
            ),
          ],
        );
      },
    );
  }
}

class _CarruselDestacados extends StatefulWidget {
  const _CarruselDestacados({
    super.key,
    required this.servicios,
    required this.ancho,
    required this.alto,
    required this.onOpen,
    required this.onBook,
  });

  final List<ServiciosRow> servicios;
  final double ancho;
  final double alto;
  final ValueChanged<ServiciosRow> onOpen;
  final ValueChanged<ServiciosRow> onBook;

  @override
  State<_CarruselDestacados> createState() => _CarruselDestacadosState();
}

class _CarruselDestacadosState extends State<_CarruselDestacados> {
  int _pagina = 0;

  @override
  Widget build(BuildContext context) {
    final cantidad = widget.servicios.length;
    return Center(
      child: SizedBox(
        width: widget.ancho,
        child: Column(
          children: [
            SizedBox(
              height: widget.alto,
              child: PageView.builder(
                itemCount: cantidad,
                onPageChanged: (pagina) => setState(() => _pagina = pagina),
                itemBuilder: (context, index) {
                  final servicio = widget.servicios[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: InicioDestacadoCard(
                      servicio: servicio,
                      onOpen: () => widget.onOpen(servicio),
                      onBook: () => widget.onBook(servicio),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            if (cantidad > 1)
              Semantics(
                label: 'Servicio destacado ${_pagina + 1} de $cantidad',
                child: Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var index = 0; index < cantidad; index++)
                      SizedBox.square(
                        dimension: 8,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: index == _pagina ? 8 : 6,
                            height: index == _pagina ? 8 : 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index == _pagina
                                  ? HulpColors.brand
                                  : const Color(0xFFC4D3CB),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              )
            else
              const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _InicioDestacadosSkeleton extends StatefulWidget {
  const _InicioDestacadosSkeleton();

  @override
  State<_InicioDestacadosSkeleton> createState() =>
      _InicioDestacadosSkeletonState();
}

class _InicioDestacadosSkeletonState extends State<_InicioDestacadosSkeleton>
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
    final anchoCard = math.min(MediaQuery.sizeOf(context).width - 32, 460.0);
    final escala = MediaQuery.textScalerOf(context).scale(14);
    final angosto = escala > 19 || MediaQuery.sizeOf(context).width < 350;
    final altoDetalles = (angosto ? 210.0 : 154.0) + 22;
    final altoCard = anchoCard / 2.05 + altoDetalles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 15),
          child: Text('Servicios destacados', style: HulpTextStyles.section),
        ),
        Center(
          child: SizedBox(
            width: anchoCard + 32,
            child: Column(
              children: [
                SizedBox(
                  height: altoCard,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AnimatedBuilder(
                      animation: _animacion,
                      builder: (context, child) => Opacity(
                        opacity: 0.55 + (_animacion.value * 0.3),
                        child: child,
                      ),
                      child: _TarjetaInicioSkeleton(
                        anchoImagen: anchoCard,
                        angosto: angosto,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    7,
                    (index) => Container(
                      width: index == 0 ? 8 : 6,
                      height: index == 0 ? 8 : 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == 0
                            ? HulpColors.brandSoft
                            : const Color(0xFFC4D3CB),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TarjetaInicioSkeleton extends StatelessWidget {
  const _TarjetaInicioSkeleton({
    required this.anchoImagen,
    required this.angosto,
  });

  final double anchoImagen;
  final bool angosto;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HulpColors.surface,
      elevation: 2,
      shadowColor: const Color(0x1A242424),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2.05,
            child: const _BarraInicioSkeleton(expandir: true, radius: 0),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    _BarraInicioSkeleton(width: 15, height: 15, radius: 8),
                    SizedBox(width: 5),
                    _BarraInicioSkeleton(width: 58, height: 12),
                  ],
                ),
                const SizedBox(height: 7),
                _BarraInicioSkeleton(
                  width: math.min(anchoImagen - 32, 245.0),
                  height: 22,
                ),
                const SizedBox(height: 8),
                if (angosto) ...[
                  const _BarraInicioSkeleton(expandir: true, height: 14),
                  const SizedBox(height: 5),
                  const _BarraInicioSkeleton(width: 175, height: 14),
                  const SizedBox(height: 7),
                  const _BarraInicioSkeleton(width: 145, height: 18),
                  const SizedBox(height: 12),
                  const _BarraInicioSkeleton(
                    expandir: true,
                    height: 44,
                    radius: 14,
                    color: HulpColors.brandSoft,
                  ),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _BarraInicioSkeleton(expandir: true, height: 14),
                            SizedBox(height: 5),
                            _BarraInicioSkeleton(width: 175, height: 14),
                            SizedBox(height: 7),
                            _BarraInicioSkeleton(width: 145, height: 18),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 98,
                        height: 44,
                        decoration: BoxDecoration(
                          color: HulpColors.brandSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarraInicioSkeleton extends StatelessWidget {
  const _BarraInicioSkeleton({
    this.width,
    this.height = 12,
    this.radius = 6,
    this.color = HulpColors.border,
    this.expandir = false,
  });

  final double? width;
  final double height;
  final double radius;
  final Color color;
  final bool expandir;

  @override
  Widget build(BuildContext context) {
    final barra = Container(
      width: expandir ? null : width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return expandir ? SizedBox(width: double.infinity, child: barra) : barra;
  }
}

class InicioDestacadoCard extends StatelessWidget {
  const InicioDestacadoCard({
    super.key,
    required this.servicio,
    required this.onOpen,
    required this.onBook,
  });

  final ServiciosRow servicio;
  final VoidCallback onOpen;
  final VoidCallback onBook;

  static String _duracion(ServiciosRow servicio) =>
      (servicio.tiempo ?? '').trim().replaceAllMapped(
            RegExp(r'(\d)([A-Za-zÁÉÍÓÚÜÑáéíóúüñ])'),
            (match) => '${match[1]} ${match[2]}',
          );

  static TextStyle get _estiloTitulo =>
      HulpTextStyles.inter(19, weight: FontWeight.w700);
  static TextStyle get _estiloDuracion => HulpTextStyles.inter(
        12,
        weight: FontWeight.w500,
        color: HulpColors.textSecondary,
      );
  static TextStyle get _estiloDescripcion =>
      HulpTextStyles.body.copyWith(color: HulpColors.textMuted);
  static TextStyle get _estiloPrecio => HulpTextStyles.inter(
        16,
        weight: FontWeight.w700,
        color: HulpColors.brand,
      );

  /// Reserva espacio según el texto real y la escala de accesibilidad.
  static double alturaContenido(
    BuildContext context,
    ServiciosRow servicio,
    double ancho, {
    required bool narrow,
  }) {
    ({double width, double height}) medir(
      String texto,
      TextStyle estilo,
      double anchoMaximo, {
      int? lineas,
    }) {
      final painter = TextPainter(
        text: TextSpan(text: texto, style: estilo),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: lineas,
        ellipsis: lineas == null ? null : '…',
      )..layout(maxWidth: math.max(1.0, anchoMaximo));
      final size = (width: painter.width, height: painter.height);
      painter.dispose();
      return size;
    }

    final interior = math.max(1.0, ancho - 32);
    final duracion = _duracion(servicio);
    final titulo = medir(servicio.nombre, _estiloTitulo, interior, lineas: 2);
    final duracionAlto = duracion.isEmpty
        ? 0.0
        : math.max(
              15.0,
              medir(duracion, _estiloDuracion, interior - 20, lineas: 1)
                  .height,
            ) +
            5;
    final textoBoton = medir('Agendar', HulpTextStyles.primaryAction,
        double.infinity, lineas: 1);
    final botonAncho = math.max(98.0, textoBoton.width + 32);
    final botonAlto = math.max(44.0, textoBoton.height + 24);
    final anchoDatos = narrow ? interior : interior - botonAncho - 10;
    final descripcion = servicio.descripcion.trim();
    final descripcionAlto = descripcion.isEmpty
        ? 0.0
        : medir(descripcion, _estiloDescripcion, anchoDatos, lineas: 2)
                .height +
            7;
    final precio = NumberFormat.decimalPattern('es_CO').format(servicio.precio);
    final precioAlto =
        medir('Desde \$$precio COP', _estiloPrecio, anchoDatos, lineas: 1)
            .height;
    final datosAlto = descripcionAlto + precioAlto;
    return 13 +
        duracionAlto +
        titulo.height +
        8 +
        (narrow ? datosAlto + 12 + botonAlto : math.max(datosAlto, botonAlto)) +
        16 +
        2;
  }

  @override
  Widget build(BuildContext context) {
    final photo =
        servicio.fotos.where((value) => value.trim().isNotEmpty).firstOrNull;
    final description = servicio.descripcion.trim();
    final duration = _duracion(servicio);
    final price = NumberFormat.decimalPattern('es_CO').format(servicio.precio);
    final narrow = MediaQuery.textScalerOf(context).scale(14) > 19 ||
        MediaQuery.sizeOf(context).width < 350;

    return Semantics(
      button: true,
      label: 'Ver detalles de ${servicio.nombre}',
      child: Material(
        color: HulpColors.surface,
        elevation: 2,
        shadowColor: const Color(0x1A242424),
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 2.05,
                child: photo == null
                    ? const _PhotoPlaceholder()
                    : Image.network(
                        photo,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const _PhotoPlaceholder(),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _titulo(duration),
                    const SizedBox(height: 8),
                    if (narrow) ...[
                      _descripcionPrecio(description, price),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: _bookButton(),
                      ),
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _descripcionPrecio(description, price),
                          ),
                          const SizedBox(width: 10),
                          _bookButton(),
                        ],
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

  Widget _titulo(String duration) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (duration.isNotEmpty) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.schedule_outlined,
                size: 15,
                color: HulpColors.brand,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  duration,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _estiloDuracion,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
        ],
        Text(
          servicio.nombre,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _estiloTitulo,
        ),
      ],
    );
  }

  Widget _descripcionPrecio(String description, String price) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (description.isNotEmpty) ...[
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _estiloDescripcion,
          ),
          const SizedBox(height: 7),
        ],
        Text(
          'Desde \$$price COP',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _estiloPrecio,
        ),
      ],
    );
  }

  Widget _bookButton() => FilledButton(
        onPressed: onBook,
        style: FilledButton.styleFrom(
          backgroundColor: HulpColors.brand,
          foregroundColor: Colors.white,
          minimumSize: const Size(98, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text('Agendar', style: HulpTextStyles.primaryAction),
      );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: HulpColors.brandSoft,
        child: const Center(
          child: Icon(
            Icons.home_repair_service_outlined,
            size: 48,
            color: HulpColors.brand,
          ),
        ),
      );
}
