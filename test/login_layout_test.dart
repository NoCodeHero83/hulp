import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:talento_hulp/flutter_flow/hulp_colors.dart';
import 'package:talento_hulp/registro/login/login_layout.dart';

class _TestFonts extends AssetManifest {
  @override
  List<String> listAssets() => [
        for (final weight in [
          'Regular',
          'Medium',
          'SemiBold',
          'Bold',
          'ExtraBold'
        ])
          'test_fonts/Inter-$weight.ttf',
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ByteData fontBytes;

  setUpAll(() async {
    final config =
        jsonDecode(await File('.dart_tool/package_config.json').readAsString())
            as Map;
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

  testWidgets('muestra las acciones y permite usar el formulario',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final correo = TextEditingController();
    final password = TextEditingController();
    final correoFocus = FocusNode();
    final passwordFocus = FocusNode();
    addTearDown(correo.dispose);
    addTearDown(password.dispose);
    addTearDown(correoFocus.dispose);
    addTearDown(passwordFocus.dispose);

    var signIns = 0;
    var recoveries = 0;
    var registrations = 0;
    var toggles = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: LoginLayout(
          formKey: GlobalKey<FormState>(),
          correoController: correo,
          correoFocusNode: correoFocus,
          correoValidator: (_) => null,
          passwordController: password,
          passwordFocusNode: passwordFocus,
          passwordValidator: (_) => null,
          passwordVisible: false,
          onTogglePassword: () => toggles++,
          onForgotPassword: () => recoveries++,
          onSignIn: () => signIns++,
          onRegister: () => registrations++,
          onAppleSignIn: () {},
          appleLoading: false,
          loginLoading: false,
          showAppleSignIn: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hulp'), findsOneWidget);
    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsNWidgets(2));
    expect(find.text('Contraseña'), findsNWidgets(2));
    for (final title in ['Hulp', 'Talento Hulp', 'Bienvenido de nuevo']) {
      expect(tester.getCenter(find.text(title)).dx, closeTo(195, 1));
    }

    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();
    final focusedEmail = tester.widget<InputDecorator>(
      find.byType(InputDecorator).first,
    );
    expect(
        (focusedEmail.decoration.prefixIcon! as Icon).color, HulpColors.brand);
    expect(
      (focusedEmail.decoration.focusedBorder! as OutlineInputBorder)
          .borderSide
          .color,
      HulpColors.brand,
    );

    await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
    await tester.enterText(find.byType(TextFormField).last, 'clave123');
    expect(correo.text, 'a@b.com');
    expect(password.text, 'clave123');

    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.ensureVisible(find.textContaining('Regístrate'));
    await tester.tap(find.textContaining('Regístrate'));

    expect(toggles, 1);
    expect(recoveries, 1);
    expect(signIns, 1);
    expect(registrations, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deja acceder a las acciones con pantalla corta y texto grande',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final correo = TextEditingController();
    final password = TextEditingController();
    final correoFocus = FocusNode();
    final passwordFocus = FocusNode();
    addTearDown(correo.dispose);
    addTearDown(password.dispose);
    addTearDown(correoFocus.dispose);
    addTearDown(passwordFocus.dispose);

    var registrations = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.5),
            viewInsets: EdgeInsets.only(bottom: 260),
          ),
          child: LoginLayout(
            formKey: GlobalKey<FormState>(),
            correoController: correo,
            correoFocusNode: correoFocus,
            correoValidator: (_) => null,
            passwordController: password,
            passwordFocusNode: passwordFocus,
            passwordValidator: (_) => null,
            passwordVisible: false,
            onTogglePassword: () {},
            onForgotPassword: () {},
            onSignIn: () {},
            onRegister: () => registrations++,
            onAppleSignIn: () {},
            appleLoading: false,
            loginLoading: false,
            showAppleSignIn: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Continuar con Apple'));
    await tester.ensureVisible(find.textContaining('Regístrate'));
    await tester.tap(find.textContaining('Regístrate'));
    expect(registrations, 1);
    expect(tester.takeException(), isNull);
  });
}
