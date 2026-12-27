import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:talento_hulp/backend/solicitudes_stream.dart';

void main() {
  test(
      'la Directa cruzada permanece en Entrantes y se desbloquea al liberar el horario',
      () async {
    var consultasCruces = 0;
    final cliente = SupabaseClient(
      'https://solicitudes.test',
      'test-key',
      httpClient: MockClient((request) async {
        final cuerpo = switch (request.url.path) {
          '/rest/v1/solicitudes_servicio' =>
            '[{"id":"oferta","tipo_asignacion":"directa"}]',
          '/rest/v1/rpc/solicitud_directa_cruces_talento_v1' =>
            ++consultasCruces == 1 ? '[{"solicitud_id":"oferta"}]' : '[]',
          _ => throw StateError('Ruta inesperada: ${request.url.path}'),
        };
        return http.Response(cuerpo, 200,
            request: request, headers: {'content-type': 'application/json'});
      }),
    );
    addTearDown(cliente.dispose);
    final stream = SolicitudesStream(
      cliente,
      verificarCrucesDirectas: true,
      refreshInterval: const Duration(milliseconds: 10),
    ).eq('estado', 'entrantes');
    expect(await stream.take(2).toList(), [
      [
        {'id': 'oferta', 'tipo_asignacion': 'directa', 'cruce_horario': true}
      ],
      [
        {'id': 'oferta', 'tipo_asignacion': 'directa'}
      ],
    ]);
  });

  test('Entrantes actualiza por servidor y recupera la lista tras un error',
      () async {
    var consultas = 0;
    final cliente = SupabaseClient(
      'https://solicitudes.test',
      'test-key',
      httpClient: MockClient((request) async {
        expect(request.url.path, '/rest/v1/solicitudes_servicio');
        expect(request.url.queryParameters['estado'], 'eq.entrantes');
        final (cuerpo, estado) = switch (++consultas) {
          2 => ('{"message":"Sin conexión"}', 503),
          >= 4 => ('[]', 200),
          _ => ('[{"id":"oferta"}]', 200),
        };
        return http.Response(cuerpo, estado,
            request: request, headers: {'content-type': 'application/json'});
      }),
    );
    addTearDown(cliente.dispose);
    final stream = SolicitudesStream(
      cliente,
      refreshInterval: const Duration(milliseconds: 10),
    ).eq('estado', 'entrantes');
    const abierta = [
      {'id': 'oferta'},
    ];

    await expectLater(
      stream,
      emitsInOrder([
        abierta,
        emitsError(isA<PostgrestException>()),
        abierta,
        isEmpty,
      ]),
    );
  });
}
