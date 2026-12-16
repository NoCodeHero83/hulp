import 'dart:async';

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

import 'busquedas_model.dart';
export 'busquedas_model.dart';

class BusquedasWidget extends StatefulWidget {
  const BusquedasWidget({super.key, this.buscarServicios});

  final Future<List<ServiciosRow>> Function(String termino)? buscarServicios;

  static String routeName = 'Busquedas';
  static String routePath = '/busquedas';

  @override
  State<BusquedasWidget> createState() => _BusquedasWidgetState();
}

class _BusquedasWidgetState extends State<BusquedasWidget> {
  late final BusquedasModel _model;
  late Future<List<ServiciosRow>> _resultados;
  String _termino = '';
  Timer? _esperaBusqueda;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => BusquedasModel());
    _resultados = _consultar(_termino);
  }

  @override
  void dispose() {
    _esperaBusqueda?.cancel();
    _model.dispose();
    super.dispose();
  }

  Future<List<ServiciosRow>> _consultar(String termino) async =>
      widget.buscarServicios?.call(termino) ??
      ServiciosTable().queryRows(
        queryFn: (q) => q.eq('estado', 'activo').ilike('nombre', '%$termino%'),
        limit: 50,
      );

  void _programarBusqueda(String texto) {
    _esperaBusqueda?.cancel();
    _esperaBusqueda = Timer(
      const Duration(milliseconds: 300),
      () => _buscar(texto),
    );
  }

  void _buscar(String texto) {
    _esperaBusqueda?.cancel();
    final termino = texto.trim();
    if (termino == _termino) return;
    setState(() {
      _termino = termino;
      _resultados = _consultar(termino);
    });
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
          'Buscar servicios',
          style: HulpTextStyles.header.copyWith(color: HulpColors.textPrimary),
        ),
      ),
      bottomNavigationBar: const MenuBarWidget(index: 0),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                child: BuscadorServicioWidget(
                  controller: _model.textController,
                  autofocus: true,
                  onChanged: _programarBusqueda,
                  onSubmitted: _buscar,
                ),
              ),
              Expanded(
                child: FutureBuilder<List<ServiciosRow>>(
                  future: _resultados,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: CircularProgressIndicator(
                              color: HulpColors.brand),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Error al buscar servicios',
                          textAlign: TextAlign.center,
                          style: HulpTextStyles.body,
                        ),
                      );
                    }
                    final servicios = snapshot.requireData;
                    if (servicios.isEmpty) {
                      return _BusquedaVacia(termino: _termino);
                    }

                    return ListView.separated(
                      key: ValueKey(_termino),
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: servicios.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 11),
                      itemBuilder: (context, index) {
                        final servicio = servicios[index];
                        return TarjetaServicioWidget(
                          servicio: servicio,
                          alVerDetalle: () => _abrirDetalle(servicio),
                          alAgendar: () => _agendar(servicio),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BusquedaVacia extends StatelessWidget {
  const _BusquedaVacia({required this.termino});

  final String termino;

  @override
  Widget build(BuildContext context) {
    final sinTermino = termino.isEmpty;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            sinTermino ? Icons.search_rounded : Icons.search_off_rounded,
            size: 40,
            color: HulpColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            sinTermino
                ? 'Busca el servicio que necesitas'
                : 'Sin resultados para «$termino»',
            textAlign: TextAlign.center,
            style: HulpTextStyles.card.copyWith(color: HulpColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            sinTermino
                ? 'Escribe arriba, por ejemplo «tuberías» o «instalación».'
                : 'Prueba con otra palabra o mira las categorías del inicio.',
            textAlign: TextAlign.center,
            style:
                HulpTextStyles.body.copyWith(color: HulpColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
