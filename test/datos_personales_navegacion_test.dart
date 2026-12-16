import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:talento_hulp/components/men_widget.dart';
import 'package:talento_hulp/pages/datospersonales/datospersonales_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final respuesta = Completer<http.Response>();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://test.supabase.co',
      anonKey: 'test-key',
      debug: false,
      httpClient: MockClient((request) => respuesta.future),
    );
  });
  tearDownAll(() => Supabase.instance.dispose());

  testWidgets('Datos personales mantiene Cuenta seleccionada', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DatospersonalesWidget()),
    );
    await tester.pump();
    final menu = find.byType(MenWidget);
    expect(menu, findsOneWidget);
    expect(tester.widget<MenWidget>(menu).index, 3);
    expect(find.text('Desempeño'), findsOneWidget);
    expect(find.text('Cuenta'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    respuesta.complete(http.Response('null', 200));
  });
}
