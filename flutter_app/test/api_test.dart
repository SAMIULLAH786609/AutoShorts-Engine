import 'package:autoshorts_app/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('reads dashboard data from the studio API', () async {
    final api = StudioApi(client: MockClient((request) async {
      expect(request.url.path, '/api/dashboard');
      return http.Response('{"total_videos": 12}', 200);
    }));
    final result = await api.request('GET', '/dashboard');
    expect(result['total_videos'], 12);
    api.close();
  });

  test('shows API error details', () async {
    final api = StudioApi(
        client: MockClient(
            (_) async => http.Response('{"detail":"Request failed"}', 400)));
    await expectLater(
        api.request('GET', '/dashboard'), throwsA(isA<ApiError>()));
    api.close();
  });
}
