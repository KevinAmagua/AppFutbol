import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partidos_futbol/core/constants/api_constants.dart';
import 'package:partidos_futbol/core/network/dio_client.dart';
import 'package:partidos_futbol/features/daily_matches/data/datasources/daily_matches_remote_datasource.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  test('loads the env key into Dio and maps the matches response', () async {
    final dio = DioClient.create();
    RequestOptions? capturedRequest;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: <String, dynamic>{
                'matches': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 42,
                    'utcDate': '2026-12-10T18:00:00Z',
                    'status': 'SCHEDULED',
                    'competition': <String, dynamic>{'name': 'Liga de prueba'},
                    'homeTeam': <String, dynamic>{'name': 'Local FC'},
                    'awayTeam': <String, dynamic>{'name': 'Visitante FC'},
                    'score': <String, dynamic>{
                      'fullTime': <String, dynamic>{'home': null, 'away': null},
                    },
                  },
                ],
              },
            ),
          );
        },
      ),
    );

    final matches = await DailyMatchesRemoteDataSource(dio)
        .getMatchesByDate(DateTime(2026, 12, 10));

    final authHeader = capturedRequest!.headers.entries
        .where(
          (entry) =>
              entry.key.toLowerCase() == ApiConstants.authHeader.toLowerCase(),
        )
        .toList();

    expect(authHeader, hasLength(1));
    expect(authHeader.single.value == ApiConstants.apiKey, isTrue);
    expect(capturedRequest!.queryParameters['dateFrom'], '2026-12-10');
    expect(capturedRequest!.queryParameters['dateTo'], '2026-12-10');
    expect(matches, hasLength(1));
    expect(matches.single.id, 42);
    expect(matches.single.homeTeam, 'Local FC');
    expect(matches.single.awayTeam, 'Visitante FC');
    expect(matches.single.scoreOrVs, 'vs');
  });
}
