import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiError implements Exception {
  final String message;
  const ApiError(this.message);
  @override
  String toString() => message;
}

class StudioApi {
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://autoshorts-engine.onrender.com',
  );
  final http.Client client;
  String? token;
  StudioApi({http.Client? client}) : client = client ?? http.Client();

  Future<dynamic> request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final uri = Uri.parse(
      '${baseUrl.replaceFirst(RegExp(r'/$'), '')}/api$path',
    );
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);
    try {
      final streamed = await client
          .send(request)
          .timeout(const Duration(seconds: 40));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 40));
      final dynamic data = response.body.isEmpty
          ? null
          : jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = data is Map ? data['detail'] : null;
        throw ApiError(
          detail is String
              ? detail
              : 'Request failed (${response.statusCode}).',
        );
      }
      return data;
    } on ApiError {
      rethrow;
    } catch (_) {
      throw const ApiError(
        'Cannot reach the server. Check your connection and try again.',
      );
    }
  }

  void close() => client.close();
}
