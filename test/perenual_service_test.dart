import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plantpal/services/perenual_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// a perenual search answer with one plant
final _fernResults = jsonEncode({
  'data': [
    {
      'id': 1,
      'common_name': 'boston fern',
      'scientific_name': ['Nephrolepis exaltata'],
      'other_name': <String>[],
      'default_image': null,
    },
  ],
  'current_page': 1,
  'last_page': 1,
  'total': 1,
});

void main() {
  final perenual = PerenualService.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    perenual.apiKeyForTesting = 'test-key';
  });

  // runs [search] with a fake internet that answers every request with
  // [status] and [body], and returns the requests that were sent
  Future<List<http.Request>> withServer(
    int status,
    String body,
    Future<void> Function() search,
  ) async {
    final sent = <http.Request>[];
    await http.runWithClient(
      search,
      () => MockClient((request) async {
        sent.add(request);
        return http.Response(body, status);
      }),
    );
    return sent;
  }

  group('plant search', () {
    test('finds plants and only asks for indoor ones', () async {
      late List<String> names;
      final sent = await withServer(200, _fernResults, () async {
        final page = await perenual.searchPlants('Fern');
        names = page.results.map((p) => p.commonName).toList();
      });

      expect(names, ['Boston Fern']);
      expect(sent.single.url.queryParameters['q'], 'fern');
      expect(sent.single.url.queryParameters['indoor'], '1');
    });

    test('a repeated search is loaded from the cache', () async {
      final sent = await withServer(200, _fernResults, () async {
        await perenual.searchPlants('boston fern');
        await perenual.searchPlants('  Boston Fern ');
      });

      expect(sent, hasLength(1));
    });

    test('a search saved on the device skips the internet', () async {
      // a search from an earlier app session, saved an hour ago
      SharedPreferences.setMockInitialValues({
        'perenual_cache:https://perenual.com/api/v2/species-list'
            '?q=cactus&page=1&indoor=1': jsonEncode({
          'savedAt': DateTime.now()
              .subtract(const Duration(hours: 1))
              .millisecondsSinceEpoch,
          'body': jsonDecode(_fernResults),
        }),
      });

      late int found;
      final sent = await withServer(500, '', () async {
        found = (await perenual.searchPlants('cactus')).results.length;
      });

      expect(sent, isEmpty);
      expect(found, 1);
    });
  });

  group('plant search errors show a clear message', () {
    Future<String> errorFor(int status, String body, String query) async {
      late String message;
      await withServer(status, body, () async {
        try {
          await perenual.searchPlants(query);
          message = 'no error';
        } on PerenualException catch (e) {
          message = e.message;
        }
      });
      return message;
    }

    test('daily limit reached', () async {
      expect(await errorFor(429, 'Too many requests', 'limit'),
          'Daily plant search limit reached. Please try again tomorrow.');
    });

    test('plant needs a paid plan', () async {
      expect(await errorFor(429, 'Upgrade Plans To Premium', 'paid'),
          'Care details for this plant need a paid Perenual plan.');
    });

    test('bad API key', () async {
      expect(await errorFor(401, '', 'badkey'),
          'The Perenual API key was rejected. Check that it is valid.');
    });

    test('plant not found', () async {
      expect(await errorFor(404, '', 'missing'),
          'That plant could not be found.');
    });

    test('server error', () async {
      expect(await errorFor(500, '', 'server'),
          'The plant database returned an error (500).');
    });

    test('no internet connection', () async {
      late String message;
      await http.runWithClient(
        () async {
          try {
            await perenual.searchPlants('offline');
          } on PerenualException catch (e) {
            message = e.message;
          }
        },
        () => MockClient((_) => throw http.ClientException('offline')),
      );

      expect(message,
          'Could not reach the plant database. Check your connection and try again.');
    });
  });
}
