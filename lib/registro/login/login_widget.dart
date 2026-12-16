import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/components/nueva_version_widget.dart';
import '/registro/pages/service_booking/booking_args_store.dart';
import '/registro/pages/service_booking/service_booking_form_page.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'login_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'login_model.dart';
export 'login_model.dart';

/// Meta mantiene la aplicación en estado inactivo, así que el diálogo de
/// Facebook falla para todo el mundo. Se pone a true cuando se reactive en
/// developers.facebook.com; ahí también se ofrece el botón de «Continua con
/// Facebook» del registro, que arrastra el mismo problema.
const bool _facebookHabilitado = false;

class LoginWidget extends StatefulWidget {
  const LoginWidget({super.key});

  static String routeName = 'Login';
  static String routePath = '/login';

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  late LoginModel _model;
  bool _isSigningIn = false;

  /// Adónde ir tras autenticar.
  ///
  /// Si el usuario llegó al login por pulsar «Agendar» sin sesión, se le
  /// devuelve al formulario de ese servicio. Antes acababa siempre en la
  /// portada y tenía que buscar otra vez lo que ya había elegido.
  ///
  /// Esto tiene que ser **síncrono**: `prepareAuthEvent()` deja al router sin
  /// notificaciones de cambio de sesión a la espera de que se navegue justo
  /// después. Al meter aquí una consulta a la base para ver si faltaban datos,
  /// el hueco de esa espera dejaba el login colgado —se elegía la cuenta de
  /// Google y no pasaba nada—. Esa comprobación vive ahora en la portada, por
  /// la que pasan todos igualmente.
  void _irADestinoTrasEntrar() {
    if (ServiceStore.hayPendiente) {
      context.goNamed(ServiceBookingFormPage.routeName);
    } else {
      context.goNamedAuth(HomePageWidget.routeName, context.mounted);
    }
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LoginModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.appversionBackend = await AppVersionTable().queryRows(
        queryFn: (q) => q,
      );
      _model.versionApp2 = await actions.getVersion();
      // Sin esto la pantalla no se redibuja y el pie se queda con el valor de
      // partida: en Android se leía «Version null», porque la rama de abajo
      // para Android está vacía y nadie más provocaba un repintado.
      safeSetState(() {});
      if (isAndroid == true) {
      } else {
        if (_model.appversionBackend?.firstOrNull?.testFlight != true) {
          if (_model.versionApp2 ==
              _model.appversionBackend?.firstOrNull?.versionUsuariosIos) {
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
    });

    _model.emailTextController ??= TextEditingController();
    _model.textFieldFocusNode1 ??= FocusNode();

    _model.passwordTextController ??= TextEditingController();
    _model.textFieldFocusNode2 ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (_isSigningIn) return;
    safeSetState(() => _isSigningIn = true);
    try {
      GoRouter.of(context).prepareAuthEvent();
      final user = await authManager.signInWithEmail(
        context,
        _model.emailTextController.text,
        _model.passwordTextController.text,
      );
      if (user == null || !mounted) return;

      _model.userquery = await UsuariosTable().queryRows(
        queryFn: (q) => q.eqOrNull('id', currentUserUid),
      );
      if (!mounted) return;
      if (_model.userquery?.firstOrNull?.rol == 'usuario') {
        await actions.assignUserTags(currentUserUid);
        if (!mounted) return;
        _irADestinoTrasEntrar();
      } else {
        GoRouter.of(context).prepareAuthEvent();
        await authManager.signOut();
        if (!mounted) return;
        GoRouter.of(context).clearRedirectLocation();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Esta cuenta es de proveedor. Para ofrecer servicios usa la app Talento Hulp.',
              style: TextStyle(
                color: FlutterFlowTheme.of(context).primaryBackground,
              ),
            ),
            duration: const Duration(milliseconds: 4000),
            backgroundColor: FlutterFlowTheme.of(context).error,
          ),
        );
      }
    } finally {
      if (mounted) safeSetState(() => _isSigningIn = false);
    }
  }

  Future<void> _iniciarConGoogle() async {
    GoRouter.of(context).prepareAuthEvent();
    final user = await authManager.signInWithGoogle(context);
    if (user == null || !mounted) return;
    _irADestinoTrasEntrar();
  }

  Future<void> _iniciarConApple() async {
    GoRouter.of(context).prepareAuthEvent();
    final user = await authManager.signInWithApple(context);
    if (user == null || !mounted) return;
    _irADestinoTrasEntrar();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: LoginLayout(
        emailController: _model.emailTextController!,
        emailFocusNode: _model.textFieldFocusNode1!,
        emailValidator:
            _model.emailTextControllerValidator.asValidator(context),
        passwordController: _model.passwordTextController!,
        passwordFocusNode: _model.textFieldFocusNode2!,
        passwordValidator:
            _model.passwordTextControllerValidator.asValidator(context),
        passwordVisible: _model.passwordVisibility,
        signingIn: _isSigningIn,
        onTogglePassword: () => safeSetState(
          () => _model.passwordVisibility = !_model.passwordVisibility,
        ),
        onForgotPassword: () =>
            context.pushNamed(RecuperarcontraseaWidget.routeName),
        onSignIn: _iniciarSesion,
        onRegister: () => context.pushNamed(
          Registro1Widget.routeName,
          extra: <String, dynamic>{
            '__transition_info__': const TransitionInfo(
              hasTransition: true,
              transitionType: PageTransitionType.fade,
              duration: Duration(milliseconds: 500),
            ),
          },
        ),
        onGoogleSignIn: _iniciarConGoogle,
        onAppleSignIn: _iniciarConApple,
        onFacebookSignIn: () => actions.loginWithFacebook(),
        onGuest: () {
          // Como invitado no se agenda: se descarta el servicio recordado.
          ServiceStore.limpiar();
          context.goNamed(HomePageWidget.routeName);
        },
        showApple: isiOS,
        showFacebook: _facebookHabilitado,
        version: _model.versionApp2,
      ),
    );
  }
}
