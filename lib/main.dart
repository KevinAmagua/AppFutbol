import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/network/dio_client.dart';
import 'features/daily_matches/data/datasources/daily_matches_remote_datasource.dart';
import 'features/daily_matches/data/repositories/daily_matches_repository_impl.dart';
import 'features/daily_matches/domain/usecases/get_matches_by_date_usecase.dart';
import 'features/daily_matches/presentation/pages/daily_matches_page.dart';
import 'features/match_detail/data/datasources/match_detail_remote_datasource.dart';
import 'features/match_detail/data/repositories/match_detail_repository_impl.dart';
import 'features/match_detail/domain/usecases/get_match_detail_usecase.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final dio = DioClient.create();
  final dataSource = DailyMatchesRemoteDataSource(dio);
  final repository = DailyMatchesRepositoryImpl(dataSource);
  final getMatchesByDate = GetMatchesByDateUseCase(repository);
  final detailDataSource = MatchDetailRemoteDataSource(dio);
  final detailRepository = MatchDetailRepositoryImpl(detailDataSource);
  final getMatchDetail = GetMatchDetailUseCase(detailRepository);

  runApp(
    MyApp(
      getMatchesByDateUseCase: getMatchesByDate,
      getMatchDetailUseCase: getMatchDetail,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.getMatchesByDateUseCase,
    required this.getMatchDetailUseCase,
  });

  final GetMatchesByDateUseCase getMatchesByDateUseCase;
  final GetMatchDetailUseCase getMatchDetailUseCase;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0B5D3B);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Partidos de hoy',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF5F8F6),
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
          ),
        ),
      ),
      home: DailyMatchesPage(
        getMatchesByDateUseCase: getMatchesByDateUseCase,
        getMatchDetailUseCase: getMatchDetailUseCase,
      ),
    );
  }
}
