import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdfx/pdfx.dart';
import 'package:pdfx/src/renderer/interfaces/platform.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:talento_hulp/app_state.dart';
import 'package:talento_hulp/backend/schema/structs/index.dart';
import 'package:talento_hulp/components/men_widget.dart';
import 'package:talento_hulp/flutter_flow/flutter_flow_drop_down.dart';
import 'package:talento_hulp/flutter_flow/flutter_flow_pdf_viewer.dart';
import 'package:talento_hulp/flutter_flow/hulp_colors.dart';
import 'package:talento_hulp/pages/politicas_de_privacidad/politicas_de_privacidad_widget.dart';
import 'package:talento_hulp/registro/hoja_vida_registro.dart';
import 'package:talento_hulp/registro/registro1/registro1_widget.dart';
import 'package:talento_hulp/registro/registro1_edit/registro1_edit_widget.dart';
import 'package:talento_hulp/registro/registro2/registro2_widget.dart';
import 'package:talento_hulp/registro/registro2_edit/registro2_edit_widget.dart';
import 'package:talento_hulp/registro/registro3/registro3_widget.dart';
import 'package:talento_hulp/registro/registro3_edit/registro3_edit_widget.dart';
import 'package:talento_hulp/registro/registro5/registro5_widget.dart';
import 'package:talento_hulp/registro/registro6/registro6_widget.dart';
import 'package:talento_hulp/registro/registro_proveedor_campos.dart';
import 'package:talento_hulp/registro/registro_resumen_ui.dart';

class _PdfPendiente extends PdfxPlatform {
  String? archivo;

