import '/components/men_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_pdf_viewer.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'politicas_de_privacidad_model.dart';
export 'politicas_de_privacidad_model.dart';

class PoliticasDePrivacidadWidget extends StatefulWidget {
  const PoliticasDePrivacidadWidget({super.key, this.desdeRegistro = false});

  final bool desdeRegistro;

  static String routeName = 'PoliticasDePrivacidad';
  static String routePath = '/politicasDePrivacidad';

  @override
  State<PoliticasDePrivacidadWidget> createState() =>
      _PoliticasDePrivacidadWidgetState();
}

class _PoliticasDePrivacidadWidgetState
    extends State<PoliticasDePrivacidadWidget> {
  late PoliticasDePrivacidadModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PoliticasDePrivacidadModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            icon: Icon(Icons.arrow_back_rounded,
                color: FlutterFlowTheme.of(context).primaryText, size: 24.0),
            onPressed: () async {
              if (widget.desdeRegistro) {
                Navigator.of(context).pop();
              } else {
                context.pop();
              }
            },
          ),
          title: Text(
            'Política de Privacidad',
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
        body: Container(
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 20.0),
                  child: Container(
                    width: MediaQuery.sizeOf(context).width * 1.0,
                    height: MediaQuery.sizeOf(context).height * 1.0,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    child: FlutterFlowPdfViewer(
                      assetPath:
                          'assets/pdfs/POLTICA_DE_PRIVACIDAD_FINAL_(JULIO_8,_2025).pdf',
                      height: 300.0,
                      horizontalScroll: false,
                    ),
                  ),
                ),
              ),
              if (!widget.desdeRegistro)
                wrapWithModel(
                  model: _model.menModel,
                  updateCallback: () => safeSetState(() {}),
                  child: MenWidget(
                    index: 3,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
