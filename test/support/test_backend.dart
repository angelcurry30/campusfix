import 'dart:convert';
import 'dart:async';
import 'package:flutter_test/flutter_test.dart' show Fake;
import 'package:yet_another_json_isolate/yet_another_json_isolate.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:campusfix/services/supabase_report_repository.dart';

/// Servidor HTTP en memoria exclusivo de pruebas; no se importa desde lib/.
class TestBackend {
  bool offline = false, rejectWrites = false;
  bool failReloadAfterDelete = false;
  Completer<void>? writeGate;
  final requests = <http.Request>[];
  final category = <String, dynamic>{
    'codigo': 'furniture',
    'nombre': 'Mobiliario',
  };
  final priority = <String, dynamic>{
    'codigo': 'high',
    'nombre': 'Alta',
    'orden': 8,
  };
  final statuses = <Map<String, dynamic>>[
    {
      'codigo': 'received',
      'nombre': 'Recibido',
      'orden': 1,
      'descripcion': 'Recibido en el servidor',
    },
    {
      'codigo': 'review',
      'nombre': 'En revisión',
      'orden': 2,
      'descripcion': 'En revisión por mantenimiento',
    },
    {
      'codigo': 'scheduled',
      'nombre': 'Programado',
      'orden': 5,
      'descripcion': 'Fecha de atención programada',
    },
  ];
  final location = <String, dynamic>{
    'id': 1,
    'nombre': 'Edificio A',
    'requiere_detalle': false,
  };
  List<Map<String, dynamic>> get locations => [
    location,
    {'id': 2, 'nombre': 'Otra ubicación', 'requiere_detalle': true},
  ];
  late final List<Map<String, dynamic>> reports = [
    row(1, 'Silla registrada en el servidor', 'received'),
  ];
  late final List<Map<String, dynamic>> events = [event(1, 1, 'received')];
  late final List<Map<String, dynamic>> notices = [notice(1, 1)];
  late final http.Client httpClient = MockClient((request) async {
    final result = await handle(request);
    return http.Response.bytes(
      result.bodyBytes,
      result.statusCode,
      headers: result.headers,
      request: request,
    );
  });
  late final client = SupabaseClient(
    'https://example.supabase.co',
    'public-test-key',
    httpClient: httpClient,
    isolate: TestJsonCodec(),
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  late final repository = SupabaseReportRepository(client);
  Map<String, dynamic> row(int id, String title, String status) => {
    'id': id,
    'titulo': title,
    'descripcion': 'Registro devuelto por el servidor',
    'categoria_codigo': 'furniture',
    'prioridad_codigo': 'high',
    'estado_codigo': status,
    'ubicacion_id': 1,
    'ubicacion_detalle': null,
    'creado_en': '2026-12-01T12:00:00Z',
    'categorias': category,
    'prioridades': priority,
    'estados_reporte': statuses.firstWhere((s) => s['codigo'] == status),
    'ubicaciones': location,
    'evidencias': <dynamic>[],
  };
  Map<String, dynamic> event(int id, int reportId, String status) => {
    'id': id,
    'reporte_id': reportId,
    'estado_codigo': status,
    'registrado_en': '2026-12-01T12:00:00Z',
    'estados_reporte': statuses.firstWhere((s) => s['codigo'] == status),
  };
  Map<String, dynamic> notice(int id, int eventId) => {
    'id': id,
    'historial_id': eventId,
    'creado_en': '2026-12-01T12:00:00Z',
    'leida_en': null,
  };
  Future<http.Response> handle(http.Request request) async {
    requests.add(request);
    if (offline) throw http.ClientException('Sin conexión de prueba');
    final table = request.url.pathSegments.last;
    if (request.method != 'GET') await writeGate?.future;
    if (request.method != 'GET' && rejectWrites) {
      return response({'message': 'Acceso denegado', 'code': '42501'}, 403);
    }
    if (table == 'reportes' && request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final created = row(
        reports.length + 1,
        body['titulo'] as String,
        'received',
      );
      created.addAll(body);
      created['ubicaciones'] = locations.firstWhere(
        (l) => l['id'] == created['ubicacion_id'],
      );
      reports.add(created);
      events.add(event(events.length + 1, created['id'] as int, 'received'));
      notices.add(notice(notices.length + 1, events.last['id'] as int));
      return response(created, 201);
    }
    if (table == 'notificaciones' && request.method == 'PATCH') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      for (final item in notices) {
        item['leida_en'] = body['leida_en'];
      }
      return http.Response('', 204);
    }
    if (table == 'reportes' && request.method == 'PATCH') {
      final id = int.parse(request.url.queryParameters['id']!.substring(3));
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final index = reports.indexWhere((r) => r['id'] == id);
      if (index < 0) {
        return response({'code': 'PGRST116', 'message': 'No rows'}, 406);
      }
      final oldStatus = reports[index]['estado_codigo'];
      reports[index] = {...reports[index], ...body};
      reports[index]['ubicaciones'] = locations.firstWhere(
        (l) => l['id'] == reports[index]['ubicacion_id'],
      );
      reports[index]['estados_reporte'] = statuses.firstWhere(
        (s) => s['codigo'] == reports[index]['estado_codigo'],
      );
      if (oldStatus != reports[index]['estado_codigo']) {
        events.add(
          event(
            events.length + 1,
            id,
            reports[index]['estado_codigo'] as String,
          ),
        );
        notices.add(notice(notices.length + 1, events.last['id'] as int));
      }
      return response(reports[index]);
    }
    if (table == 'reportes' && request.method == 'DELETE') {
      final id = int.parse(request.url.queryParameters['id']!.substring(3));
      final found = reports.any((r) => r['id'] == id);
      final eventIds = events
          .where((e) => e['reporte_id'] == id)
          .map((e) => e['id'])
          .toSet();
      reports.removeWhere((r) => r['id'] == id);
      events.removeWhere((e) => e['reporte_id'] == id);
      notices.removeWhere((n) => eventIds.contains(n['historial_id']));
      if (failReloadAfterDelete) offline = true;
      return response(
        found
            ? [
                {'id': id},
              ]
            : <dynamic>[],
      );
    }
    return response(switch (table) {
      'categorias' => [category],
      'prioridades' => [priority],
      'estados_reporte' => statuses,
      'ubicaciones' => locations,
      'reportes' => reports,
      'historial_estados' => events,
      'notificaciones' => notices,
      _ => <dynamic>[],
    });
  }

  http.Response response(Object data, [int status = 200]) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Elimina la necesidad de un isolate real dentro del reloj falso de widgets.
class TestJsonCodec extends Fake implements YAJsonIsolate {
  @override
  Future<dynamic> decode(String source) async => jsonDecode(source);
  @override
  Future<String> encode(Object? value) async => jsonEncode(value);
  @override
  Future<void> initialize() async {}
  @override
  Future<void> dispose() async {}
}
