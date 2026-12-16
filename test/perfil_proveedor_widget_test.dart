import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:hulp/registro/pages/historial/perfil_proveedor_widget.dart';

class _FuentesPerfil extends AssetManifest {
  @override
  List<String> listAssets() => [
        for (final weight in ['Medium', 'SemiBold', 'Bold', 'ExtraBold'])
          'test_fonts/Inter-$weight.ttf',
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
        .firstWhere((package) => package['name'] == 'flutter');
    final raiz = Uri.parse('${flutter['rootUri']}/');
    fuente = ByteData.sublistView(await File.fromUri(
      raiz.resolve('../flutter_tools/static/Ahem.ttf'),
    ).readAsBytes());
    GoogleFonts.config.allowRuntimeFetching = false;
    fonts.assetManifest = _FuentesPerfil();
  });

  setUp(() {
    final mensajero =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensajero.setMockMessageHandler('flutter/assets', (mensaje) {
      final nombre = utf8.decode(mensaje!.buffer.asUint8List());
      return nombre.startsWith('test_fonts/')
          ? Future.value(fuente)
          : mensajero.delegate.send('flutter/assets', mensaje);
    });
  });

  for (final (pantalla, escala) in [
    (const Size(414, 896), 1.0),
    (const Size(320, 568), 1.4),
  ]) {
    testWidgets('la tarjeta abre la credencial con chat en $pantalla',
        (tester) async {
      tester.view.physicalSize = pantalla;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var abrioChat = false;
      var consultas = 0;
      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(escala)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(builder: (context) {
            return TarjetaPerfilProveedor(
              nombre: 'Lucía Torres',
              onVerPerfil: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => PanelPerfilProveedor(
                  consultar: () async {
                    consultas++;
                    return PerfilProveedor.fromJson({
                      'nombre': 'Lucía Estefanía Torres González',
                      'tipo_documento': 'Cédula de ciudadania',
                      'numero_documento': '00123456',
                      'verificada': true,
                      'calificacion': 4.8,
                      'resenas': 24,
                      'experiencia': 5,
                      'completados': 38,
                    });
                  },
                  servicio: 'Limpieza de tuberías',
                  ticket: 1186,
                  iconoServicio: FontAwesomeIcons.faucetDrip,
                  onAbrirChat: () => abrioChat = true,
                ),
              ),
            );
          }),
        ),
      ));

      expect(find.text('Proveedora asignada'), findsOneWidget);
      expect(find.text('Verificada'), findsNothing);
      expect(find.byType(ClipOval), findsNothing);
      expect(consultas, 0);

      await tester.tap(find.text('Ver perfil'));
      await tester.pumpAndSettle();
      expect(consultas, 1);
      expect(find.text('Hulp'), findsOneWidget);
      expect(find.text('Lucía Estefanía Torres González'), findsOneWidget);
      expect(find.text('CC 00.123.456'), findsOneWidget);
      expect(find.byType(ClipOval), findsOneWidget);
      expect(find.text('Verificada'), findsNothing);
      expect(find.textContaining('reseña', findRichText: true), findsNothing);
      expect(find.text('5 años'), findsNothing);
      expect(find.text('38'), findsNothing);
      expect(find.text('Limpieza de tuberías · #1186'), findsOneWidget);
      final icono = find.byWidgetPredicate((widget) =>
          widget is FaIcon && widget.icon == FontAwesomeIcons.faucetDrip);
      expect(icono, findsOneWidget);
      expect(tester.getTopLeft(icono).dy,
          greaterThan(tester.getBottomLeft(find.text('CC 00.123.456')).dy));

      await tester.ensureVisible(find.text('Abrir chat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abrir chat'));
      expect(abrioChat, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  test('documento opcional y cédula de extranjería', () {
    expect(PerfilProveedor.fromJson({'nombre': 'Lucía'}).documento,
        'Documento no registrado');
    expect(
        PerfilProveedor.fromJson({
          'nombre': 'Lucía',
          'tipo_documento': 'Carnet de extranjería',
          'numero_documento': 'A00123',
        }).documento,
        'CE A00123');
  });
}
