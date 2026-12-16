import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:hulp/flutter_flow/hulp_colors.dart';
import 'package:hulp/registro/login/login_layout.dart';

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

  testWidgets('centra cabecera y conserva las acciones del login',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final email = TextEditingController();
    final password = TextEditingController();
    final emailFocus = FocusNode();
    final passwordFocus = FocusNode();
    addTearDown(email.dispose);
    addTearDown(password.dispose);
    addTearDown(emailFocus.dispose);
    addTearDown(passwordFocus.dispose);

    var signIns = 0;
    var recoveries = 0;
    var registrations = 0;
    var toggles = 0;
    var google = 0;
    var guests = 0;

    await tester.pumpWidget(MaterialApp(
      home: LoginLayout(
        emailController: email,
        emailFocusNode: emailFocus,
        emailValidator: (_) => null,
        passwordController: password,
        passwordFocusNode: passwordFocus,
        passwordValidator: (_) => null,
        passwordVisible: false,
        signingIn: false,
        onTogglePassword: () => toggles++,
        onForgotPassword: () => recoveries++,
        onSignIn: () => signIns++,
        onRegister: () => registrations++,
        onGoogleSignIn: () => google++,
        onAppleSignIn: () {},
        onFacebookSignIn: () {},
        onGuest: () => guests++,
        showApple: false,
        showFacebook: false,
        version: '2.3.9',
      ),
    ));
    await tester.pumpAndSettle();

    for (final label in ['Hulp', 'App de usuarios', 'Bienvenido de nuevo']) {
      expect(tester.getCenter(find.text(label)).dx, closeTo(195, 1));
    }
    expect(find.text('Versión 2.3.9'), findsOneWidget);
    expect(find.text('Iniciar sesión con Apple'), findsNothing);
    expect(find.text('Iniciar sesión con Facebook'), findsNothing);

    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();
    final field =
        tester.widget<InputDecorator>(find.byType(InputDecorator).first);
    expect((field.decoration.prefixIcon! as Icon).color, HulpColors.brand);
    await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
    await tester.enterText(find.byType(TextFormField).last, 'clave123');
    expect(email.text, 'a@b.com');
    expect(password.text, 'clave123');

    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.tap(find.text('Regístrate'));
    await tester.ensureVisible(find.text('Iniciar sesión con Google'));
    await tester.tap(find.text('Iniciar sesión con Google'));
    await tester.tap(find.text('Explorar Hulp como invitado'));
    expect([toggles, recoveries, signIns, registrations, google, guests],
        [1, 1, 1, 1, 1, 1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'permite llegar a Apple y versión con pantalla baja y texto grande',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final email = TextEditingController();
    final password = TextEditingController();
    final emailFocus = FocusNode();
    final passwordFocus = FocusNode();
    addTearDown(email.dispose);
    addTearDown(password.dispose);
    addTearDown(emailFocus.dispose);
    addTearDown(passwordFocus.dispose);

    var apple = 0;
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.5),
          viewInsets: EdgeInsets.only(bottom: 260),
        ),
        child: LoginLayout(
          emailController: email,
          emailFocusNode: emailFocus,
          emailValidator: (_) => null,
          passwordController: password,
          passwordFocusNode: passwordFocus,
          passwordValidator: (_) => null,
          passwordVisible: false,
          signingIn: false,
          onTogglePassword: () {},
          onForgotPassword: () {},
          onSignIn: () {},
          onRegister: () {},
          onGoogleSignIn: () {},
          onAppleSignIn: () => apple++,
          onFacebookSignIn: () {},
          onGuest: () {},
          showApple: true,
          showFacebook: false,
          version: '2.3.9',
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Iniciar sesión con Apple'));
    await tester.tap(find.text('Iniciar sesión con Apple'));
    await tester.ensureVisible(find.text('Versión 2.3.9'));
    expect(apple, 1);
    expect(tester.takeException(), isNull);
  });
}
