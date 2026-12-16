import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:hulp/backend/supabase/supabase.dart';
import 'package:hulp/components/cuadricula_categorias_widget.dart';
import 'package:hulp/components/menu_bar_widget.dart';
import 'package:hulp/components/tarjeta_servicio_widget.dart';
import 'package:hulp/flutter_flow/hulp_colors.dart';
import 'package:hulp/index.dart' show DetallesWidget, LoginWidget;
import 'package:hulp/registro/pages/busquedas/busquedas_widget.dart';
import 'package:hulp/registro/pages/categorias/categorias_widget.dart';
import 'package:hulp/registro/pages/home_page/inicio_destacados.dart';
import 'package:hulp/registro/pages/home_page/inicio_encabezado.dart';
import 'package:hulp/registro/pages/service_booking/booking_args_store.dart';
import 'package:hulp/registro/pages/servicios/servicios_widget.dart';
import 'package:hulp/registro/pages/subcategorias/subcategorias_widget.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  Future<void> useScreen(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('el catálogo y los enlaces directos consultan servicios activos',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    final consultas = <Map<String, String>>[];
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() => Supabase.initialize(
          url: 'https://catalogo.test',
          anonKey: 'test-key',
          debug: false,
          httpClient: MockClient((request) async {
            expect(request.url.path, '/rest/v1/servicios');
            final filtros = request.url.queryParameters;
            consultas.add(filtros);
            return http.Response(
              jsonEncode(filtros.containsKey('id')
                  ? []
                  : [
                      {
                        'id': 'activo',
                        'nombre': 'Servicio activo',
                        'estado': 'activo',
                        'precio': 1500.0,
                      },
                    ]),
              200,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }),
        ));
    addTearDown(() => Supabase.instance.dispose());

    await tester.pumpWidget(const MaterialApp(home: BusquedasWidget()));
    await tester.pumpAndSettle();
    expect(find.text('Servicio activo'), findsOneWidget);
    expect(consultas.last['nombre'], 'ilike.%%');
    expect(consultas.last['estado'], 'eq.activo');

    await tester.pumpWidget(
      const MaterialApp(home: ServiciosWidget(subcategoria: 'cerrajeria')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Servicio activo'), findsOneWidget);
    expect(consultas.last['subcategoria_id'], 'eq.cerrajeria');
    expect(consultas.last['estado'], 'eq.activo');

    await tester.pumpWidget(
      const MaterialApp(home: DetallesWidget(servicioId: 'inactivo')),
    );
    await tester.pumpAndSettle();
    expect(consultas.last['id'], 'eq.inactivo');
    expect(consultas.last['estado'], 'eq.activo');
    expect(find.text('Este servicio ya no está disponible.'), findsOneWidget);
    expect(find.text('Agendar servicio'), findsNothing);
  });

  testWidgets('el encabezado coloca búsqueda entre marca y notificaciones',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    var searches = 0;
    var notifications = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        appBar: InicioEncabezado(
          onSearch: () => searches++,
          onNotifications: () => notifications++,
          notificationsEnabled: true,
          twoRows: false,
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final brand = tester.getCenter(find.text('Hulp'));
    final search = tester.getCenter(find.text('Busca un servicio...'));
    final bell =
        tester.getCenter(find.byIcon(Icons.notifications_none_outlined));
    expect(brand.dx, lessThan(search.dx));
    expect(search.dx, lessThan(bell.dx));
    expect((brand.dy - bell.dy).abs(), lessThan(12));
    await tester.tap(find.text('Busca un servicio...'));
    await tester.tap(find.byIcon(Icons.notifications_none_outlined));
    expect(searches, 1);
    expect(notifications, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el encabezado conserva las acciones con ancho estrecho',
      (tester) async {
    await useScreen(tester, const Size(320, 700));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        appBar: InicioEncabezado(
          onSearch: () {},
          onNotifications: () {},
          notificationsEnabled: false,
          twoRows: true,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Busca un servicio...'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el destacado usa datos reales y conserva detalle y agenda',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    final servicio = ServiciosRow({
      'id': 'servicio-1',
      'nombre': 'Limpieza de prueba',
      'descripcion': 'Limpieza del hogar',
      'precio': 99900.0,
      'fotos': <String>[],
      'tiempo': '1 - 2 horas',
    });
    var opened = 0;
    var booked = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: InicioDestacados(
          servicios: Future.value([servicio]),
          onOpen: (_) => opened++,
          onBook: (_) => booked++,
          onRetry: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Servicios destacados'), findsOneWidget);
    expect(find.text('Limpieza de prueba'), findsOneWidget);
    expect(find.text('1 - 2 horas'), findsOneWidget);
    expect(tester.getTopLeft(find.text('1 - 2 horas')).dy,
        lessThan(tester.getTopLeft(find.text('Limpieza de prueba')).dy));
    expect(find.text('Desde \$99.900 COP'), findsOneWidget);
    expect(find.bySemanticsLabel('Servicio destacado 1 de 1'), findsNothing);
    await tester.tap(find.text('Agendar'));
    expect(booked, 1);
    expect(opened, 0);
    await tester.tap(find.text('Limpieza de prueba'));
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el indicador sigue el destacado al deslizar y volver',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    final servicios = [
      for (final nombre in ['Plomería', 'Limpieza', 'Jardinería'])
        ServiciosRow({
          'id': nombre,
          'nombre': nombre,
          'descripcion': '',
          'precio': 50000.0,
          'fotos': <String>[],
        }),
    ];
    ServiciosRow? agendado;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: InicioDestacados(
          servicios: Future.value(servicios),
          onOpen: (_) {},
          onBook: (servicio) => agendado = servicio,
          onRetry: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final carrusel = find.byType(PageView);
    final primerPunto = find.bySemanticsLabel('Servicio destacado 1 de 3');
    final segundoPunto = find.bySemanticsLabel('Servicio destacado 2 de 3');
    expect(primerPunto, findsOneWidget);
    await tester.timedDrag(
      carrusel,
      const Offset(-250, 0),
      const Duration(milliseconds: 450),
    );
    await tester.pumpAndSettle();
    expect(segundoPunto, findsOneWidget);
    expect(primerPunto, findsNothing);
    expect(find.text('Limpieza').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Agendar').hitTestable());
    expect(agendado?.id, 'Limpieza');

    await tester.timedDrag(
      carrusel,
      const Offset(250, 0),
      const Duration(milliseconds: 450),
    );
    await tester.pumpAndSettle();
    expect(primerPunto, findsOneWidget);
    expect(segundoPunto, findsNothing);
  });

  testWidgets('sin destacados no queda un título aislado', (tester) async {
    await useScreen(tester, const Size(390, 844));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: InicioDestacados(
          servicios: Future.value([]),
          onOpen: (_) {},
          onBook: (_) {},
          onRetry: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Servicios destacados'), findsNothing);
  });

  testWidgets('sin duración registrada no se inventan horas', (tester) async {
    await useScreen(tester, const Size(390, 844));
    final servicio = ServiciosRow({
      'id': 'servicio-sin-tiempo',
      'nombre': 'Servicio sin duración',
      'descripcion': 'Descripción de prueba',
      'precio': 50000.0,
      'fotos': <String>[],
    });
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: InicioDestacados(
          servicios: Future.value([servicio]),
          onOpen: (_) {},
          onBook: (_) {},
          onRetry: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.schedule_outlined), findsNothing);
    expect(find.text('1 - 2 horas'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el destacado no desborda en pantalla estrecha y texto ampliado',
      (tester) async {
    await useScreen(tester, const Size(320, 700));
    final servicio = ServiciosRow({
      'id': 'servicio-2',
      'nombre': 'Servicio de limpieza prolongado',
      'descripcion':
          'Una descripción extensa de ejemplo para comprobar el diseño',
      'precio': 120000.0,
      'fotos': <String>[],
      'tiempo': '2horas',
    });
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: InicioDestacados(
            servicios: Future.value([servicio]),
            onOpen: (_) {},
            onBook: (_) {},
            onRetry: () {},
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Agendar'), findsOneWidget);
    expect(find.text('2 horas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('los destacados largos se adaptan a distintas escalas',
      (tester) async {
    await useScreen(tester, const Size(320, 700));
    final servicios = [
      for (final duracion in ['2horas', ''])
        ServiciosRow({
          'id': 'servicio-$duracion',
          'nombre': 'Mantenimiento especializado de instalaciones del hogar',
          'descripcion':
              'Descripción extensa del servicio para comprobar el ajuste del contenido.',
          'precio': 120000.0,
          'fotos': <String>[],
          'tiempo': duracion,
        }),
    ];
    for (final caso in [
      (320.0, 1.0),
      (320.0, 1.3),
      (320.0, 2.0),
      (390.0, 1.0),
      (600.0, 1.3),
    ]) {
      final (ancho, escala) = caso;
      tester.view.physicalSize = Size(ancho, 700);
      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(escala),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: InicioDestacados(
              servicios: Future.value(servicios),
              onOpen: (_) {},
              onBook: (_) {},
              onRetry: () {},
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final boton = find.text('Agendar').first;
      await tester.ensureVisible(boton);
      await tester.pumpAndSettle();
      expect(boton.hitTestable(), findsOneWidget, reason: 'Caso $caso');
      expect(tester.takeException(), isNull, reason: 'Caso $caso');
    }
  });

  testWidgets('Servicios filtra sin tildes y conserva la búsqueda al regresar',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    var cargas = 0;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(CategoriasWidget.routePath),
              child: const Text('Ver todos'),
            ),
          ),
        ),
        GoRoute(
          path: CategoriasWidget.routePath,
          builder: (_, __) => CategoriasWidget(
            cargarCategorias: () async {
              cargas++;
              return [
                _categoria('plomeria', 'Plomería'),
                _categoria('acabados', 'Acabados'),
              ];
            },
          ),
        ),
        GoRoute(
          name: SubcategoriasWidget.routeName,
          path: SubcategoriasWidget.routePath,
          builder: (_, state) {
            final json = state.uri.queryParameters['rowcategoria']!;
            final fila = jsonDecode(json) as Map<String, dynamic>;
            return Scaffold(body: Text('Subcategorías de ${fila['id']}'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Ver todos'));
    await tester.pumpAndSettle();

    final buscador = find.byType(TextField);
    expect(tester.getCenter(find.text('Acabados')).dx,
        lessThan(tester.getCenter(find.text('Plomería')).dx));
    await tester.enterText(buscador, '  PLOMERIA ');
    await tester.pumpAndSettle();
    expect(find.text('Acabados'), findsNothing);
    await tester.tap(find.text('Plomería'));
    await tester.pumpAndSettle();
    expect(find.text('Subcategorías de plomeria'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('  PLOMERIA '), findsOneWidget);
    expect(find.text('Plomería'), findsOneWidget);

    await tester.enterText(buscador, 'no coincide');
    await tester.pumpAndSettle();
    expect(
        find.text('No encontramos categorías con ese nombre.'), findsOneWidget);
    await tester.tap(find.text('Limpiar búsqueda'));
    await tester.pumpAndSettle();
    expect(find.text('Acabados'), findsOneWidget);
    expect(find.text('Plomería'), findsOneWidget);
    expect(cargas, 1);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Ver todos'), findsOneWidget);
  });

  testWidgets('Servicios admite nombres largos, imágenes inválidas y scroll',
      (tester) async {
    await useScreen(tester, const Size(320, 700));
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: CategoriasWidget(
        cargarCategorias: () async => [
          _categoria('a', 'Acabados'),
          _categoria('e', 'Electrodomésticos', imagen: 'file:///'),
          _categoria('j', 'Jardinería'),
          _categoria('l', 'Limpieza'),
          _categoria('m', 'Maestro de Obra'),
          _categoria('p', 'Plomería'),
          _categoria('x', 'Prueba',
              imagen: 'https://example.invalid/icono.png'),
          _categoria('t', 'Todero'),
        ],
      ),
    ));
    await tester.pumpAndSettle();
    final electro = find.text('Electrodomésticos');
    expect(electro.hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.local_laundry_service_outlined), findsOneWidget);
    await tester.drag(find.byType(GridView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Todero').hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.category_outlined), findsOneWidget);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(find.text('Inicio').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Servicios distingue un error del catálogo vacío y permite reintentar',
      (tester) async {
    var cargas = 0;
    await tester.pumpWidget(MaterialApp(
      home: CategoriasWidget(
        cargarCategorias: () async {
          if (cargas++ == 0) throw StateError('sin conexión');
          return [];
        },
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No pudimos cargar las categorías.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Todavía no hay categorías disponibles.'), findsOneWidget);
  });

  testWidgets('Subcategorías abre los servicios de la tarjeta elegida',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    var cargas = 0;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(SubcategoriasWidget.routePath),
              child: const Text('Ir a Plomería'),
            ),
          ),
        ),
        GoRoute(
          path: SubcategoriasWidget.routePath,
          builder: (_, __) => SubcategoriasWidget(
            rowcategoria: _categoria('plomeria', 'Plomería'),
            cargarSubcategorias: (categoriaId) async {
              expect(categoriaId, 'plomeria');
              cargas++;
              return [_subcategoria('tuberias', 'Tuberías')];
            },
          ),
        ),
        GoRoute(
          name: ServiciosWidget.routeName,
          path: ServiciosWidget.routePath,
          builder: (_, estado) => Scaffold(
            body: Text(
                'Servicios de ${estado.uri.queryParameters['subcategoria']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Ir a Plomería'));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.text('Plomería')).style?.color,
        HulpColors.textPrimary);
    expect(tester.widget<Text>(find.text('Tuberías')).style?.color,
        HulpColors.brand);
    expect(find.bySemanticsLabel(RegExp('Tuberías')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.image_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Servicios de tuberias'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Tuberías'), findsOneWidget);
    expect(cargas, 1);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Ir a Plomería'), findsOneWidget);
  });

  testWidgets(
      'Subcategorías admite texto ampliado y deja espacio sobre la barra',
      (tester) async {
    await useScreen(tester, const Size(320, 640));
    const descripcion = 'Instalación de griferías, sanitarios, lavamanos, '
        'lavaplatos, llaves de paso y tuberías';
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: SubcategoriasWidget(
        rowcategoria: _categoria('plomeria', 'Plomería'),
        cargarSubcategorias: (_) async => [
          _subcategoria(
            'instalaciones',
            'Instalaciones',
            descripcion: descripcion,
            imagen: 'file:///',
          ),
          _subcategoria('destape', 'Destape'),
          _subcategoria('fugas', 'Fugas'),
          _subcategoria('personalizado', 'Personalizado'),
          _subcategoria('reparaciones', 'Reparaciones',
              imagen: 'https://example.invalid/foto.png'),
        ],
      ),
    ));
    await tester.pumpAndSettle();
    final texto = find.text(descripcion);
    final tarjeta = find.ancestor(of: texto, matching: find.byType(InkWell));
    expect(texto.hitTestable(), findsOneWidget);
    expect(
        tester.getRect(tarjeta).contains(tester.getBottomRight(texto)), isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    final ultima = find.ancestor(
      of: find.text('Reparaciones'),
      matching: find.byType(InkWell),
    );
    final barra = find.byType(MenuBarWidget);
    expect(
        find.descendant(
            of: ultima, matching: find.byIcon(Icons.image_outlined)),
        findsOneWidget);
    expect(tester.getTopLeft(barra).dy - tester.getBottomLeft(ultima).dy,
        closeTo(18, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('la lista de servicios mantiene precio, búsqueda y acciones',
      (tester) async {
    await useScreen(tester, const Size(320, 700));
    final reparaciones = [
      ServiciosRow({
        'id': 'llaves',
        'nombre': 'Reparación - Llaves de Paso',
        'descripcion': 'Visita para reparación de llaves de paso',
        'precio': 56900.0,
        'fotos': <String>[],
      }),
      ServiciosRow({
        'id': 'lavamanos',
        'nombre': 'Reparación - Lavamanos',
        'descripcion': 'Visita para revisar grifos y conexiones',
        'precio': 60900.0,
        'fotos': ['https://example.invalid/foto.png'],
      }),
    ];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => ServiciosWidget(
            subcategoria: 'reparaciones',
            cargarServicios: (id) async {
              expect(id, 'reparaciones');
              return reparaciones;
            },
          ),
        ),
        GoRoute(
          name: DetallesWidget.routeName,
          path: DetallesWidget.routePath,
          builder: (_, estado) => Scaffold(
            body:
                Text('Detalle de ${estado.uri.queryParameters['servicioId']}'),
          ),
        ),
        GoRoute(
          name: LoginWidget.routeName,
          path: LoginWidget.routePath,
          builder: (_, __) => const Scaffold(body: Text('Iniciar sesión')),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(ServiceStore.limpiar);

    await tester.pumpWidget(MaterialApp.router(
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
    ));
    await tester.pumpAndSettle();
    final primerPrecio = find.text('Desde \$56.900 COP');
    expect(tester.widget<Text>(primerPrecio).style?.color, HulpColors.brand);

    await tester.enterText(find.byType(TextField), 'grifos');
    await tester.pumpAndSettle();
    expect(primerPrecio, findsNothing);
    expect(find.text('Desde \$60.900 COP').hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    final masInformacion = find.byType(OutlinedButton);
    final agendar = find.byType(FilledButton);
    expect(tester.getCenter(masInformacion).dy,
        closeTo(tester.getCenter(agendar).dy, 1));
    expect(tester.getSize(masInformacion).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(agendar).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Más información'));
    await tester.pumpAndSettle();
    expect(find.text('Detalle de lavamanos'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agendar'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(ServiceStore.consume()?.id, 'lavamanos');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Buscar servicios usa las mismas tarjetas y filtra al escribir',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    final consultas = <String>[];
    final servicios = [
      ServiciosRow({
        'id': 'tubos',
        'nombre': 'Cambio Tubos',
        'descripcion': 'Servicio de cambio de tuberías',
        'precio': 119900.0,
      }),
      ServiciosRow({
        'id': 'lavamanos',
        'nombre': 'Reparación - Lavamanos',
        'descripcion': 'Visita para reparar el lavamanos',
        'precio': 56900.0,
      }),
    ];
    await tester.pumpWidget(MaterialApp(
      home: BusquedasWidget(
        buscarServicios: (termino) async {
          consultas.add(termino);
          return servicios
              .where((fila) =>
                  fila.nombre.toLowerCase().contains(termino.toLowerCase()))
              .toList();
        },
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(TarjetaServicioWidget), findsNWidgets(2));
    expect(find.text('Desde \$119.900 COP'), findsOneWidget);

    final campo = find.byType(TextField);
    await tester.enterText(campo, 'Lava');
    await tester.pump(const Duration(milliseconds: 150));
    await tester.enterText(campo, ' Lavamanos ');
    await tester.pump(const Duration(milliseconds: 299));
    expect(consultas, ['']);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(consultas, ['', 'Lavamanos']);
    expect(find.text('Cambio Tubos'), findsNothing);
    expect(find.text('Desde \$56.900 COP'), findsOneWidget);
    expect(find.text('Más información'), findsOneWidget);
    expect(find.text('Agendar'), findsOneWidget);

    await tester.enterText(campo, 'sin coincidencias');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(consultas, ['', 'Lavamanos', 'sin coincidencias']);
    expect(
        find.text('Sin resultados para «sin coincidencias»'), findsOneWidget);
  });

  testWidgets('seis categorías reales forman dos columnas compactas',
      (tester) async {
    await useScreen(tester, const Size(390, 844));
    final names = [
      'Acabados',
      'Cerrajería',
      'Electricidad',
      'Electrodomésticos',
      'Jardinería',
      'Limpieza',
    ];
    final categorias = [
      for (var i = 0; i < names.length; i++)
        CategoriasRow({
          'id': 'cat-$i',
          'nombre': names[i],
          'estado': 'activo',
        }),
    ];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: CuadriculaCategoriasWidget(
            categorias: Future.value(categorias),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    for (final name in names) {
      expect(find.text(name), findsOneWidget);
    }
    expect(tester.getTopLeft(find.text('Acabados')).dy,
        closeTo(tester.getTopLeft(find.text('Cerrajería')).dy, 1));
    expect(tester.getTopLeft(find.text('Acabados')).dx,
        lessThan(tester.getTopLeft(find.text('Cerrajería')).dx));
    expect(tester.takeException(), isNull);
  });
}

CategoriasRow _categoria(String id, String nombre, {String? imagen}) =>
    CategoriasRow({
      'id': id,
      'nombre': nombre,
      'estado': 'activo',
      'imagen_url': imagen,
    });

SubcategoriasRow _subcategoria(
  String id,
  String nombre, {
  String? descripcion,
  String? imagen,
}) =>
    SubcategoriasRow({
      'id': id,
      'categoria_id': 'plomeria',
      'nombre': nombre,
      'descripcion': descripcion,
      'estado': 'activo',
      'imagen_url': imagen,
    });
