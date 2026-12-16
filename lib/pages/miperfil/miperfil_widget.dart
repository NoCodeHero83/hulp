import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/components/men_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import '/index.dart';
import '/pages/proveedores/alert_cerrarsesion/alert_cerrarsesion_widget.dart';
import 'package:flutter/material.dart';
import 'miperfil_model.dart';
export 'miperfil_model.dart';

class MiperfilWidget extends StatefulWidget {
  const MiperfilWidget({super.key});

  static String routeName = 'Miperfil';
  static String routePath = '/miperfil';

  @override
  State<MiperfilWidget> createState() => _MiperfilWidgetState();
}

class _MiperfilWidgetState extends State<MiperfilWidget> {
  late MiperfilModel _model;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MiperfilModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _abrirConTransicion(String ruta) {
    context.pushNamed(
      ruta,
      extra: const <String, dynamic>{
        '__transition_info__': TransitionInfo(
          hasTransition: true,
          transitionType: PageTransitionType.fade,
          duration: Duration(milliseconds: 500),
        ),
      },
    );
  }

  void _confirmarCierreSesion() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      builder: (context) => Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: const AlertCerrarsesionWidget(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: HulpColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        foregroundColor: FlutterFlowTheme.of(context).primaryText,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Cuenta',
          style: HulpTextStyles.header.copyWith(
            color: HulpColors.textPrimary,
          ),
        ),
        shape: const Border(
          bottom: BorderSide(color: HulpColors.border),
        ),
      ),
      bottomNavigationBar: wrapWithModel(
        model: _model.menModel,
        updateCallback: () => safeSetState(() {}),
        child: const MenWidget(index: 3),
      ),
      body: FutureBuilder<List<UsuariosRow>>(
        future: _model.containerSupabaseFuture ??=
            UsuariosTable().querySingleRow(
          queryFn: (query) => query.eqOrNull('id', currentUserUid),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _CuentaSkeleton();
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No pudimos cargar los datos de tu cuenta.',
                  textAlign: TextAlign.center,
                  style: HulpTextStyles.body,
                ),
              ),
            );
          }

          final usuario = snapshot.data?.firstOrNull;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SafeArea(
                top: false,
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _IdentidadCuenta(usuario: usuario),
                      const SizedBox(height: 16),
                      _SeccionCuenta(
                        titulo: 'Perfil',
                        opciones: [
                          _OpcionCuenta(
                            icono: Icons.badge_outlined,
                            texto: 'Datos personales',
                            alTocar: () => _abrirConTransicion(
                              DatospersonalesWidget.routeName,
                            ),
                          ),
                          _OpcionCuenta(
                            icono: Icons.handshake_outlined,
                            texto: 'Contrato base',
                            alTocar: () => _abrirConTransicion(
                              ContratoBaseWidget.routeName,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _SeccionCuenta(
                        titulo: 'Seguridad',
                        opciones: [
                          _OpcionCuenta(
                            icono: Icons.lock_outline_rounded,
                            texto: 'Cambiar contraseña',
                            alTocar: () => _abrirConTransicion(
                              CambiarContrasenaWidget.routeName,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _SeccionCuenta(
                        titulo: 'Información legal',
                        opciones: [
                          _OpcionCuenta(
                            icono: Icons.description_outlined,
                            texto: 'Términos y condiciones',
                            alTocar: () => _abrirConTransicion(
                              TerminosycondicionesWidget.routeName,
                            ),
                          ),
                          _OpcionCuenta(
                            icono: Icons.verified_user_outlined,
                            texto: 'Políticas de privacidad',
                            alTocar: () => _abrirConTransicion(
                              PoliticasDePrivacidadWidget.routeName,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _TarjetaCuenta(
                        child: _OpcionCuenta(
                          icono: Icons.delete_outline_rounded,
                          texto: 'Eliminar cuenta',
                          color: HulpColors.error,
                          alTocar: () => context.pushNamed(
                            DesactivarCuentaWidget.routeName,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _confirmarCierreSesion,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Cerrar sesión'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          textStyle: HulpTextStyles.primaryAction,
                          foregroundColor: HulpColors.error,
                          side: const BorderSide(color: HulpColors.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CuentaSkeleton extends StatefulWidget {
  const _CuentaSkeleton();

  @override
  State<_CuentaSkeleton> createState() => _CuentaSkeletonState();
}

class _CuentaSkeletonState extends State<_CuentaSkeleton>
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

  Widget _seccion(double anchoTitulo, int cantidadFilas) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: _BarraSkeleton(width: anchoTitulo, height: 18),
        ),
        _TarjetaCuenta(
          child: Column(
            children: List.generate(
              cantidadFilas * 2 - 1,
              (index) => index.isOdd
                  ? const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 12,
                      endIndent: 12,
                      color: HulpColors.border,
                    )
                  : const _FilaCuentaSkeleton(),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SafeArea(
          top: false,
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: AnimatedBuilder(
              animation: _animacion,
              builder: (context, child) => Opacity(
                opacity: 0.55 + (_animacion.value * 0.3),
                child: child,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: HulpColors.brandSoft,
                            border: Border.all(
                              color: HulpColors.border,
                              width: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const _BarraSkeleton(width: 154, height: 22),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _seccion(68, 2),
                  const SizedBox(height: 14),
                  _seccion(82, 1),
                  const SizedBox(height: 14),
                  _seccion(132, 2),
                  const SizedBox(height: 14),
                  const _TarjetaCuenta(child: _FilaCuentaSkeleton()),
                  const SizedBox(height: 12),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: HulpColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: HulpColors.border),
                    ),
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

class _FilaCuentaSkeleton extends StatelessWidget {
  const _FilaCuentaSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            const _BarraSkeleton(width: 24, height: 24, radius: 7),
            const SizedBox(width: 12),
            const Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _BarraSkeleton(width: 142, height: 15),
              ),
            ),
            const _BarraSkeleton(width: 18, height: 18, radius: 9),
          ],
        ),
      ),
    );
  }
}

class _BarraSkeleton extends StatelessWidget {
  const _BarraSkeleton({
    required this.width,
    required this.height,
    this.radius = 6,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: HulpColors.border,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _IdentidadCuenta extends StatelessWidget {
  const _IdentidadCuenta({required this.usuario});

  final UsuariosRow? usuario;

  @override
  Widget build(BuildContext context) {
    final nombre = [usuario?.nombres, usuario?.apellidos]
        .whereType<String>()
        .map((parte) => parte.trim())
        .where((parte) => parte.isNotEmpty)
        .join(' ');
    final foto = usuario?.fotoPerfilUrl?.trim();
    const avatarVacio = ColoredBox(
      color: HulpColors.brandSoft,
      child: Center(
        child: Icon(
          Icons.person_outline_rounded,
          color: HulpColors.brand,
          size: 44,
        ),
      ),
    );

    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: HulpColors.borderStrong, width: 2),
          ),
          child: ClipOval(
            child: SizedBox.square(
              dimension: 92,
              child: foto == null || foto.isEmpty
                  ? avatarVacio
                  : Image.network(
                      foto,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      frameBuilder: (_, child, frame, __) =>
                          frame == null ? avatarVacio : child,
                      errorBuilder: (_, __, ___) => avatarVacio,
                    ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          nombre.isEmpty ? 'Mi perfil' : nombre,
          textAlign: TextAlign.center,
          style: HulpTextStyles.inter(
            22,
            weight: FontWeight.w700,
            color: HulpColors.brand,
          ),
        ),
      ],
    );
  }
}

class _SeccionCuenta extends StatelessWidget {
  const _SeccionCuenta({required this.titulo, required this.opciones});

  final String titulo;
  final List<Widget> opciones;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Semantics(
            header: true,
            child: Text(titulo, style: HulpTextStyles.section),
          ),
        ),
        _TarjetaCuenta(
          child: Column(
            children: opciones.divide(
              const Divider(
                height: 1,
                thickness: 1,
                indent: 12,
                endIndent: 12,
                color: HulpColors.border,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TarjetaCuenta extends StatelessWidget {
  const _TarjetaCuenta({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HulpColors.surface,
      elevation: 1,
      shadowColor: const Color(0x201C2029),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: HulpColors.border),
      ),
      child: child,
    );
  }
}

class _OpcionCuenta extends StatelessWidget {
  const _OpcionCuenta({
    required this.icono,
    required this.texto,
    required this.alTocar,
    this.color = HulpColors.brand,
  });

  final IconData icono;
  final String texto;
  final VoidCallback alTocar;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: alTocar,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      minTileHeight: 50,
      minVerticalPadding: 9,
      minLeadingWidth: 24,
      horizontalTitleGap: 12,
      leading: Icon(icono, color: color),
      title: Text(
        texto,
        style: HulpTextStyles.input.copyWith(
          fontWeight: FontWeight.w500,
          color: color == HulpColors.error ? color : HulpColors.textPrimary,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: HulpColors.textMuted,
      ),
    );
  }
}
