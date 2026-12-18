import 'dart:io';

import 'package:bamboo_labs/services/bamboo_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  Matcher failsWith({required bool offline}) =>
      throwsA(isA<BambooAiException>().having((error) => error.offline, 'offline', offline));

  test('no connection is reported as offline', () {
    final client = MockClient((_) async => throw const SocketException('Failed host lookup'));
    expect(askBamboo('hello', client: client), failsWith(offline: true));
  });

  test('a broken reply from a reachable server is not offline', () {
    final client = MockClient((_) async => http.Response('<html>Bad gateway</html>', 502));
    expect(askBamboo('hello', client: client), failsWith(offline: false));
  });

  test('a good reply comes through', () async {
    final client = MockClient((_) async => http.Response('{"transcript":"hello","answer":"Namaste"}', 200));
    final reply = await askBamboo('hello', client: client);
    expect(reply.answer, 'Namaste');
  });
}