  @override
  Future<PdfDocument> openAsset(String name, {String? password}) {
    archivo = name;
    return Completer<PdfDocument>().future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FuentesDePrueba implements AssetManifest {
  @override
  List<String> listAssets() => [
        for (final peso in ['Regular', 'Medium', 'SemiBold', 'Bold'])
          'test_fonts/Inter-$peso.ttf',
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ByteData fuente;

  setUpAll(() async {
    final config =
        jsonDecode(await File('.dart_tool/package_config.json').readAsString());
    final flutter = (config['packages'] as List)
        .firstWhere((paquete) => paquete['name'] == 'flutter');
    final sdk = Uri.parse('${flutter['rootUri']}/');
    fuente = ByteData.sublistView(await File.fromUri(
      sdk.resolve('../flutter_tools/static/Ahem.ttf'),
    ).readAsBytes());
    GoogleFonts.config.allowRuntimeFetching = false;
    fonts.assetManifest = _FuentesDePrueba();
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://registro.test',
      anonKey: 'test-key',
      debug: false,
      httpClient: MockClient((request) async => http.Response(
            request.url.path.endsWith('/categorias')
                ? jsonEncode([
                    {
                      'id': 'categoria-1',
                      'nombre': 'Acabados',
                      'subcategorias': [
                        {
                          'id': 'subcategoria-1',
                          'nombre': 'Pintura',
                          'categoria_id': 'categoria-1',
                          'servicios': [
                            {
                              'id': 'servicio-1',
                              'nombre': 'Pintar pared',
                              'subcategoria_id': 'subcategoria-1',
                              'precio': 100,
                            },
                          ],
                        },
                      ],
                    },
                  ])
                : '[{"nombre":"Barranquilla"}]',
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          )),
    );
  });

  setUp(() {
    final mensajes =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensajes.setMockMessageHandler('flutter/assets', (message) {
      final nombre = utf8.decode(message!.buffer.asUint8List());
      if (nombre.startsWith('test_fonts/')) return Future.value(fuente);
      return mensajes.delegate.send('flutter/assets', message);
    });
    addTearDown(() => mensajes.setMockMessageHandler('flutter/assets', null));
    FFAppState.reset();
  });

  for (final escala in [1.0, 1.3]) {
    testWidgets('Resumen conserva información y acciones con texto $escala',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      final appState = FFAppState();
      final perfil = appState.registro
        ..nombreCompleto = 'Laura Gómez Ramírez'
        ..tipodocumento = 'Cédula de ciudadanía'
        ..numerodocumento = '12345678'
        ..ciudad = 'Barranquilla'
        ..direccion = 'Calle 123 con una dirección de prueba larga'
        ..telefono = '3005151515'
        ..correo = 'laura@example.com'
        ..anosexp = 4
        ..redesSociales = ['@laura', 'facebook.com/laura', 'tercera red']
        ..entidad = 'Bancolombia'
        ..tipodecuenta = 'Ahorro'
        ..numerodecuenta = '1234567890'
        ..nombretitular = 'Laura Gómez'
        ..certificaciones = [
          CertificacionesStruct(
              nombreentidad: 'SENA',
              titulo: 'Técnico',
              linkarchivo: 'https://example.test/certificado.pdf'),
          CertificacionesStruct(
              nombreentidad: 'Otra entidad',
              titulo: 'Otro título',
              linkarchivo: 'https://example.test/otro.pdf'),
        ]
        ..referencias = [
          ReferenciasStruct(
              nombres: 'Juan', telefono: '3000515151', relacion: 'Supervisor'),
          ReferenciasStruct(
              nombres: 'Ana', telefono: '3000515152', relacion: 'Colega'),
        ];
      final adjunto = HojaVidaRegistro(
        nombre: 'documento.pdf',
        bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2d, 0x31]),
      );
      appState.registroProveedorDatos
        ..nacimiento = DateTime(2002, 12, 1)
        ..expedicion = DateTime(2024, 12, 21)
        ..frente = adjunto
        ..reverso = adjunto
        ..contacto = 'María'
        ..parentesco = 'Hermana / hermano'
        ..telefono = '3001616161'
        ..certificado = adjunto
        ..cuentaPropia = false
        ..cedulaTitular = adjunto
        ..relacionTitular = 'Familiar'
        ..eps = 'Sura'
        ..arl = 'Positiva'
        ..pension = 'Porvenir'
        ..autorizaDatos = true
        ..autorizaAntecedentes = true;
      final datosAntes = perfil.toMap();
      final rutas = <String, String>{
        Registro1EditWidget.routeName: '/editar-datos',
        Registro2EditWidget.routeName: '/editar-experiencia',
        Registro3EditWidget.routeName: '/editar-banco',
        Registro6Widget.routeName: '/finalizar',
      };
      final router = GoRouter(routes: [
        GoRoute(
            path: '/', builder: (context, state) => const Registro5Widget()),
        for (final ruta in rutas.entries)
          GoRoute(
            name: ruta.key,
            path: ruta.value,
            builder: (context, state) =>
                Scaffold(body: Text('Destino ${ruta.key}')),
          ),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(escala)),
            child: child!,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final valor in [
        'Laura Gómez Ramírez',
        'Cédula de ciudadanía',
        '12345678',
        'Barranquilla',
        'Calle 123 con una dirección de prueba larga',
        '+57',
        '3005151515',
        'laura@example.com',
        '@laura',
        'facebook.com/laura',
        '4',
        'SENA',
        'Técnico',
        'Otra entidad',
        'Otro título',
        'Juan',
        '3000515151',
        'Supervisor',
        'Ana',
        '3000515152',
        'Colega',
        'Bancolombia',
        'Ahorro',
        '1234567890',
        'Laura Gómez',
        '2002-12-01',
        '2024-12-21',
        'María',
        'Hermana / hermano',
        '3001616161',
        'Familiar',
        'Sura',
        'Positiva',
        'Porvenir',
        'Autorizado',
        'Autorizada',
      ]) {
        expect(find.text(valor), findsAtLeastNWidgets(1), reason: valor);
      }
      for (final etiqueta in [
        'Fecha de nacimiento',
        'Fecha de expedición',
        'Frente de la cédula',
        'Reverso de la cédula',
        'Certificado bancario',
        'Cuenta a tu nombre',
        'Cédula del titular',
        'Relación con el titular',
        'Tratamiento de datos',
        'Consulta de antecedentes',
      ]) {
        expect(find.text('$etiqueta:'), findsOneWidget, reason: etiqueta);
      }
      expect(find.text('documento.pdf'), findsNWidgets(4));
      expect(find.text('Descargar archivo'), findsNWidgets(2));
      expect(find.text('tercera red'), findsNothing);
      expect(find.byType(TextFormField), findsNWidgets(10));
      if (escala == 1.0) {
        const canal = MethodChannel('file_saver');
        final mensajes =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        addTearDown(() => mensajes.setMockMethodCallHandler(canal, null));
        final urls = [
          'https://example.test/certificado.pdf',
          'https://example.test/otro.pdf',
        ];
        for (var i = 0; i < urls.length; i++) {
          final guardado = Completer<MethodCall>();
          mensajes.setMockMethodCallHandler(canal, (llamada) async {
            guardado.complete(llamada);
            return null;
          });
          Uri? urlDescargada;
          final boton = tester.widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Descargar archivo').at(i),
          );
          await http.runWithClient(() async {
            boton.onPressed!();
            await guardado.future;
          },
              () => MockClient((solicitud) async {
                    urlDescargada = solicitud.url;
                    return http.Response.bytes(
                      [0x25, 0x50, 0x44, 0x46, 0x2d, 0x31],
                      200,
                      headers: {'content-type': 'application/pdf'},
                    );
                  }));
          expect(urlDescargada.toString(), urls[i]);
          expect((await guardado.future).method, 'saveAs');
          expect((await guardado.future).arguments['name'], 'Certificación');
        }
      }
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .every((campo) => campo.readOnly),
        isTrue,
      );
      for (final destino in {
        'Datos': Registro1EditWidget.routeName,
        'Experiencia laboral y certificaciones': Registro2EditWidget.routeName,
        'Información de facturación': Registro3EditWidget.routeName,
      }.entries) {
        final encabezado = find.byWidgetPredicate((widget) =>
            widget is EncabezadoResumenRegistro &&
            widget.titulo == destino.key);
        final editar =
            find.descendant(of: encabezado, matching: find.text('Editar'));
        await tester.ensureVisible(editar);
        await tester.pumpAndSettle();
        await tester.tap(editar);
        await tester.pumpAndSettle();
        expect(find.text('Destino ${destino.value}'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
      }
      final finalizar = find.text('Finalizar registro');
      await tester.ensureVisible(finalizar);
      await tester.pumpAndSettle();
      await tester.tap(finalizar);
      await tester.pumpAndSettle();
      expect(find.text('Destino ${Registro6Widget.routeName}'), findsOneWidget);
      expect(perfil.toMap(), datosAntes);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('El resumen conserva las condiciones de documentos y seguros',
      (tester) async {
    final datos = FFAppState().registroProveedorDatos..cuentaPropia = true;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ResumenRegistroProveedor(datos: datos, tipo: 'Pasaporte'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    for (final etiqueta in [
      'Fecha de expedición',
      'Frente de la cédula',
      'Reverso de la cédula',
      'Cédula del titular',
      'Relación con el titular',
      'EPS',
      'ARL',
      'Fondo de pensiones',
    ]) {
      expect(find.text('$etiqueta:'), findsNothing, reason: etiqueta);
    }
    expect(find.text('Fecha de nacimiento:'), findsOneWidget);
    expect(find.text('Certificado bancario:'), findsOneWidget);
    expect(find.text('Sí'), findsOneWidget);
    expect(find.text('Pendiente'), findsAtLeastNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  for (final pantalla in [
    const Registro1Widget(),
    const Registro1EditWidget()
  ]) {
    testWidgets(
        '${pantalla.runtimeType} alinea las fotos de la cédula y mantiene el formulario accesible',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);

      final appState = FFAppState();
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(home: pantalla),
      ));
      await tester.pumpAndSettle();

      final avisoFoto = find.text('La foto es obligatoria para continuar.');
      final frente = find.widgetWithText(OutlinedButton, 'Frente');
      final reverso = find.widgetWithText(OutlinedButton, 'Reverso');
      final selector = tester
          .widgetList<FlutterFlowDropDown<String>>(
            find.byType(FlutterFlowDropDown<String>),
          )
          .singleWhere((campo) => campo.options.contains('Pasaporte'));
      expect(selector.controller!.value, 'Cédula de ciudadanía');
      expect(find.text('Fecha de expedición de la cédula *'), findsOneWidget);
      expect(tester.getTopLeft(avisoFoto).dy,
          lessThan(tester.getTopLeft(find.text('Nombre completo *').first).dy));
      expect(tester.getTopLeft(frente).dy, tester.getTopLeft(reverso).dy);
      expect(tester.getSize(frente).width, tester.getSize(reverso).width);
      expect(tester.getTopLeft(reverso).dy,
          lessThan(tester.getTopLeft(find.text('Fecha de nacimiento *')).dy));
      expect(find.text('Debes tener al menos 18 años.'), findsOneWidget);
      expect(find.text('Contacto de emergencia'), findsOneWidget);

      selector.controller!.value = 'Pasaporte';
      await tester.pumpAndSettle();
      expect(frente, findsNothing);
      expect(reverso, findsNothing);
      expect(find.text('Fecha de nacimiento *'), findsOneWidget);
      expect(find.text('Contacto de emergencia'), findsOneWidget);

      selector.controller!.value = 'Cédula de extranjería';
      await tester.pumpAndSettle();
      expect(frente, findsOneWidget);
      expect(reverso, findsOneWidget);

      final parentesco = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(parentesco);
      await tester.pumpAndSettle();
      await tester.tap(parentesco);
      await tester.pumpAndSettle();
      final pareja = find.text('Pareja').hitTestable();
      expect(DefaultTextStyle.of(tester.element(pareja)).style.color,
          HulpColors.textPrimary);
      final botonParentesco = tester.widget<DropdownButton<String>>(
        find.descendant(
          of: parentesco,
          matching: find.byType(DropdownButton<String>),
        ),
      );
      expect(botonParentesco.dropdownColor, HulpColors.surface);
      await tester.tap(pareja);
      await tester.pumpAndSettle();
      expect(appState.registroProveedorDatos.parentesco, 'Pareja');

      final redes = find.text('Redes sociales (opcional)');
      final siguiente = find.text('Siguiente');
      await tester.ensureVisible(redes);
      await tester.pumpAndSettle();
      expect(find.text('Primera red social').hitTestable(), findsNothing);
      await tester.tap(redes);
      await tester.pumpAndSettle();
      final camposConEtiqueta = tester.widgetList<CampoTextoRegistroProveedor>(
        find.byType(CampoTextoRegistroProveedor),
      );
      expect(camposConEtiqueta, hasLength(9));
      expect(find.text('Apellidos *'), findsNothing);
      expect(
          camposConEtiqueta.every((campo) => campo.pista?.isNotEmpty == true),
          isTrue);
      await tester.ensureVisible(siguiente);
      await tester.pumpAndSettle();
      expect(siguiente.hitTestable(), findsOneWidget);
    });
  }

  testWidgets('Registro1 mantiene accesibles sus campos con texto ampliado',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: FFAppState(),
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: const Registro1Widget(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final etiqueta in [
      'Número de documento *',
      'Fecha de nacimiento *',
      'Contacto de emergencia',
      'Redes sociales (opcional)',
      'Siguiente',
    ]) {
      final control = find.text(etiqueta);
      await tester.ensureVisible(control);
      await tester.pumpAndSettle();
      expect(control.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  for (final pantalla in [
    const Registro2Widget(),
    const Registro2EditWidget()
  ]) {
    testWidgets(
        '${pantalla.runtimeType} muestra ejemplos en los campos de experiencia',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 1000);
      addTearDown(tester.view.reset);

      final appState = FFAppState();
      final edicion = pantalla is Registro2EditWidget;
      if (edicion) {
        appState.registro
          ..anosexp = 0
          ..certificaciones = [CertificacionesStruct()]
          ..referencias = [ReferenciasStruct()];
      }
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(home: pantalla),
      ));
      await tester.pumpAndSettle();

      Finder campoConPista(String pista) => find.byWidgetPredicate((widget) =>
          widget is TextField && widget.decoration?.hintText == pista);
      final anios = tester.widget<TextField>(campoConPista('Ej. 3'));
      expect(anios.controller?.text, edicion ? '0' : '');
      if (!edicion) expect(find.text('Ej. 3'), findsOneWidget);

      for (final etiqueta in find.text('Si').evaluate().toList()) {
        final fila = etiqueta.findAncestorWidgetOfExactType<Row>();
        final opcion = find.descendant(
          of: find.byWidget(fila!),
          matching: find.byType(Checkbox),
        );
        if (tester.widget<Checkbox>(opcion).value != true) {
          await tester.ensureVisible(opcion);
          await tester.pumpAndSettle();
          await tester.tap(opcion);
          await tester.pumpAndSettle();
        }
      }

      for (final pista in [
        'Ej. SENA',
        'Ej. Técnico en electricidad',
        'Ej. Juan Pérez',
        'Ej. 3001234567',
        'Ej. Supervisor de obra',
        'Ej. 900123456 o 9001234567',
      ]) {
        expect(campoConPista(pista), findsOneWidget, reason: pista);
      }
    });
  }

  for (final escala in [1.0, 1.3]) {
    testWidgets('Registro2 conserva sus controles en 320 px con texto $escala',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      final appState = FFAppState();
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(escala)),
            child: child!,
          ),
          home: const Registro2Widget(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Use the existing choices, including the same handlers and form fields.
      for (final etiqueta in find.text('Si').evaluate().toList()) {
        final fila = etiqueta.findAncestorWidgetOfExactType<Row>()!;
        final opcion = find.descendant(
          of: find.byWidget(fila),
          matching: find.byType(Checkbox),
        );
        await tester.ensureVisible(opcion);
        await tester.pumpAndSettle();
        await tester.tap(opcion);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      expect(find.text('Nombre de la entidad *'), findsOneWidget);
      expect(find.text('Nombre *'), findsOneWidget);
      expect(find.text('Ingresa el NIT *'), findsOneWidget);
      for (final boton in ['Agregar certificación', 'Agregar referencia']) {
        final control = find.text(boton);
        await tester.ensureVisible(control);
        await tester.pumpAndSettle();
        await tester.tap(control);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Nombre de la entidad *'), findsNWidgets(2));
      expect(find.text('Nombre *'), findsNWidgets(2));

      final categoria = find.text('Acabados');
      await tester.ensureVisible(categoria);
      await tester.pumpAndSettle();
      final tarjeta =
          find.ancestor(of: categoria, matching: find.byType(ListTile));
      await tester
          .tap(find.descendant(of: tarjeta, matching: find.byType(Checkbox)));
      await tester.pumpAndSettle();
      expect(appState.idServiciosList, contains('servicio-1'));
      expect(tester.takeException(), isNull);
    });
  }

  for (final pantalla in [
    const Registro3Widget(),
    const Registro3EditWidget()
  ]) {
    testWidgets(
        '${pantalla.runtimeType} abre la política sin menú y conserva el formulario',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      final plataformaAnterior = PdfxPlatform.instance;
      final pdf = _PdfPendiente();
      PdfxPlatform.instance = pdf;
      addTearDown(() => PdfxPlatform.instance = plataformaAnterior);

      final appState = FFAppState();
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(home: pantalla),
      ));
      await tester.pumpAndSettle();
      final eps = find.byWidgetPredicate((widget) =>
          widget is TextField && widget.decoration?.hintText == 'Ej. Sura');
      await tester.ensureVisible(eps);
      await tester.enterText(eps, 'Sura');
      final politica = find.text('Política de Tratamiento de Datos');
      await tester.ensureVisible(politica);
      await tester.pumpAndSettle();
      final primeraAutorizacion = find.byType(CheckboxListTile).first;
      await tester.tap(primeraAutorizacion);
      await tester.pumpAndSettle();
      expect(appState.registroProveedorDatos.autorizaDatos, isTrue);

      await tester.ensureVisible(politica);
      await tester.pumpAndSettle();
      await tester.tap(politica);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Política de Privacidad'), findsOneWidget);
      expect(find.byType(MenWidget), findsNothing);
      expect(find.byType(FlutterFlowPdfViewer), findsOneWidget);
      expect(pdf.archivo,
          'assets/pdfs/POLTICA_DE_PRIVACIDAD_FINAL_(JULIO_8,_2025).pdf');

      await tester.tap(find.descendant(
        of: find.byType(PoliticasDePrivacidadWidget),
        matching: find.byIcon(Icons.arrow_back_rounded),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Política de Privacidad'), findsNothing);
      expect(find.text('Política de Tratamiento de Datos'), findsOneWidget);
      expect(appState.registroProveedorDatos.autorizaDatos, isTrue);
      expect(appState.registroProveedorDatos.eps, 'Sura');
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '${pantalla.runtimeType} mantiene accesibles las autorizaciones y el botón',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      tester.view.padding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.reset);

      final appState = FFAppState();
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(home: pantalla),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final pista in [
        'Ej. 1234567890',
        'Ej. Pedro Gómez',
        'Ej. Sura',
        'Ej. Positiva',
        'Ej. Porvenir',
      ]) {
        expect(
          find.byWidgetPredicate((widget) =>
              widget is TextField && widget.decoration?.hintText == pista),
          findsOneWidget,
        );
      }

      final siguiente = find.text('Siguiente');
      final autorizaciones =
          find.text('Ambas son obligatorias para enviar tu registro.');
      expect(siguiente.hitTestable(), findsOneWidget);
      final campoBancario = find.byWidgetPredicate((widget) =>
          widget is CampoTextoRegistroProveedor &&
          widget.titulo == 'Nombre del titular *');
      final bloqueBancario = find.byType(BancoRegistroProveedor);
      expect(tester.getRect(bloqueBancario).left,
          tester.getRect(campoBancario).left);
      expect(tester.getSize(bloqueBancario).width,
          tester.getSize(campoBancario).width);

      final opcionNo = find.text('No');
      final opcionSi = find.text('Sí');
      expect(find.text('Cédula del titular *'), findsNothing);
      await tester.ensureVisible(opcionNo);
      await tester.pumpAndSettle();
      expect(opcionSi.hitTestable(), findsOneWidget);
      await tester.tap(opcionNo);
      await tester.pumpAndSettle();
      expect(appState.registroProveedorDatos.cuentaPropia, isFalse);
      expect(find.text('Cédula del titular *'), findsOneWidget);
      final relacion = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(relacion);
      await tester.pumpAndSettle();
      await tester.tap(relacion);
      await tester.pumpAndSettle();
      final hermano = find.text('Hermano(a)').last;
      expect(DefaultTextStyle.of(tester.element(hermano)).style.color,
          HulpColors.textPrimary);
      await tester.tap(hermano);
      await tester.pumpAndSettle();
      expect(appState.registroProveedorDatos.relacionTitular, 'Hermano(a)');

      await tester.ensureVisible(opcionSi);
      await tester.pumpAndSettle();
      await tester.tap(opcionSi);
      await tester.pumpAndSettle();
      expect(appState.registroProveedorDatos.cuentaPropia, isTrue);
      expect(find.text('Cédula del titular *'), findsNothing);
      await tester.tap(opcionNo);
      await tester.pumpAndSettle();
      expect(autorizaciones.hitTestable(), findsNothing);

      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await tester.ensureVisible(autorizaciones);
      await tester.pumpAndSettle();
      expect(autorizaciones.hitTestable(), findsOneWidget);
      expect(
        find.ancestor(
          of: autorizaciones,
          matching: find.byWidgetPredicate((widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color ==
                  HulpColors.brandSoft),
        ),
        findsOneWidget,
      );
      expect(siguiente.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
