import '/flutter_flow/nombre_completo.dart';
import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/components/nueva_version_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'login_layout.dart';
import 'login_model.dart';
export 'login_model.dart';

class LoginWidget extends StatefulWidget {
  const LoginWidget({super.key});

  static String routeName = 'Login';
  static String routePath = '/login';

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  late LoginModel _model;
  bool _loginLoading = false;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LoginModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (FFDevEnvironmentValues().isProduction) {
        _model.versionDb = await AppVersionTable().queryRows(
          queryFn: (q) => q,
        );
        _model.appVersion = await actions.getVersion();
        if (isAndroid == true) {
          if (_model.appVersion !=
              _model.versionDb?.firstOrNull?.versionProveedores) {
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
          }
        } else {
          if (_model.versionDb?.firstOrNull?.testFlight != true) {
            if (_model.appVersion ==
                _model.versionDb?.firstOrNull?.versionProveedoresIos) {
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

    _model.correoTextController ??= TextEditingController();
    _model.correoFocusNode ??= FocusNode();

    _model.passwordTextController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  void _showLoginError(String mensaje) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: TextStyle(
            color: FlutterFlowTheme.of(context).primaryBackground,
          ),
        ),
        duration: Duration(milliseconds: 4000),
        backgroundColor: FlutterFlowTheme.of(context).error,
      ),
    );
  }

  /// Inicia sesión con Apple. Si la cuenta ya tiene perfil de proveedor entra
  /// como siempre; si no existe todavía, arranca el asistente de registro con
  /// los datos que Apple haya entregado.
  Future<void> _signInWithApple() async {
    safeSetState(() => _model.appleLoading = true);
    try {
      GoRouter.of(context).prepareAuthEvent();

      final user = await authManager.signInWithApple(context);
      // null = cancelado por la persona o error ya notificado por el manager.
      if (user == null) {
        return;
      }

      _model.appleUserQuery = await UsuariosTable().queryRows(
        queryFn: (q) => q.eqOrNull(
          'id',
          currentUserUid,
        ),
      );
      if (!mounted) return;

      final perfil = _model.appleUserQuery?.firstOrNull;

      if (perfil == null) {
        // Cuenta de Apple nueva: no hay perfil en `usuarios` todavía.
        final metadata =
            SupaFlow.client.auth.currentUser?.userMetadata ?? const {};
        // Con "Ocultar mi correo" Apple entrega un alias @privaterelay que no
        // sirve para contactar al talento: se deja el campo vacío para que
        // escriba uno real en el registro.
        final correoApple = currentUserEmail;
        final correoUtilizable =
            correoApple.toLowerCase().endsWith('@privaterelay.appleid.com')
                ? ''
                : correoApple;

        FFAppState().registroExterno = true;
        FFAppState().reiniciarRegistroProveedor();
        FFAppState().updateRegistroStruct((registro) {
          registro.nombreCompleto = nombreCompletoDePerfil(
            metadata['full_name']?.toString() ?? metadata['name']?.toString(),
            metadata['given_name']?.toString(),
            metadata['family_name']?.toString(),
          );
          registro.correo = correoUtilizable;
        });

        context.pushNamed(Registro1Widget.routeName);
        return;
      }

      if (perfil.rol == 'proveedor') {
        context.goNamedAuth(SplashLoginWidget.routeName, context.mounted);
      } else {
        GoRouter.of(context).prepareAuthEvent();
        await authManager.signOut();
        GoRouter.of(context).clearRedirectLocation();

        if (!mounted) return;
        _showLoginError('El usuario no pertenece a Hulp Talentos');
      }
    } catch (e) {
      if (mounted) {
        _showLoginError('No se pudo iniciar sesión con Apple');
      }
    } finally {
      if (mounted) {
        safeSetState(() => _model.appleLoading = false);
      }
    }
  }

  Future<void> _signInWithEmail() async {
    if (_loginLoading || !(_model.formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    safeSetState(() => _loginLoading = true);
    try {
      GoRouter.of(context).prepareAuthEvent();
      final user = await authManager.signInWithEmail(
        context,
        _model.correoTextController.text,
        _model.passwordTextController.text,
      );
      if (!mounted || user == null) return;

      _model.userquery = await UsuariosTable().queryRows(
        queryFn: (q) => q.eqOrNull('id', currentUserUid),
      );
      if (!mounted) return;

      if (_model.userquery?.firstOrNull?.rol == 'proveedor') {
        context.goNamedAuth(SplashLoginWidget.routeName, context.mounted);
      } else {
        GoRouter.of(context).prepareAuthEvent();
        await authManager.signOut();
        GoRouter.of(context).clearRedirectLocation();
        if (mounted) {
          _showLoginError('El usuario no pertenece a Hulp Talentos');
        }
      }
    } finally {
      if (mounted) safeSetState(() => _loginLoading = false);
    }
  }

  void _openPasswordRecovery() {
    context.pushNamed(
      RecuperarcontraseaWidget.routeName,
      extra: <String, dynamic>{
        '__transition_info__': const TransitionInfo(
          hasTransition: true,
          transitionType: PageTransitionType.fade,
          duration: Duration(milliseconds: 500),
        ),
      },
    );
  }

  void _openRegistration() {
    // Un registro normal no debe heredar un registro con Apple incompleto.
    FFAppState().registroExterno = false;
    FFAppState().reiniciarRegistroProveedor();
    context.pushNamed(Registro1Widget.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: LoginLayout(
        formKey: _model.formKey,
        correoController: _model.correoTextController!,
        correoFocusNode: _model.correoFocusNode!,
        correoValidator:
            _model.correoTextControllerValidator.asValidator(context),
        passwordController: _model.passwordTextController!,
        passwordFocusNode: _model.textFieldFocusNode!,
        passwordValidator:
            _model.passwordTextControllerValidator.asValidator(context),
        passwordVisible: _model.passwordVisibility,
        onTogglePassword: () => safeSetState(
          () => _model.passwordVisibility = !_model.passwordVisibility,
        ),
        onForgotPassword: _openPasswordRecovery,
        onSignIn: _signInWithEmail,
        onRegister: _openRegistration,
        onAppleSignIn: _signInWithApple,
        appleLoading: _model.appleLoading,
        loginLoading: _loginLoading,
        showAppleSignIn: isiOS,
      ),
    );
  }
}
