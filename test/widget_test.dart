import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partidos_futbol/features/daily_matches/domain/entities/match_entity.dart';
import 'package:partidos_futbol/features/daily_matches/domain/repositories/daily_matches_repository.dart';
import 'package:partidos_futbol/features/daily_matches/domain/usecases/get_matches_by_date_usecase.dart';
import 'package:partidos_futbol/features/daily_matches/presentation/pages/daily_matches_page.dart';
import 'package:partidos_futbol/features/match_detail/domain/entities/match_detail_entity.dart';
import 'package:partidos_futbol/features/match_detail/domain/repositories/match_detail_repository.dart';
import 'package:partidos_futbol/features/match_detail/domain/usecases/get_match_detail_usecase.dart';

void main() {
  testWidgets('shows exact empty state when selected date has no matches', (
    tester,
  ) async {
    await tester.pumpWidget(_appWithRepository(_FakeRepository(const [])));
    await tester.pumpAndSettle();

    expect(
      find.text('No hay partidos programados en esta fecha'),
      findsOneWidget,
    );
  });

  testWidgets('shows grouped match details for today', (tester) async {
    final repository = _FakeRepository([
      _match(
        homeTeam: 'Local FC',
        awayTeam: 'Visitante FC',
        status: 'SCHEDULED',
      ),
      _match(
        homeTeam: 'Equipo A',
        awayTeam: 'Equipo B',
        status: 'FINISHED',
        homeGoals: 2,
        awayGoals: 1,
      ),
    ]);

    await tester.pumpWidget(_appWithRepository(repository));
    await tester.pumpAndSettle();

    expect(find.text('Liga de prueba'), findsOneWidget);
    expect(find.text('Local FC'), findsOneWidget);
    expect(find.text('Visitante FC'), findsOneWidget);
    expect(find.text('vs'), findsOneWidget);
    expect(find.text('19:30'), findsWidgets);
    expect(find.text('2 - 1'), findsOneWidget);
  });

  testWidgets('shows a user-friendly message when loading fails', (
    tester,
  ) async {
    await tester.pumpWidget(_appWithRepository(_FakeRepository.failure()));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No se pudieron cargar los partidos'),
      findsOneWidget,
    );
  });

  testWidgets('shows centered circular progress while loading', (tester) async {
    final completer = Completer<List<MatchEntity>>();
    await tester.pumpWidget(
      _appWithRepository(_FakeRepository.pending(completer)),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(CircularProgressIndicator),
        matching: find.byType(Center),
      ),
      findsOneWidget,
    );

    completer.complete(const []);
    await tester.pumpAndSettle();
  });

  testWidgets('selecting a date requests that date and updates the list', (
    tester,
  ) async {
    final repository = _FakeRepository([
      _match(homeTeam: 'Visitante del futuro', awayTeam: 'Rival'),
    ]);
    await tester.pumpWidget(_appWithRepository(repository));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    await tester.tap(find.byTooltip('Seleccionar fecha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${tomorrow.day}').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(repository.requestedDates, hasLength(2));
    expect(
      repository.requestedDates.last,
      DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
    );
    expect(find.text('Visitante del futuro'), findsOneWidget);
    expect(
      find.text(
        '${tomorrow.year.toString().padLeft(4, '0')}-'
        '${tomorrow.month.toString().padLeft(2, '0')}-'
        '${tomorrow.day.toString().padLeft(2, '0')}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('canceling date picker preserves date, list, and request count', (
    tester,
  ) async {
    final repository = _FakeRepository([
      _match(homeTeam: 'Partido conservado', awayTeam: 'Rival'),
    ]);
    await tester.pumpWidget(_appWithRepository(repository));
    await tester.pumpAndSettle();

    final currentDate = find.text(_formatDate(DateTime.now()));
    await tester.tap(find.byTooltip('Seleccionar fecha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repository.requestedDates, hasLength(1));
    expect(currentDate, findsOneWidget);
    expect(find.text('Partido conservado'), findsOneWidget);
  });

  testWidgets('opens full match detail and omits unavailable optional fields', (
    tester,
  ) async {
    final listRepository = _FakeRepository([
      _match(homeTeam: 'Local FC', awayTeam: 'Visitante FC'),
    ]);
    final detailRepository = _FakeMatchDetailRepository(
      _matchDetail(matchday: null, venue: '  '),
    );
    await tester.pumpWidget(
      _appWithRepository(listRepository, detailRepository: detailRepository),
    );
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    await tester.tap(find.byTooltip('Seleccionar fecha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${tomorrow.day}').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Local FC'));
    await tester.pumpAndSettle();

    expect(detailRepository.requestedIds, [42]);
    expect(find.text('Local FC  1 - 0  Visitante FC'), findsOneWidget);
    expect(find.text('Liga de prueba'), findsOneWidget);
    expect(find.text('España'), findsOneWidget);
    expect(find.text('Fecha'), findsOneWidget);
    expect(find.text('10/12/2026'), findsOneWidget);
    expect(find.text('Hora local'), findsOneWidget);
    expect(find.text('Jornada'), findsNothing);
    expect(find.text('Estadio'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Local FC'), findsOneWidget);
    expect(listRepository.requestedDates, hasLength(2));
    expect(find.text(_formatDate(tomorrow)), findsOneWidget);
  });

  testWidgets('shows matchday and venue when they are available', (
    tester,
  ) async {
    final detailRepository = _FakeMatchDetailRepository(
      _matchDetail(
        matchday: 7,
        venue: 'Estadio Central',
        status: 'SCHEDULED',
        homeGoals: null,
        awayGoals: null,
      ),
    );
    await tester.pumpWidget(
      _appWithRepository(
        _FakeRepository([
          _match(homeTeam: 'Local FC', awayTeam: 'Visitante FC'),
        ]),
        detailRepository: detailRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Local FC'));
    await tester.pumpAndSettle();

    expect(find.text('Jornada'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Estadio'), findsOneWidget);
    expect(find.text('Estadio Central'), findsOneWidget);
    expect(find.text('Local FC  vs  Visitante FC'), findsOneWidget);
  });
}

MatchEntity _match({
  String homeTeam = 'Local',
  String awayTeam = 'Visitante',
  String status = 'SCHEDULED',
  int? homeGoals,
  int? awayGoals,
}) {
  return MatchEntity(
    id: 42,
    homeTeam: homeTeam,
    awayTeam: awayTeam,
    leagueName: 'Liga de prueba',
    localStartTime: DateTime(2026, 12, 10, 19, 30),
    status: status,
    homeGoals: homeGoals,
    awayGoals: awayGoals,
  );
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

Widget _appWithRepository(
  DailyMatchesRepository repository, {
  _FakeMatchDetailRepository? detailRepository,
}) {
  final useCase = GetMatchesByDateUseCase(repository);
  final detailUseCase = GetMatchDetailUseCase(
    detailRepository ??
        _FakeMatchDetailRepository(_matchDetail(matchday: null, venue: null)),
  );
  return MaterialApp(
    home: DailyMatchesPage(
      getMatchesByDateUseCase: useCase,
      getMatchDetailUseCase: detailUseCase,
    ),
  );
}

MatchDetailEntity _matchDetail({
  int? matchday,
  String? venue,
  String status = 'FINISHED',
  int? homeGoals = 1,
  int? awayGoals = 0,
}) {
  return MatchDetailEntity(
    id: 42,
    homeTeam: 'Local FC',
    awayTeam: 'Visitante FC',
    status: status,
    leagueName: 'Liga de prueba',
    countryName: 'España',
    localDateTime: DateTime(2026, 12, 10, 19, 30),
    homeGoals: homeGoals,
    awayGoals: awayGoals,
    matchday: matchday,
    venue: venue,
  );
}

class _FakeMatchDetailRepository implements MatchDetailRepository {
  _FakeMatchDetailRepository(this.detail);

  final MatchDetailEntity detail;
  final List<int> requestedIds = [];

  @override
  Future<MatchDetailEntity> getMatchDetail(int matchId) async {
    requestedIds.add(matchId);
    return detail;
  }
}

class _FakeRepository implements DailyMatchesRepository {
  _FakeRepository(this.matches) : _response = null;

  _FakeRepository.failure() : matches = const [], _response = _failedResponse;

  _FakeRepository.pending(Completer<List<MatchEntity>> completer)
    : matches = const [],
      _response = _pendingResponse(completer);

  final List<MatchEntity> matches;
  final Future<List<MatchEntity>> Function(DateTime date)? _response;
  final List<DateTime> requestedDates = [];

  @override
  Future<List<MatchEntity>> getMatchesByDate(DateTime date) {
    requestedDates.add(date);
    return _response?.call(date) ?? Future.value(matches);
  }
}

Future<List<MatchEntity>> _failedResponse(DateTime date) async {
  throw Exception('network unavailable');
}

Future<List<MatchEntity>> Function(DateTime) _pendingResponse(
  Completer<List<MatchEntity>> completer,
) {
  return (date) => completer.future;
}
