import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:talento_hulp/backend/schema/structs/items_recibo_struct.dart';
import 'package:talento_hulp/components/item_widget.dart';
import 'package:talento_hulp/flutter_flow/recibo_item_helpers.dart';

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

  test('calcula cantidades decimales con punto y coma decimal', () {
    for (final cantidad in ['1.5', '1,5']) {
      final importes = calcularImportesItem(
        esMaterial: true,
        cantidad: cantidad,
        precio: '2000',
      )!;
      expect(importes.cantidad, 1.5);
      expect(importes.precioUnitario, 2000);
      expect(importes.total, 3000);
    }
    expect(
      calcularImportesItem(esMaterial: true, cantidad: '0', precio: '2000'),
      isNull,
    );
    expect(
      calcularImportesItem(esMaterial: true, cantidad: 'abc', precio: '2000'),
      isNull,
    );
    expect(
      calcularImportesItem(esMaterial: false, cantidad: '', precio: '2000,5')!
          .total,
      2000.5,
    );
  });

  testWidgets('agrega el material decimal con el mismo total de la vista', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    ItemsReciboStruct? agregado;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                child: SingleChildScrollView(
                  child: ItemWidget(action: (item) async => agregado = item),
                ),
              ),
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    expect(campos, findsNWidgets(3));
    await tester.enterText(campos.at(0), 'Material de prueba');
    await tester.enterText(campos.at(1), '1.5');
    await tester.enterText(campos.at(2), '2000');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('3,000.00'), findsOneWidget);
    await tester.tap(find.text('Agregar '));
    await tester.pumpAndSettle();
    expect(agregado?.cantidad, 1.5);
    expect(agregado?.precioUnitario, 2000);
    expect(agregado?.total, 3000);
  });
}
