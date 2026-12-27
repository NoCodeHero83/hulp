import '/flutter_flow/nombre_completo.dart';
import '/registro/registro_proveedor_campos.dart';
import '/registro/registro_proveedor_datos.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/tipo_documento.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'registro1_model.dart';
export 'registro1_model.dart';

class Registro1Widget extends StatefulWidget {
  const Registro1Widget({super.key});

  static String routeName = 'Registro1';
  static String routePath = '/registro1';

  @override
  State<Registro1Widget> createState() => _Registro1WidgetState();
}

class _Registro1WidgetState extends State<Registro1Widget> {
  late Registro1Model _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => Registro1Model());
    _model.dropdownTypeDocumentValue =
        tipoDocumentoInicialRegistro(FFAppState().registro.tipodocumento);

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await _model.cargarCiudades();
      safeSetState(() {});
      if (FFAppState().registro.redesSociales.length < 2) {
        FFAppState().updateRegistroStruct(
          (e) => e
            ..updateRedesSociales(
              (e) => e.add(''),
            ),
        );
        FFAppState().update(() {});
        FFAppState().updateRegistroStruct(
          (e) => e
            ..updateRedesSociales(
              (e) => e.add(''),
            ),
        );
        FFAppState().update(() {});
      }
    });

    _model.nameTextController ??=
        TextEditingController(text: FFAppState().registro.nombreCompleto);
    _model.nameFocusNode ??= FocusNode();

    _model.inputnNumberDocumentTextController ??=
        TextEditingController(text: FFAppState().registro.numerodocumento);
    _model.inputnNumberDocumentFocusNode ??= FocusNode();

    _model.inputPhoneNumberTextController ??=
        TextEditingController(text: FFAppState().registro.telefono);
    _model.inputPhoneNumberFocusNode ??= FocusNode();

    _model.direccionTextController ??=
        TextEditingController(text: FFAppState().registro.direccion);
    _model.direccionFocusNode ??= FocusNode();

    _model.inputEmailTextController ??=
        TextEditingController(text: FFAppState().registro.correo);
    _model.inputEmailFocusNode ??= FocusNode();

    _model.red1TextController ??= TextEditingController(
        text: FFAppState().registro.redesSociales.elementAtOrNull(0));
    _model.red1FocusNode ??= FocusNode();

    _model.red2TextController ??= TextEditingController(
        text: FFAppState().registro.redesSociales.elementAtOrNull(0));
    _model.red2FocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 48.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primaryText,
              size: 24.0,
            ),
            onPressed: () async {
              context.pop();
            },
          ),
          title: Text(
            'Registro',
            maxLines: MediaQuery.textScalerOf(context).scale(20) > 20 ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: FlutterFlowTheme.of(context).headlineMedium.override(
                  font: GoogleFonts.inter(
                    fontWeight:
                        FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                  ),
                  color: FlutterFlowTheme.of(context).primaryText,
                  fontSize: 20.0,
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                  fontStyle:
                      FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                ),
          ),
          actions: [],
          centerTitle: true,
          elevation: 0,
        ),
        body: SafeArea(
          // Reserva el hueco de la barra de navegacion del movil:
          // sin esto el boton de abajo queda debajo de los botones
          // del sistema y no se puede pulsar bien.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Form(
                  key: _model.formKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(16.0, 16.0, 16.0, 0.0),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: AlignmentDirectional(-1.0, 0.0),
                            child: Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  0.0, 0.0, 0.0, 0.0),
                              child: RichText(
                                textScaler: MediaQuery.of(context).textScaler,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Paso 1 · Datos personales',
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight: FontWeight.w600,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            fontSize: 20.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                    TextSpan(
                                      text: '',
                                      style: TextStyle(
                                        color: Color(0xFF7C766C),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20.0,
                                      ),
                                    )
                                  ],
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        font: GoogleFonts.inter(
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontStyle,
                                        ),
                                        color: FlutterFlowTheme.of(context)
                                            .confianza,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontStyle,
                                      ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: FotoPerfilRegistroProveedor(
                              url: FFAppState().registro.foto.isNotEmpty
                                  ? FFAppState().registro.foto
                                  : _model.uploadedFileUrl_perfil2,
                              cargando: _model.isDataUploading_perfil2,
                              agregar: () async {
                                final selectedMedia =
                                    await selectMediaWithSourceBottomSheet(
                                  context: context,
                                  storageFolderPath: 'perfil',
                                  allowPhoto: true,
                                );
                                if (selectedMedia != null &&
                                    selectedMedia.every((m) =>
                                        validateFileFormat(
                                            m.storagePath, context))) {
                                  safeSetState(() =>
                                      _model.isDataUploading_perfil2 = true);
                                  var selectedUploadedFiles =
                                      <FFUploadedFile>[];

                                  var downloadUrls = <String>[];
                                  try {
                                    showUploadMessage(
                                      context,
                                      'Cargando foto...',
                                      showLoading: true,
                                    );
                                    selectedUploadedFiles = selectedMedia
                                        .map((m) => FFUploadedFile(
                                              name:
                                                  m.storagePath.split('/').last,
                                              bytes: m.bytes,
                                              height: m.dimensions?.height,
                                              width: m.dimensions?.width,
                                              blurHash: m.blurHash,
                                              originalFilename:
                                                  m.originalFilename,
                                            ))
                                        .toList();

                                    downloadUrls =
                                        await uploadSupabaseStorageFiles(
                                      bucketName: 'fotosperfil',
                                      selectedFiles: selectedMedia,
                                    );
                                  } finally {
                                    ScaffoldMessenger.of(context)
                                        .hideCurrentSnackBar();
                                    _model.isDataUploading_perfil2 = false;
                                  }
                                  if (selectedUploadedFiles.length ==
                                          selectedMedia.length &&
                                      downloadUrls.length ==
                                          selectedMedia.length) {
                                    safeSetState(() {
                                      _model.uploadedLocalFile_perfil2 =
                                          selectedUploadedFiles.first;
                                      _model.uploadedFileUrl_perfil2 =
                                          downloadUrls.first;
                                      FFAppState().registro.foto =
                                          _model.uploadedFileUrl_perfil2;
                                    });
                                    showUploadMessage(context, 'Foto cargada.');
                                  } else {
                                    safeSetState(() {});
                                    showUploadMessage(
                                        context, 'No se pudo cargar la foto.');
                                    return;
                                  }
                                }
                              },
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 14.0, 0.0, 0.0),
                            child: CampoTextoRegistroProveedor(
                              estiloRegistro: true,
                              titulo: 'Nombre completo *',
                              pista: 'Ej. Laura Gómez Rojas',
                              controller: _model.nameTextController,
                              focusNode: _model.nameFocusNode,
                              validator: _model.nameTextControllerValidator
                                  .asValidator(context),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 16.0, 0.0, 0.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Align(
                                        alignment:
                                            AlignmentDirectional(-1.0, 0.0),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  10.0, 0.0, 0.0, 0.0),
                                          child: Text(
                                            'Tipo documento *',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  font: GoogleFonts.inter(
                                                    fontWeight:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontWeight,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontStyle,
                                                  ),
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .secondaryText,
                                                  letterSpacing: 0.0,
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                          ),
                                        ),
                                      ),
                                      Align(
                                        alignment:
                                            AlignmentDirectional(-1.0, 0.0),
                                        child: FlutterFlowDropDown<String>(
                                          controller: _model
                                                  .dropdownTypeDocumentValueController ??=
                                              FormFieldController<String>(
                                            _model.dropdownTypeDocumentValue,
                                          ),
                                          options: [
                                            'Cédula de ciudadanía',
                                            'Cédula de extranjería',
                                            'Pasaporte',
                                            'NIT',
                                            'PPT'
                                          ],
                                          onChanged: (val) => safeSetState(() {
                                            _model.dropdownTypeDocumentValue =
                                                val;
                                          }),
                                          width: 200.0,
                                          height: 48.0,
                                          textStyle: FlutterFlowTheme.of(
                                                  context)
                                              .bodyMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                fontSize: 16.0,
                                                letterSpacing: 0.0,
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontStyle,
                                              ),
                                          hintText: 'Selecciona',
                                          icon: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: FlutterFlowTheme.of(context)
                                                .accent3,
                                            size: 24.0,
                                          ),
                                          fillColor: Color(0xFFFBFAF9),
                                          elevation: 2.0,
                                          borderColor:
                                              FlutterFlowTheme.of(context)
                                                  .bordesTextField,
                                          borderWidth: 1.0,
                                          borderRadius: 12.0,
                                          margin:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  12.0, 0.0, 12.0, 0.0),
                                          hidesUnderline: true,
                                          isOverButton: false,
                                          isSearchable: false,
                                          isMultiSelect: false,
                                          labelText: '',
                                          labelTextStyle: FlutterFlowTheme.of(
                                                  context)
                                              .labelMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                                letterSpacing: 0.0,
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontStyle,
                                              ),
                                        ),
                                      ),
                                    ].divide(SizedBox(height: 4.0)),
                                  ),
                                ),
                                Expanded(
                                  child: Align(
                                    alignment: AlignmentDirectional(-1.0, 0.0),
                                    child: Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          1.0,
                                      child: CampoTextoRegistroProveedor(
                                        estiloRegistro: true,
                                        titulo: 'Número de documento *',
                                        pista: _model
                                                    .dropdownTypeDocumentValue ==
                                                'Pasaporte'
                                            ? 'Ej. AB12345'
                                            : _model.dropdownTypeDocumentValue ==
                                                    'NIT'
                                                ? 'Ej. 900123456 o 9001234567'
                                                : _model.dropdownTypeDocumentValue ==
                                                        'PPT'
                                                    ? 'Ej. 12345678'
                                                    : 'Ej. 1234567890',
                                        controller: _model
                                            .inputnNumberDocumentTextController,
                                        focusNode: _model
                                            .inputnNumberDocumentFocusNode,
                                        validator: _model
                                            .inputnNumberDocumentTextControllerValidator
                                            .asValidator(context),
                                        teclado:
                                            _model.dropdownTypeDocumentValue ==
                                                    'Pasaporte'
                                                ? TextInputType.text
                                                : TextInputType.number,
                                        capitalizacion:
                                            _model.dropdownTypeDocumentValue ==
                                                    'Pasaporte'
                                                ? TextCapitalization.characters
                                                : TextCapitalization.none,
                                        documento: true,
                                        soloLetrasYNumeros:
                                            numeroDocumentoRegistroAlfanumerico(
                                          _model.dropdownTypeDocumentValue,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ].divide(SizedBox(width: 16.0)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          IdentidadRegistroProveedor(
                            datos: FFAppState().registroProveedorDatos,
                            tipoDocumento: _model.dropdownTypeDocumentValue,
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 14.0, 0.0, 0.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: AlignmentDirectional(-1.0, 0.0),
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        15.0, 0.0, 0.0, 0.0),
                                    child: Text(
                                      'Ciudad *',
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.inter(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryText,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: AlignmentDirectional(0.0, 0.0),
                                  child: FlutterFlowDropDown<String>(
                                    controller:
                                        _model.dropdownCiudadValueController ??=
                                            FormFieldController<String>(
                                      _model.dropdownCiudadValue ??=
                                          FFAppState().registro.ciudad,
                                    ),
                                    // Antes era una lista escrita a mano con seis
                                    // ciudades sin tildes («Bogota», «Jamundi»)
                                    // que no cruzaban con las que usan la app de
                                    // Usuarios y el admin al crear una solicitud.
                                    options: _model.ciudades,
                                    onChanged: (val) => safeSetState(
                                        () => _model.dropdownCiudadValue = val),
                                    width:
                                        MediaQuery.sizeOf(context).width * 1.0,
                                    height: 48.0,
                                    textStyle: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .override(
                                          font: GoogleFonts.inter(
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                          ),
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryText,
                                          fontSize: 16.0,
                                          letterSpacing: 0.0,
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontStyle,
                                        ),
                                    hintText: 'Selecciona',
                                    icon: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color:
                                          FlutterFlowTheme.of(context).accent3,
                                      size: 24.0,
                                    ),
                                    fillColor: Color(0xFFFBFAF9),
                                    elevation: 2.0,
                                    borderColor: FlutterFlowTheme.of(context)
                                        .bordesTextField,
                                    borderWidth: 1.0,
                                    borderRadius: 12.0,
                                    margin: EdgeInsetsDirectional.fromSTEB(
                                        12.0, 0.0, 12.0, 0.0),
                                    hidesUnderline: true,
                                    isOverButton: false,
                                    isSearchable: false,
                                    isMultiSelect: false,
                                    labelText: '',
                                    labelTextStyle: FlutterFlowTheme.of(context)
                                        .labelMedium
                                        .override(
                                          font: GoogleFonts.inter(
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelMedium
                                                    .fontStyle,
                                          ),
                                          letterSpacing: 0.0,
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .labelMedium
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .labelMedium
                                                  .fontStyle,
                                        ),
                                  ),
                                ),
                              ].divide(SizedBox(height: 4.0)),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 16.0, 0.0, 0.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Align(
                                        alignment:
                                            AlignmentDirectional(-1.0, 0.0),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  15.0, 0.0, 0.0, 0.0),
                                          child: Text(
                                            'País *',
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  font: GoogleFonts.inter(
                                                    fontWeight:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontWeight,
                                                    fontStyle:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMedium
                                                            .fontStyle,
                                                  ),
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .secondaryText,
                                                  letterSpacing: 0.0,
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                          ),
                                        ),
                                      ),
                                      Align(
                                        alignment:
                                            AlignmentDirectional(-1.0, 0.0),
                                        child: FlutterFlowDropDown<String>(
                                          controller: _model
                                                  .dropdownCountryValueController ??=
                                              FormFieldController<String>(
                                            // Solo se opera en Colombia: el
                                            // unico valor viene elegido de
                                            // serie en vez de obligar a
                                            // desplegar para elegirlo.
                                            _model.dropdownCountryValue ??=
                                                FFAppState()
                                                        .registro
                                                        .pais
                                                        .isNotEmpty
                                                    ? FFAppState().registro.pais
                                                    : '+57',
                                          ),
                                          options: ['+57'],
                                          onChanged: (val) => safeSetState(() =>
                                              _model.dropdownCountryValue =
                                                  val),
                                          height: 48.0,
                                          textStyle: FlutterFlowTheme.of(
                                                  context)
                                              .bodyMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodyMedium
                                                          .fontStyle,
                                                ),
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                fontSize: 16.0,
                                                letterSpacing: 0.0,
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontStyle,
                                              ),
                                          hintText: 'Selecciona',
                                          icon: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: FlutterFlowTheme.of(context)
                                                .accent3,
                                            size: 24.0,
                                          ),
                                          fillColor: Color(0xFFFBFAF9),
                                          elevation: 2.0,
                                          borderColor:
                                              FlutterFlowTheme.of(context)
                                                  .bordesTextField,
                                          borderWidth: 1.0,
                                          borderRadius: 12.0,
                                          margin:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  12.0, 0.0, 12.0, 0.0),
                                          hidesUnderline: true,
                                          isOverButton: false,
                                          isSearchable: false,
                                          isMultiSelect: false,
                                          labelText: '',
                                          labelTextStyle: FlutterFlowTheme.of(
                                                  context)
                                              .labelMedium
                                              .override(
                                                font: GoogleFonts.inter(
                                                  fontWeight:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontWeight,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMedium
                                                          .fontStyle,
                                                ),
                                                letterSpacing: 0.0,
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontStyle,
                                              ),
                                        ),
                                      ),
                                    ].divide(SizedBox(height: 4.0)),
                                  ),
                                ),
                                Expanded(
                                  child: Align(
                                    alignment: AlignmentDirectional(-1.0, 0.0),
                                    child: CampoTextoRegistroProveedor(
                                      estiloRegistro: true,
                                      titulo: 'Teléfono *',
                                      pista: 'Ej. 3001234567',
                                      controller:
                                          _model.inputPhoneNumberTextController,
                                      focusNode:
                                          _model.inputPhoneNumberFocusNode,
                                      validator: _model
                                          .inputPhoneNumberTextControllerValidator
                                          .asValidator(context),
                                      teclado: TextInputType.number,
                                      maximoDigitos: 10,
                                    ),
                                  ),
                                ),
                              ].divide(SizedBox(width: 16.0)),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional(0.0, 0.0),
                            child: Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  0.0, 14.0, 0.0, 0.0),
                              child: Container(
                                width: MediaQuery.sizeOf(context).width * 1.0,
                                child: CampoTextoRegistroProveedor(
                                  estiloRegistro: true,
                                  titulo: 'Dirección *',
                                  pista: 'Ej. Calle 45 # 10-20',
                                  controller: _model.direccionTextController,
                                  focusNode: _model.direccionFocusNode,
                                  validator: _model
                                      .direccionTextControllerValidator
                                      .asValidator(context),
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional(0.0, 0.0),
                            child: Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                  0.0, 14.0, 0.0, 0.0),
                              child: Container(
                                width: MediaQuery.sizeOf(context).width * 1.0,
                                child: CampoTextoRegistroProveedor(
                                  estiloRegistro: true,
                                  titulo: 'Correo *',
                                  pista: 'Ej. laura@example.com',
                                  controller: _model.inputEmailTextController,
                                  focusNode: _model.inputEmailFocusNode,
                                  validator: _model
                                      .inputEmailTextControllerValidator
                                      .asValidator(context),
                                  teclado: TextInputType.emailAddress,
                                  // Apple fija el correo salvo si comparte un alias.
                                  soloLectura: FFAppState().registroExterno &&
                                      _model.inputEmailTextController.text
                                          .isNotEmpty,
                                  ayuda: FFAppState().registroExterno &&
                                          _model.inputEmailTextController.text
                                              .isEmpty
                                      ? 'Necesitamos un correo real para verificar tu perfil'
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          if (_model.emailExist == true)
                            Align(
                              alignment: AlignmentDirectional(-1.0, 0.0),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    15.0, 2.0, 0.0, 0.0),
                                child: Text(
                                  'Ya existe una cuenta con este correo electrónico.',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        font: GoogleFonts.inter(
                                          fontWeight:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontWeight,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium
                                                  .fontStyle,
                                        ),
                                        color:
                                            FlutterFlowTheme.of(context).error,
                                        fontSize: 12.0,
                                        letterSpacing: 0.0,
                                        fontWeight: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontWeight,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .fontStyle,
                                      ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          EmergenciaRegistroProveedor(
                              datos: FFAppState().registroProveedorDatos),
                          const SizedBox(height: 16),
                          ExpansionTile(
                            tilePadding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            childrenPadding:
                                const EdgeInsets.fromLTRB(14, 0, 14, 12),
                            backgroundColor: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            collapsedBackgroundColor:
                                FlutterFlowTheme.of(context)
                                    .secondaryBackground,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(
                                  color: FlutterFlowTheme.of(context)
                                      .bordesTextField),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            collapsedShape: RoundedRectangleBorder(
                              side: BorderSide(
                                  color: FlutterFlowTheme.of(context)
                                      .bordesTextField),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            initiallyExpanded:
                                _model.red1TextController.text.isNotEmpty ||
                                    _model.red2TextController.text.isNotEmpty,
                            maintainState: true,
                            title: Text('Redes sociales (opcional)',
                                style:
                                    FlutterFlowTheme.of(context).labelMedium),
                            children: [
                              CampoTextoRegistroProveedor(
                                estiloRegistro: true,
                                titulo: 'Primera red social',
                                pista: 'Ej. @tuusuario',
                                controller: _model.red1TextController,
                                focusNode: _model.red1FocusNode,
                                validator: _model.red1TextControllerValidator
                                    .asValidator(context),
                              ),
                              const SizedBox(height: 12),
                              CampoTextoRegistroProveedor(
                                estiloRegistro: true,
                                titulo: 'Segunda red social',
                                pista: 'Ej. facebook.com/tuusuario',
                                controller: _model.red2TextController,
                                focusNode: _model.red2FocusNode,
                                validator: _model.red2TextControllerValidator
                                    .asValidator(context),
                              ),
                            ],
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 14.0, 0.0, 0.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: AlignmentDirectional(-1.0, 0.0),
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        10.0, 0.0, 0.0, 0.0),
                                    child: Icon(
                                      Icons.info_outline,
                                      color:
                                          FlutterFlowTheme.of(context).accent3,
                                      size: 18.0,
                                    ),
                                  ),
                                ),
                                Flexible(
                                  child: Align(
                                    alignment: AlignmentDirectional(-1.0, 0.0),
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          5.0, 0.0, 10.0, 0.0),
                                      child: Text(
                                        'Usaremos tu número de celular y correo para enviarte notificaciones importantes sobre tus servicios',
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              font: GoogleFonts.inter(
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMedium
                                                        .fontStyle,
                                              ),
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryText,
                                              fontSize: 13.0,
                                              letterSpacing: 0.0,
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ].divide(SizedBox(width: 4.0)),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 16.0, 0.0, 24.0),
                            child: FFButtonWidget(
                              onPressed: () async {
                                if (_model.formKey.currentState == null ||
                                    !_model.formKey.currentState!.validate()) {
                                  return;
                                }
                                if (_model.isDataUploading_perfil2) return;
                                final fotoCargada =
                                    _model.uploadedFileUrl_perfil2.isNotEmpty
                                        ? _model.uploadedFileUrl_perfil2
                                        : FFAppState().registro.foto;
                                final errorDatos = FFAppState()
                                    .registroProveedorDatos
                                    .validarIdentidad(
                                      _model.dropdownTypeDocumentValue,
                                      _model
                                          .inputPhoneNumberTextController.text,
                                    );
                                if (fotoCargada.isEmpty || errorDatos != null) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(
                                    content: Text(fotoCargada.isEmpty
                                        ? 'Adjunta tu foto de perfil.'
                                        : errorDatos!),
                                  ));
                                  return;
                                }
                                if (_model.dropdownTypeDocumentValue == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Seleccione un tipo de documento',
                                        style: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .override(
                                              font: GoogleFonts.inter(
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontStyle,
                                              ),
                                              color: Colors.white,
                                              letterSpacing: 0.0,
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontStyle,
                                            ),
                                      ),
                                      duration: Duration(milliseconds: 4000),
                                      backgroundColor:
                                          FlutterFlowTheme.of(context).error,
                                    ),
                                  );
                                  return;
                                }
                                if (_model.dropdownCountryValue == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Seleccion un pais',
                                        style: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .override(
                                              font: GoogleFonts.inter(
                                                fontWeight:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontWeight,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMedium
                                                        .fontStyle,
                                              ),
                                              color: Colors.white,
                                              letterSpacing: 0.0,
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .fontStyle,
                                            ),
                                      ),
                                      duration: Duration(milliseconds: 4000),
                                      backgroundColor:
                                          FlutterFlowTheme.of(context).error,
                                    ),
                                  );
                                  return;
                                }
                                _model.emailExist = await actions.checkEmail(
                                  _model.inputEmailTextController.text,
                                );
                                if (_model.emailExist != true) {
                                  FFAppState().updateRegistroStruct(
                                    (e) => e
                                      ..foto = fotoCargada
                                      ..nombreCompleto =
                                          normalizarNombreCompleto(
                                              _model.nameTextController!.text)
                                      ..tipodocumento = normalizarTipoDocumento(
                                          _model.dropdownTypeDocumentValue)
                                      ..numerodocumento =
                                          normalizarNumeroDocumentoRegistro(
                                        _model.dropdownTypeDocumentValue,
                                        _model
                                            .inputnNumberDocumentTextController
                                            .text,
                                      )
                                      ..ciudad = _model.dropdownCiudadValue
                                      ..direccion =
                                          _model.direccionTextController.text
                                      ..pais = _model.dropdownCountryValue
                                      ..telefono = _model
                                          .inputPhoneNumberTextController.text
                                      ..correo =
                                          _model.inputEmailTextController.text,
                                  );
                                  safeSetState(() {});
                                  if ((_model.red1TextController.text != null &&
                                          _model.red1TextController.text !=
                                              '') ||
                                      (_model.red2TextController.text != null &&
                                          _model.red2TextController.text !=
                                              '')) {
                                    FFAppState().updateRegistroStruct(
                                      (e) => e
                                        ..updateRedesSociales(
                                          (e) => e.insert(0,
                                              _model.red1TextController.text),
                                        ),
                                    );
                                    safeSetState(() {});
                                    FFAppState().updateRegistroStruct(
                                      (e) => e
                                        ..updateRedesSociales(
                                          (e) => e.insert(1,
                                              _model.red2TextController.text),
                                        ),
                                    );
                                    safeSetState(() {});
                                  }

                                  context.pushNamed(Registro2Widget.routeName);
                                } else {
                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Ya existe una cuenta con este correo',
                                        style: TextStyle(
                                          color: FlutterFlowTheme.of(context)
                                              .primaryBackground,
                                        ),
                                      ),
                                      duration: Duration(milliseconds: 4000),
                                      backgroundColor:
                                          FlutterFlowTheme.of(context).error,
                                    ),
                                  );
                                }

                                safeSetState(() {});
                              },
                              text: 'Siguiente',
                              options: FFButtonOptions(
                                width: MediaQuery.sizeOf(context).width * 1.0,
                                height: 48.0,
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    16.0, 0.0, 16.0, 0.0),
                                iconPadding: EdgeInsetsDirectional.fromSTEB(
                                    0.0, 0.0, 0.0, 0.0),
                                color: FlutterFlowTheme.of(context).primary,
                                textStyle: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .override(
                                      font: GoogleFonts.inter(
                                        fontWeight: FontWeight.w500,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .titleSmall
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.w500,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .titleSmall
                                          .fontStyle,
                                    ),
                                elevation: 0.0,
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                            ),
                          ),
                        ],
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
