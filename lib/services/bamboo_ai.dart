import 'dart:convert';

import 'package:http/http.dart' as http;

const bambooTranscribeUrl =
    'https://7vzho3lxd4fmv673tofvoczhwi0xaasb.lambda-url.ap-south-1.on.aws/ai/bamboo/transcribe';

class BambooAiException implements Exception {}

final _endpoint = Uri.parse(bambooTranscribeUrl);

Future<String> askBamboo(String text, {http.Client? client}) {
  return _send(client, (httpClient) {
    return httpClient.post(
      _endpoint,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );
  });
}

Future<String> transcribeBambooAudio(String path, {http.Client? client}) {
  return _send(client, (httpClient) async {
    final request = http.MultipartRequest('POST', _endpoint);
    request.files.add(await http.MultipartFile.fromPath('audio', path, filename: 'question.m4a'));
    final streamed = await httpClient.send(request);
    return http.Response.fromStream(streamed);
  });
}

Future<String> _send(http.Client? client, Future<http.Response> Function(http.Client client) send) async {
  final httpClient = client ?? http.Client();
  final owned = client == null;
  try {
    final response = await send(httpClient).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw BambooAiException();
    final body = jsonDecode(response.body);
    final transcript = body is Map ? body['transcript'] : null;
    if (transcript is! String || transcript.trim().isEmpty) throw BambooAiException();
    return transcript.trim();
  } catch (error) {
    if (error is BambooAiException) rethrow;
    throw BambooAiException();
  } finally {
    if (owned) httpClient.close();
  }
}
