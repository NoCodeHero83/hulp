import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:talento_hulp/app_state.dart';
import 'package:talento_hulp/custom_code/widgets/servicios.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://catalogo.test',
      anonKey: 'test-key',
      debug: false,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/rest/v1/categorias');
        expect(request.url.queryParameters['subcategorias.servicios.estado'],
            'eq.activo');
        return http.Response(
          jsonEncode([
            {
              'id': 'cerrajeria',
              'nombre': 'Cerrajería',
              'subcategorias': [
                {
                  'id': 'apertura',
                  'nombre': 'Apertura',
                  'servicios': [
                    {'id': 'puertas', 'nombre': 'Apertura de puertas'},
                    {'id': 'cajas', 'nombre': 'Apertura de cajas fuertes'},
                  ],
                },
              ],
            },
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
          request: request,
        );
      }),
    );

    final packageConfig = jsonDecode(
      await File('.dart_tool/package_config.json').readAsString(),
    ) as Map;
    final flutter = (packageConfig['packages'] as List)
        .firstWhere((package) => package['name'] == 'flutter');
    final font = ByteData.sublistView(await File.fromUri(
      Uri.parse('${flutter['rootUri']}/')
          .resolve('../flutter_tools/static/Ahem.ttf'),
    ).readAsBytes());
    final fontAssets = {
      for (final weight in ['Regular', 'Medium', 'SemiBold'])
        'test_fonts/Inter-$weight.ttf': <Object?>[],
    };
    GoogleFonts.config.allowRuntimeFetching = false;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) {
      final name = utf8.decode(message!.buffer.asUint8List());
      if (fontAssets.containsKey(name)) return Future.value(font);
      if (name == 'AssetManifest.bin') {
        return Future.value(const StandardMessageCodec().encodeMessage(
          fontAssets,
        ));
      }
      return messenger.delegate.send('flutter/assets', message);
    });
  });

  tearDownAll(() => Supabase.instance.dispose());

  testWidgets('carga solo servicios activos y recupera su selección',
      (tester) async {
    FFAppState.reset();
    FFAppState().idServiciosList = ['puertas', 'inactivo'];

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: Servicios())),
    ));
    await tester.pumpAndSettle();
    expect(
      find.text('Cerrajería'),
      findsOneWidget,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .join('\n'),
    );
    expect(FFAppState().idServiciosList, ['puertas']);

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();

    final puertas = find.widgetWithText(ListTile, 'Apertura de puertas');
    final cajas = find.widgetWithText(ListTile, 'Apertura de cajas fuertes');
    expect(
        tester
            .widget<Checkbox>(find.descendant(
              of: puertas,
              matching: find.byType(Checkbox),
            ))
            .value,
        isTrue);
    await tester
        .tap(find.descendant(of: cajas, matching: find.byType(Checkbox)));
    await tester.pumpAndSettle();
    expect(FFAppState().idServiciosList, unorderedEquals(['puertas', 'cajas']));
  });
}
