import '/registro/registro_proveedor_campos.dart';
import '/registro/registro_resumen_ui.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'registro5_model.dart';
export 'registro5_model.dart';

class Registro5Widget extends StatefulWidget {
  const Registro5Widget({super.key});

  static String routeName = 'Registro5';
  static String routePath = '/registro5';

  @override
  State<Registro5Widget> createState() => _Registro5WidgetState();
}

class _Registro5WidgetState extends State<Registro5Widget> {
  late Registro5Model _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => Registro5Model());
    _model.textController1 ??=
        TextEditingController(text: FFAppState().registro.numerodocumento);
    _model.textFieldFocusNode1 ??= FocusNode();
    _model.textController2 ??=
        TextEditingController(text: FFAppState().registro.ciudad);
    _model.textFieldFocusNode2 ??= FocusNode();
    _model.textController3 ??=
        TextEditingController(text: FFAppState().registro.direccion);
    _model.textFieldFocusNode3 ??= FocusNode();
    _model.textController4 ??=
        TextEditingController(text: FFAppState().registro.telefono);
    _model.textFieldFocusNode4 ??= FocusNode();
    _model.textController5 ??=
        TextEditingController(text: FFAppState().registro.correo);
    _model.textFieldFocusNode5 ??= FocusNode();
    _model.textController6 ??=
        TextEditingController(text: FFAppState().registro.anosexp.toString());
    _model.textFieldFocusNode6 ??= FocusNode();
    _model.textController7 ??=
        TextEditingController(text: FFAppState().registro.entidad);
    _model.textFieldFocusNode7 ??= FocusNode();
    _model.textController8 ??=
        TextEditingController(text: FFAppState().registro.tipodecuenta);
    _model.textFieldFocusNode8 ??= FocusNode();
    _model.textController9 ??=
        TextEditingController(text: FFAppState().registro.numerodecuenta);
    _model.textFieldFocusNode9 ??= FocusNode();
    _model.textController10 ??=
        TextEditingController(text: FFAppState().registro.nombretitular);
    _model.textFieldFocusNode10 ??= FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Widget _valor(String texto) => Text(
        texto,
        style: FlutterFlowTheme.of(context).bodyMedium.copyWith(
              color: FlutterFlowTheme.of(context).primaryText,
            ),
      );

  Widget _campo({
    required String etiqueta,
    required TextEditingController? controller,
    required FocusNode? focusNode,
    FormFieldValidator<String>? validator,
  }) =>
      Semantics(
        label: etiqueta,
        child: TextFormField(
          controller: controller,
          focusNode: focusNode,
          readOnly: true,
          maxLines: null,
          decoration: const InputDecoration(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          style: FlutterFlowTheme.of(context).bodyMedium.copyWith(
                color: FlutterFlowTheme.of(context).primaryText,
              ),
          cursorColor: FlutterFlowTheme.of(context).primaryText,
          validator: validator,
        ),
      );

  FilaResumenRegistro _filaCampo(
    String etiqueta,
    TextEditingController? controller,
    FocusNode? focusNode,
    FormFieldValidator<String>? validator, {
    bool separador = true,
  }) =>
      FilaResumenRegistro(
        etiqueta: etiqueta,
        separador: separador,
        valor: _campo(
          etiqueta: etiqueta,
          controller: controller,
          focusNode: focusNode,
          validator: validator,
        ),
      );

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();
    final tema = FlutterFlowTheme.of(context);
    final perfil = FFAppState().registro;
    final redes = perfil.redesSociales.take(2).toList();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: tema.primaryBackground,
        appBar: AppBar(
          backgroundColor: tema.primaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30,
            borderWidth: 1,
            buttonSize: 48,
            icon: Icon(Icons.arrow_back_rounded,
                color: tema.primaryText, size: 24),
            onPressed: () async => context.pop(),
          ),
          title: Text(
            'Registro',
            maxLines: MediaQuery.textScalerOf(context).scale(20) > 20 ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: tema.headlineMedium.override(
              font: GoogleFonts.inter(
                  fontWeight: tema.headlineMedium.fontWeight,
                  fontStyle: tema.headlineMedium.fontStyle),
              color: tema.primaryText,
              fontSize: 20,
              letterSpacing: 0,
              fontWeight: tema.headlineMedium.fontWeight,
              fontStyle: tema.headlineMedium.fontStyle,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Paso 5 · Resumen',
                    style: tema.titleLarge.copyWith(
                        color: tema.primary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(
                    '¡Ya casi terminamos! Revisa tus datos y confirma tu registro.',
                    style: tema.bodyLarge.copyWith(color: tema.secondaryText)),
                EncabezadoResumenRegistro(
                  titulo: 'Datos',
                  editar: () => context.pushNamed(
                    Registro1EditWidget.routeName,
                    extra: <String, dynamic>{
                      '__transition_info__': const TransitionInfo(
                        hasTransition: true,
                        transitionType: PageTransitionType.fade,
                        duration: Duration(milliseconds: 500),
                      ),
                    },
                  ),
                ),
                TarjetaResumenRegistro(children: [
                  Row(
                    children: [
                      ClipOval(
                        child: SizedBox.square(
                          dimension: 80,
                          child: Image.network(
                            valueOrDefault<String>(perfil.foto,
                                'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png'),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: tema.alternate,
                              child: Icon(Icons.person,
                                  size: 40, color: tema.secondaryText),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Nombre Completo',
                                style: tema.bodyMedium
                                    .copyWith(color: tema.secondaryText)),
                            const SizedBox(height: 4),
                            Text(perfil.nombreCompleto,
                                style: tema.titleMedium.copyWith(
                                    color: tema.primary,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilaResumenRegistro(
                      etiqueta: 'Tipo documento',
                      valor: _valor(perfil.tipodocumento)),
                  _filaCampo(
                      'Número de documento',
                      _model.textController1,
                      _model.textFieldFocusNode1,
                      _model.textController1Validator.asValidator(context)),
                  _filaCampo(
                      'Ciudad',
                      _model.textController2,
                      _model.textFieldFocusNode2,
                      _model.textController2Validator.asValidator(context)),
                  _filaCampo(
                      'Dirección',
                      _model.textController3,
                      _model.textFieldFocusNode3,
                      _model.textController3Validator.asValidator(context)),
                  FilaResumenRegistro(etiqueta: 'País', valor: _valor('+57')),
                  _filaCampo(
                      'Teléfono',
                      _model.textController4,
                      _model.textFieldFocusNode4,
                      _model.textController4Validator.asValidator(context)),
                  _filaCampo(
                      'Correo',
                      _model.textController5,
                      _model.textFieldFocusNode5,
                      _model.textController5Validator.asValidator(context)),
                  FilaResumenRegistro(
                    etiqueta: 'Redes sociales',
                    separador: false,
                    valor: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (redes.every((red) => red.trim().isEmpty))
                          _valor('—')
                        else
                          for (final red in redes)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: _valor(red.isEmpty ? '—' : red),
                            ),
                      ],
                    ),
                  ),
                ]),
                EncabezadoResumenRegistro(
                  titulo: 'Experiencia laboral y certificaciones',
                  editar: () => context.pushNamed(
                    Registro2EditWidget.routeName,
                    extra: <String, dynamic>{
                      '__transition_info__': const TransitionInfo(
                        hasTransition: true,
                        transitionType: PageTransitionType.fade,
                      ),
                    },
                  ),
                ),
                TarjetaResumenRegistro(children: [
                  _filaCampo(
                      'Años de experiencia',
                      _model.textController6,
                      _model.textFieldFocusNode6,
                      _model.textController6Validator.asValidator(context),
                      separador: false),
                ]),
                const EncabezadoResumenRegistro(titulo: 'Certificaciones'),
                for (final certificacion
                    in perfil.certificaciones.toList()) ...[
                  TarjetaResumenRegistro(children: [
                    Text('Primera certificación',
                        style:
                            tema.titleSmall.copyWith(color: tema.primaryText)),
                    const SizedBox(height: 8),
                    FilaResumenRegistro(
                        etiqueta: 'Entidad',
                        valor: _valor(certificacion.nombreentidad)),
                    FilaResumenRegistro(
                        etiqueta: 'Título obtenido',
                        valor: _valor(certificacion.titulo)),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await downloadFile(
                            filename: 'Certificación',
                            url: certificacion.linkarchivo);
                      },
                      icon: const Icon(Icons.file_download_outlined),
                      label: const Text('Descargar archivo'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tema.primary,
                        minimumSize: const Size(0, 48),
                        side: BorderSide(color: tema.primary),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                ],
                const EncabezadoResumenRegistro(
                    titulo: 'Referencias laborales'),
                Text('Adjunta aquí la información de tus referencias laborales',
                    style: tema.bodyMedium.copyWith(color: tema.secondaryText)),
                const SizedBox(height: 12),
                for (final referencia in perfil.referencias.toList()) ...[
                  TarjetaResumenRegistro(children: [
                    Text('Primera referencia',
                        style:
                            tema.titleSmall.copyWith(color: tema.primaryText)),
                    const SizedBox(height: 8),
                    FilaResumenRegistro(
                        etiqueta: 'Nombre', valor: _valor(referencia.nombres)),
                    FilaResumenRegistro(
                        etiqueta: 'Teléfono',
                        valor: _valor(referencia.telefono)),
                    FilaResumenRegistro(
                        etiqueta: 'Relación',
                        valor: _valor(referencia.relacion),
                        separador: false),
                  ]),
                  const SizedBox(height: 12),
                ],
                EncabezadoResumenRegistro(
                  titulo: 'Información de facturación',
                  editar: () => context.pushNamed(
                    Registro3EditWidget.routeName,
                    extra: <String, dynamic>{
                      '__transition_info__': const TransitionInfo(
                        hasTransition: true,
                        transitionType: PageTransitionType.fade,
                        duration: Duration(milliseconds: 500),
                      ),
                    },
                  ),
                ),
                TarjetaResumenRegistro(children: [
                  _filaCampo(
                      'Entidad',
                      _model.textController7,
                      _model.textFieldFocusNode7,
                      _model.textController7Validator.asValidator(context)),
                  _filaCampo(
                      'Tipo de cuenta',
                      _model.textController8,
                      _model.textFieldFocusNode8,
                      _model.textController8Validator.asValidator(context)),
                  _filaCampo(
                      'Número de cuenta',
                      _model.textController9,
                      _model.textFieldFocusNode9,
                      _model.textController9Validator.asValidator(context)),
                  _filaCampo(
                      'Nombre titular',
                      _model.textController10,
                      _model.textFieldFocusNode10,
                      _model.textController10Validator.asValidator(context),
                      separador: false),
                ]),
                const SizedBox(height: 24),
                ResumenRegistroProveedor(
                    datos: FFAppState().registroProveedorDatos,
                    tipo: perfil.tipodocumento),
                const SizedBox(height: 24),
                FFButtonWidget(
                  onPressed: () async {
                    context.pushNamed(
                      Registro6Widget.routeName,
                      extra: <String, dynamic>{
                        '__transition_info__': const TransitionInfo(
                          hasTransition: true,
                          transitionType: PageTransitionType.fade,
                          duration: Duration(milliseconds: 500),
                        ),
                      },
                    );
                  },
                  text: 'Finalizar registro',
                  options: FFButtonOptions(
                    width: MediaQuery.sizeOf(context).width,
                    height: 48,
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                    iconPadding:
                        const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
                    color: tema.primary,
                    textStyle: tema.titleSmall.override(
                      font: GoogleFonts.inter(
                          fontWeight: FontWeight.w500,
                          fontStyle: tema.titleSmall.fontStyle),
                      color: tema.primaryBackground,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w500,
                      fontStyle: tema.titleSmall.fontStyle,
                    ),
                    elevation: 0,
                    borderRadius: BorderRadius.circular(12),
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
