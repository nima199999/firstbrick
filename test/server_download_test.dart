import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/services/sync_service.dart';
import 'package:khesht/utils/constants.dart';

void main() {
  test('failed page rolls back and resumes from the saved cursor', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final dio = Dio();
    addTearDown(db.close);
    addTearDown(() => dio.close(force: true));

    final app = AppRepository(
      db.fetchDao,
      db.appLogDao,
      db.summaryDao,
      db.monthlyReportDao,
      db.bankDao,
    );
    final people = PersonRepository(
      db.personDao,
      db.personRoleDao,
      db.addressDao,
    );
    const firstUuid = '00000000-0000-4000-8000-000000000001';
    const secondUuid = '00000000-0000-4000-8000-000000000002';
    const firstSnapshot = '2026-11-27T12:00:00+00:00';
    const secondSnapshot = '2026-11-27T12:01:00+00:00';
    final requests = <Map<String, dynamic>>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.uri.path, endsWith('/sync/person-page'));
          final query = request.queryParameters;
          requests.add(Map.of(query));
          final incremental = query['since'] != null;
          final firstPage = !query.containsKey('cursor');
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {
                'data': {
                  'table': TableNames.personTable,
                  'snapshot': incremental ? secondSnapshot : firstSnapshot,
                  'records': [
                    if (!incremental)
                      {
                        'id': firstPage ? 1 : 2,
                        'uuid': firstPage ? firstUuid : secondUuid,
                        'name': 'Person',
                        'organization': 0,
                        'kind': 0,
                        'monthly_salary': 0,
                        'daily_salary': 0,
                        'hourly_salary': 0,
                      },
                  ],
                  'next_cursor': !incremental && firstPage ? '1' : null,
                },
              },
            ),
          );
        },
      ),
    );

    var pagesSaved = 0;
    Future<void> download() => SyncService.fetchAll(
      null,
      {
        TableNames.personTable: (rows) async {
          final inserted = await people.insertPersons(rows);
          if (++pagesSaved == 2) throw StateError('Interrupted local insert');
          return inserted;
        },
      },
      checkpointStore: app,
      client: dio,
    );

    await expectLater(
      download(),
      throwsA(
        isA<SyncDownloadException>().having(
          (error) => error.cause.toString(),
          'failed operation',
          contains('Interrupted local insert'),
        ),
      ),
    );
    expect((await db.select(db.person).get()).map((person) => person.uuid), [
      firstUuid,
    ]);
    expect(await app.getLatestFetchedAt(), isNull);

    await download();
    expect(requests[2], requests[1]);
    expect(requests[2]['cursor'], '1');
    expect(requests[2]['snapshot'], firstSnapshot);
    expect((await db.select(db.person).get()).map((person) => person.uuid), [
      firstUuid,
      secondUuid,
    ]);
    expect(
      (await app.getLatestFetchedAt())?.toUtc(),
      DateTime.parse(firstSnapshot),
    );

    await download();
    expect(requests.last['since'], firstSnapshot);
    expect(requests.last.containsKey('cursor'), isFalse);
    expect(
      (await app.getLatestFetchedAt())?.toUtc(),
      DateTime.parse(secondSnapshot),
    );
  });
}
