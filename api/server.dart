import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';
import 'dart:convert';

import 'model/api_request.dart';
import 'model/bot_stats.dart';
import 'model/waifu_response.dart';

final Router _router = Router()
  ..get('/api/waifu', _waifuHandler)
  ..get('/api/stats', _statsHandler);

Future<Response> _waifuHandler(Request req) async {
  final stopwatch = Stopwatch()..start();

  try {
    final response = await http.get(
      Uri.parse('https://api.waifu.pics/sfw/waifu'),
    );

    stopwatch.stop();

    if (response.statusCode == 200) {
      final waifuResponse = WaifuResponse.fromJson(json.decode(response.body));

      _logApiRequest(
        endpoint: '/api/waifu',
        responseTime: stopwatch.elapsedMilliseconds,
        success: true,
      );

      return Response.ok(
        json.encode(waifuResponse.toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } else {
      _logApiRequest(
        endpoint: '/api/waifu',
        responseTime: stopwatch.elapsedMilliseconds,
        success: false,
        error: 'HTTP ${response.statusCode}',
      );

      return Response.internalServerError(
        body: json.encode({'error': 'Failed to fetch waifu image'}),
      );
    }
  } catch (e) {
    stopwatch.stop();

    _logApiRequest(
      endpoint: '/api/waifu',
      responseTime: stopwatch.elapsedMilliseconds,
      success: false,
      error: e.toString(),
    );

    return Response.internalServerError(
      body: json.encode({'error': 'Error: $e'}),
    );
  }
}

void _logApiRequest({
  required String endpoint,
  required int responseTime,
  required bool success,
  String? error,
}) {
  final request = ApiRequest(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    endpoint: endpoint,
    timestamp: DateTime.now(),
    responseTime: responseTime,
    success: success,
    error: error,
  );

  print('API Request: ${request.toJson()}');
}

Future<Response> _statsHandler(Request req) async {
  final stats = BotStats(
    totalRequests: 150,
    successfulRequests: 145,
    failedRequests: 5,
    uniqueUsers: 25,
    categoryUsage: {'waifu': 100, 'neko': 30, 'shinobu': 20},
    lastUpdated: DateTime.now(),
  );

  return Response.ok(
    json.encode(stats.toJson()),
    headers: {'Content-Type': 'application/json'},
  );
}

void main() async {
  final staticHandler = createStaticHandler(
    'web',
    defaultDocument: 'index.html',
  );

  final cascade = Cascade().add(_router.call).add(staticHandler);
  final server = await io.serve(cascade.handler, 'localhost', 3030);

  print('Сервер запущен на http://localhost:${server.port}');
}
