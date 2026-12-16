import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '/auth/base_auth_user_provider.dart';
import '/backend/supabase/supabase.dart';
import '/components/buscador_servicio_widget.dart';
import '/components/menu_bar_widget.dart';
import '/components/tarjeta_servicio_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import '/index.dart' show DetallesWidget, LoginWidget;
import '/registro/pages/service_booking/booking_args_store.dart';
import '/registro/pages/service_booking/service_booking_form_page.dart';

import 'servicios_model.dart';
export 'servicios_model.dart';

class ServiciosWidget extends StatefulWidget {
  const ServiciosWidget({
    super.key,
    this.subcategoria,
    this.cargarServicios,
  });

  final String? subcategoria;
  final Future<List<ServiciosRow>> Function(String? subcategoria)?
      cargarServicios;

  static String routeName = 'servicios';
  static String routePath = '/servicios';

  @override
  State<ServiciosWidget> createState() => _ServiciosWidgetState();
}

class _ServiciosWidgetState extends State<ServiciosWidget> {
  late final ServiciosModel _model;
  late Future<List<ServiciosRow>> _serviciosFuture;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ServiciosModel());
    _model.textController ??= TextEditingController();
    _serviciosFuture = _cargarServicios();
  }

  @override
  void didUpdateWidget(covariant ServiciosWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subcategoria != widget.subcategoria) {
      _serviciosFuture = _cargarServicios();
    }
  }

  Future<List<ServiciosRow>> _cargarServicios() async =>
      widget.cargarServicios?.call(widget.subcategoria) ??
      ServiciosTable().queryRows(
        queryFn: (q) => q
            .eq('estado', 'activo')
            .eqOrNull('subcategoria_id', widget.subcategoria)
            .order('creado_en', ascending: false),
      );

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _abrirDetalle(ServiciosRow servicio) {
    FocusScope.of(context).unfocus();
    context.pushNamed(
      DetallesWidget.routeName,
      queryParameters: {
        'servicioId': serializeParam(servicio.id, ParamType.String),
      }.withoutNulls,
    );
  }

  void _agendar(ServiciosRow servicio) {
    FocusScope.of(context).unfocus();
    ServiceStore.set(servicio);
    if (loggedIn) {
      context.pushNamed(ServiceBookingFormPage.routeName);
    } else {
      context.pushNamed(
        LoginWidget.routeName,
        extra: const <String, dynamic>{
          '__transition_info__': TransitionInfo(
            hasTransition: true,
            transitionType: PageTransitionType.fade,
            duration: Duration(milliseconds: 500),
          ),
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // La barra queda debajo del teclado cuando se edita el buscador.
      resizeToAvoidBottomInset: false,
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
          'Servicios',
          style: HulpTextStyles.header.copyWith(color: HulpColors.textPrimary),
        ),
      ),
      bottomNavigationBar: const MenuBarWidget(index: 0),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                  child: BuscadorServicioWidget(
                    controller: _model.textController,
                    onChanged: (value) => setState(() => _busqueda = value),
                  ),
                ),
              ),
              FutureBuilder<List<ServiciosRow>>(
                future: _serviciosFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _mensaje('Error al cargar servicios');
                  }
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(
                              color: HulpColors.brand),
                        ),
                      ),
                    );
                  }

                  final termino = _busqueda.trim().toLowerCase();
                  final servicios = snapshot.requireData;
                  final resultados = termino.isEmpty
                      ? servicios
                      : servicios
                          .where((servicio) =>
                              servicio.nombre.toLowerCase().contains(termino) ||
                              servicio.descripcion
                                  .toLowerCase()
                                  .contains(termino))
                          .toList();
                  if (resultados.isEmpty) {
                    return _mensaje(
                      termino.isEmpty
                          ? 'No hay servicios disponibles en esta subcategoría.'
                          : 'No hay servicios que coincidan con tu búsqueda.',
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                    sliver: SliverList.separated(
                      itemCount: resultados.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 11),
                      itemBuilder: (context, index) {
                        final servicio = resultados[index];
                        return TarjetaServicioWidget(
                          servicio: servicio,
                          alVerDetalle: () => _abrirDetalle(servicio),
                          alAgendar: () => _agendar(servicio),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mensaje(String mensaje) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            mensaje,
            textAlign: TextAlign.center,
            style:
                HulpTextStyles.body.copyWith(color: HulpColors.textSecondary),
          ),
        ),
      );
}
