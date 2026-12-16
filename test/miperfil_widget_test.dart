import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:hulp/backend/supabase/supabase.dart';
import 'package:hulp/components/alert_cerrarsesion_widget.dart';
import 'package:hulp/components/encabezado_principal_widget.dart';
import 'package:hulp/components/menu_bar_widget.dart';
import 'package:hulp/index.dart';

class _TestFonts extends AssetManifest {
  @override
  List<String> listAssets() => [
        for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
          'test_fonts/Inter-$weight.ttf',
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ByteData fontBytes;

  setUpAll(() async {
    final config = jsonDecode(
      await File('.dart_tool/package_config.json').readAsString(),
    ) as Map;
    final flutter = (config['packages'] as List)
        .firstWhere((package) => package['name'] == 'flutter') as Map;
    fontBytes = ByteData.sublistView(
      await File.fromUri(
        Uri.parse('${flutter['rootUri']}/')
            .resolve('../flutter_tools/static/Ahem.ttf'),
      ).readAsBytes(),
    );
    GoogleFonts.config.allowRuntimeFetching = false;
    fonts.assetManifest = _TestFonts();
  });

  setUp(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) {
      final name = utf8.decode(message!.buffer.asUint8List());
      if (name.startsWith('test_fonts/')) return Future.value(fontBytes);
      return messenger.delegate.send('flutter/assets', message);
    });
  });

  testWidgets('Los documentos legales mantienen seleccionada Cuenta', (
    tester,
  ) async {
    for (final pantalla in [
      const TerminosycondicionesWidget(),
      const TerminosycondicionesCopyWidget(),
      const PoliticadeprivacidadWidget(),
    ]) {
      await tester.pumpWidget(MaterialApp(home: pantalla));
      await tester.pumpAndSettle();
      final barra = find.byType(MenuBarWidget);
      expect(barra, findsOneWidget);
      expect(tester.widget<MenuBarWidget>(barra).index, 3);
    }
  });

  testWidgets('Cuenta desplaza todas las opciones con la barra fija', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 580);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final destinos = {
      'Datos personales': DatosPersonalesWidget.routeName,
      'Métodos de pago': MetodosDePagoWidget.routeName,
      'Cambiar contraseña': CambiarContrasenaWidget.routeName,
      'Términos y condiciones': TerminosycondicionesWidget.routeName,
      'Política de privacidad': TerminosycondicionesCopyWidget.routeName,
      'Eliminar cuenta': DesactivarcuentaWidget.routeName,
    };
    final usuarios = Stream.value([
      UsuariosRow({'nombres': 'Valentina', 'apellidos': 'Rivera Calderón'}),
    ]);
    final router = GoRouter(routes: [
      GoRoute(
          path: '/', builder: (_, __) => MiperfilWidget(usuarios: usuarios)),
      for (final destino in destinos.values)
        GoRoute(
          name: destino,
          path: '/$destino',
          builder: (_, __) => Scaffold(body: Text('Destino $destino')),
        ),
    ]);
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.8)),
        child: child!,
      ),
    ));
    await tester.pumpAndSettle();

    final encabezado = find.byType(EncabezadoPrincipalWidget);
    final menu = find.byType(MenuBarWidget);
    final scroll = find.byType(SingleChildScrollView);
    final cerrarSesion = find.widgetWithText(OutlinedButton, 'Cerrar sesión');
    expect(
        tester.widget<EncabezadoPrincipalWidget>(encabezado).titulo, 'Cuenta');
    expect(tester.widget<MenuBarWidget>(menu).index, 3);
    expect(find.text('Valentina Rivera Calderón'), findsOneWidget);
    expect(cerrarSesion.hitTestable(), findsNothing);
    final posicionMenu = tester.getRect(menu);
    final posicionEncabezado = tester.getRect(encabezado);

    for (final destino in destinos.entries) {
      final opcion = find.text(destino.key);
      await tester.ensureVisible(opcion);
      await tester.pumpAndSettle();
      await tester.tap(opcion);
      await tester.pumpAndSettle();
      expect(find.text('Destino ${destino.value}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
    }

    await tester.drag(scroll, const Offset(0, -480));
    await tester.pumpAndSettle();
    expect(cerrarSesion.hitTestable(), findsOneWidget);
    expect(tester.getRect(menu), posicionMenu);
    expect(tester.getRect(encabezado), posicionEncabezado);
    expect(posicionMenu.top - tester.getRect(cerrarSesion).bottom,
        greaterThanOrEqualTo(24));
    expect(tester.takeException(), isNull);

    await tester.tap(cerrarSesion);
    await tester.pumpAndSettle();
    expect(find.byType(AlertCerrarsesionWidget), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertCerrarsesionWidget), findsNothing);
    expect(cerrarSesion.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
