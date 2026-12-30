import 'package:codeit_crm/core/api.dart';
import 'package:codeit_crm/core/theme.dart';
import 'package:codeit_crm/ui/data.dart';
import 'package:codeit_crm/ui/kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// PagedList: search / pull-to-refresh reload the list, a local filter keeps
/// loading pages until something matches, and a failed first page shows the error.
void main() {
  final asked = <Map<String, dynamic>>[];
  var failFirst = false;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    asked.clear();
    failFirst = false;
    Api.I.dio.interceptors
      ..clear()
      ..add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            asked.add(Map.of(o.queryParameters));
            if (failFirst) {
              return h.reject(
                DioException(
                  requestOptions: o,
                  response: Response(
                    requestOptions: o,
                    statusCode: 500,
                    data: {
                      'error': {'message': 'boom'},
                    },
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
            }
            final page = o.queryParameters['page'] as int;
            final q = (o.queryParameters['q'] ?? '') as String;
            // 3 pages; only page 3 has an unread item
            final rows = [
              for (var i = 1; i <= 2; i++)
                {
                  'id': page * 10 + i,
                  'name': '${q.isEmpty ? 'row' : q}-$page-$i',
                  'is_read': page < 3 || i == 1,
                },
            ];
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 200,
                data: {
                  'data': rows,
                  'meta': {'current_page': page, 'last_page': 3, 'total': 6},
                },
              ),
            );
          },
        ),
      );
  });

  // the list's skeleton and the search cursor animate forever, so pumpAndSettle never settles
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Widget app(PagedList list) => MaterialApp(
    theme: buildTheme(Ci.darkTokens),
    home: Scaffold(body: list),
  );

  PagedList list({bool Function(dynamic)? where, Key? key}) => PagedList(
    key: key,
    path: 'items',
    where: where == null ? null : (o) => where(o),
    empty: 'nothing',
    item: (c, o) => Text(o.s('name')),
  );

  testWidgets('search reloads the list with the typed text', (t) async {
    await t.pumpWidget(app(list()));
    await settle(t);
    expect(find.text('row-1-1'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'abc');
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    expect(asked.last['q'], 'abc');
    expect(asked.last['page'], 1);
    expect(find.text('abc-1-1'), findsOneWidget);
    expect(find.text('row-1-1'), findsNothing);
  });

  testWidgets('refresh() reloads from page 1', (t) async {
    final key = GlobalKey<PagedListState>();
    await t.pumpWidget(app(list(key: key)));
    await settle(t);
    asked.clear();
    key.currentState!.refresh(); // resolved while pumping
    await settle(t);
    expect(asked.single['page'], 1);
    expect(find.text('row-1-1'), findsOneWidget);
  });

  testWidgets('a local filter loads more pages until something matches', (
    t,
  ) async {
    await t.pumpWidget(app(list(where: (o) => !o.b('is_read'))));
    await settle(t);
    expect(find.text('row-3-2'), findsOneWidget);
    expect(find.text('row-1-1'), findsNothing);
    expect(asked.map((q) => q['page']), [1, 2, 3]);
  });

  testWidgets('a local filter with no match shows the empty message', (
    t,
  ) async {
    await t.pumpWidget(app(list(where: (o) => false)));
    await settle(t);
    expect(find.text('nothing'), findsOneWidget);
  });

  testWidgets('a failed first page shows the error, not a skeleton', (t) async {
    failFirst = true;
    await t.pumpWidget(app(list()));
    await settle(t);
    expect(find.byType(ErrorState), findsOneWidget);
  });
}
