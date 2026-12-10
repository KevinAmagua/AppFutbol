import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://api.football-data.org/v4';
  static const String matchesEndpoint = '/matches';
  static const String authHeader = 'X-Auth-Token';
  static String get apiKey => dotenv.env['FOOTBALL_API_KEY']?.trim() ?? '';
}
