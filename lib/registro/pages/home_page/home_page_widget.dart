import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/components/cuadricula_categorias_widget.dart';
import '/components/menu_bar_widget.dart';
import '/components/nueva_version_widget.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import '/registro/completar_datos/completar_datos_page.dart';
import '/registro/pages/service_booking/booking_args_store.dart';
import '/registro/pages/service_booking/service_booking_form_page.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'inicio_destacados.dart';
import 'inicio_encabezado.dart';
import 'home_page_model.dart';
export 'home_page_model.dart';

class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  static String routeName = 'HomePage';
  static String routePath = '/homePage';

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget> {
  late HomePageModel _model;
  late Future<List<ServiciosRow>> _serviciosDestacados;
  bool _navegandoAgenda = false;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => HomePageModel());
    _serviciosDestacados = _consultarDestacados();

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      // Las cuentas que entraron con Google o Apple no tienen ficha, y las
      // que ya están dentro no vuelven a pasar por el login: si no se mira
      // también aquí, esos 489 usuarios no completarían sus datos nunca.
      if (loggedIn && await faltanDatosDelUsuario()) {
        if (!mounted) return;
        context.goNamed(CompletarDatosPage.routeName);
        return;
      }

      _model.versionApp = await actions.getVersion();
      _model.notificacionActiva = await actions.areNotificationsEnabled();
      _model.notificationEnabled = _model.notificacionActiva!;
      safeSetState(() {});
      if (FFDevEnvironmentValues().isProduction) {
        _model.appversion23 = await AppVersionTable().queryRows(
          queryFn: (q) => q,
        );
        if (isAndroid == true) {
          if (_model.versionApp !=
              _model.appversion23?.firstOrNull?.versionUsuarios) {
            await showDialog(
              context: context,
              builder: (dialogContext) {
                return Dialog(
                  elevation: 0,
                  insetPadding: EdgeInsets.zero,
                  backgroundColor: Colors.transparent,
                  alignment: AlignmentDirectional(0.0, 0.0)
                      .resolve(Directionality.of(context)),
                  child: GestureDetector(
                    onTap: () {
                      FocusScope.of(dialogContext).unfocus();
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    child: NuevaVersionWidget(),
                  ),
                );
              },
            );

            return;
          }
        } else {
          if (!_model.appversion23!.firstOrNull!.testFlight!) {
            if (_model.versionApp ==
                _model.appversion23?.firstOrNull?.versionUsuariosIos) {
              return;
            }

            await showDialog(
              context: context,
              builder: (dialogContext) {
                return Dialog(
                  elevation: 0,
                  insetPadding: EdgeInsets.zero,
                  backgroundColor: Colors.transparent,
                  alignment: AlignmentDirectional(0.0, 0.0)
                      .resolve(Directionality.of(context)),
                  child: GestureDetector(
                    onTap: () {
                      FocusScope.of(dialogContext).unfocus();
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    child: NuevaVersionWidget(),
                  ),
                );
              },
            );

            return;
          }
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Future<List<ServiciosRow>> _consultarDestacados() =>
      ServiciosTable().queryRows(
        queryFn: (q) => q.eq('estado', 'activo').eq('destacado', true),
      );

  void _abrirBusqueda() {
    context.pushNamed(
      BusquedasWidget.routeName,
      extra: <String, dynamic>{
        '__transition_info__': const TransitionInfo(
          hasTransition: true,
          transitionType: PageTransitionType.fade,
          duration: Duration.zero,
        ),
      },
    );
  }

  Future<void> _alternarNotificaciones() async {
    final activado = _model.notificationEnabled;
    if (activado) {
      await actions.toggleNotification(false);
    } else {
      await actions.assignUserTags(currentUserUid);
    }
    if (!mounted) return;
    safeSetState(() => _model.notificationEnabled = !activado);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          activado
              ? 'Notificaciones desactivadas, ya no recibirás notificaciones'
              : 'Notificaciones activadas, recibirás notificaciones',
          style: const TextStyle(color: Colors.white),
        ),
        duration: const Duration(seconds: 4),
        backgroundColor: HulpColors.brand,
      ),
    );
  }

  void _abrirDetalle(ServiciosRow servicio) {
    context.pushNamed(
      DetallesWidget.routeName,
      queryParameters: {
        'servicioId': serializeParam(servicio.id, ParamType.String),
      }.withoutNulls,
    );
  }

  Future<void> _agendar(ServiciosRow servicio) async {
    if (_navegandoAgenda) return;
    _navegandoAgenda = true;
    ServiceStore.set(servicio);
    try {
      if (loggedIn) {
        await context.pushNamed(ServiceBookingFormPage.routeName);
      } else {
        await context.pushNamed(
          LoginWidget.routeName,
          extra: <String, dynamic>{
            '__transition_info__': const TransitionInfo(
              hasTransition: true,
              transitionType: PageTransitionType.fade,
              duration: Duration(milliseconds: 500),
            ),
          },
        );
        if (mounted && !loggedIn) ServiceStore.limpiar();
      }
    } finally {
      _navegandoAgenda = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    final escala = MediaQuery.textScalerOf(context).scale(14);
    return Scaffold(
      key: scaffoldKey,
      resizeToAvoidBottomInset: false,
      backgroundColor: HulpColors.background,
      appBar: InicioEncabezado(
        onSearch: _abrirBusqueda,
        onNotifications: _alternarNotificaciones,
        notificationsEnabled: _model.notificationEnabled,
        twoRows: ancho < 360 || escala > 20,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                InicioDestacados(
                  servicios: _serviciosDestacados,
                  onOpen: _abrirDetalle,
                  onBook: _agendar,
                  onRetry: () => safeSetState(
                    () => _serviciosDestacados = _consultarDestacados(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 9, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Explora servicios',
                          style: HulpTextStyles.section,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.pushNamed(CategoriasWidget.routeName),
                        label: Text(
                          'Ver todos',
                          style: HulpTextStyles.secondaryAction.copyWith(
                            color: HulpColors.brand,
                          ),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.chevron_right_rounded, size: 21),
                        style: TextButton.styleFrom(
                          foregroundColor: HulpColors.brand,
                        ),
                      ),
                    ],
                  ),
                ),
                const CuadriculaCategoriasWidget(),
              ],
            ),
          ),
          wrapWithModel(
            model: _model.menuBarModel,
            updateCallback: () => safeSetState(() {}),
            child: const MenuBarWidget(index: 0),
          ),
        ],
      ),
    );
  }
}
