import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:hulp/registro/pages/service_booking/booking_args_store.dart';
import 'package:hulp/registro/pages/service_booking/booking_success_page.dart';
import 'package:hulp/registro/pages/service_booking/forma_pago_reserva_page.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es');
  });

  testWidgets('selección muestra el recargo solo para pago en app',
      (tester) async {
    FormaPagoReserva? elegida;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      return TextButton(
        onPressed: () async {
          elegida = await Navigator.of(context).push<FormaPagoReserva>(
            MaterialPageRoute(
                builder: (_) => const FormaPagoReservaPage(
                      servicio: 'Limpieza 6 horas',
                      precio: 119900,
                      inicial: FormaPagoReserva.app,
                    )),
          );
        },
        child: const Text('Abrir'),
      );
    })));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Pagar por el app'), findsOneWidget);
    expect(find.text('Recargo por pagar en el app (5 %)'), findsOneWidget);
    expect(find.text(r'$125.895'), findsNWidgets(2));
    await tester.tap(find.text('Pago directo'));
    await tester.pumpAndSettle();
    expect(find.text('Recargo por pagar en el app (5 %)'), findsNothing);
    expect(find.text(r'$119.900'), findsNWidgets(4));
    await tester.tap(find.text('Agendar'));
    await tester.pumpAndSettle();
    expect(elegida, FormaPagoReserva.directo);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pago directo muestra confirmación con ticket y WhatsApp',
      (tester) async {
    BookingArgsStore.set(BookingSuccessArgsData(
      solicitudId: '#1490',
      serviceName: 'Limpieza 6 horas',
      serviceDesc: '',
      servicePrice: r'$119.900',
      serviceImage: '',
      fecha: DateTime(2026, 10, 15),
      hora: '08:00',
      ciudad: 'Bogotá',
      direccion: 'Calle 1',
      pagoDirecto: true,
    ));
    await tester.pumpWidget(const MaterialApp(home: BookingSuccessPage()));
    await tester.pumpAndSettle();
    expect(find.text('Tu solicitud quedó registrada'), findsOneWidget);
    expect(find.text('Solicitud #1490'), findsOneWidget);
    expect(find.text('Confirmar por WhatsApp'), findsOneWidget);
    expect(find.textContaining('311 7640067'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
