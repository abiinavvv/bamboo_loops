import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

const bambooTranscribeUrl =
    'https://7vzho3lxd4fmv673tofvoczhwi0xaasb.lambda-url.ap-south-1.on.aws/ai/bamboo/transcribe';
// Local sample server, restore while the hosted backend is down:
// const bambooTranscribeUrl = 'http://172.20.10.2:5050/ai/bamboo/transcribe';

class BambooAiException implements Exception {}

class BambooReply {
  const BambooReply({
    required this.transcript,
    required this.answer,
    this.audio,
    this.mime,
    this.error,
  });

  final String transcript;
  final String answer;
  final Uint8List? audio;
  final String? mime;
  final String? error;
}

final _endpoint = Uri.parse(bambooTranscribeUrl);

Future<BambooReply> askBamboo(String text, {http.Client? client}) {
  return _send(client, (httpClient) {
    return httpClient.post(
      _endpoint,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );
  });
}

Future<BambooReply> transcribeBambooAudio(String path, {http.Client? client}) {
  return _send(client, (httpClient) async {
    final request = http.MultipartRequest('POST', _endpoint);
    request.files.add(await http.MultipartFile.fromPath('audio', path, filename: 'question.m4a'));
    final streamed = await httpClient.send(request);
    return http.Response.fromStream(streamed);
  });
}

Future<BambooReply> _send(http.Client? client, Future<http.Response> Function(http.Client client) send) async {
  final httpClient = client ?? http.Client();
  final owned = client == null;
  try {
    final response = await send(httpClient).timeout(const Duration(seconds: 60));
    final body = jsonDecode(response.body);
    if (body is! Map) {
      print('bamboo reply status=${response.statusCode} body is not a JSON object');
      throw BambooAiException();
    }
    final reply = _reply(body);
    print(
      'bamboo reply status=${response.statusCode} '
      'transcript="${reply.transcript}" '
      'answer="${reply.answer}" '
      'error=${reply.error} '
      'audioMime=${reply.mime} '
      'audioBytes=${reply.audio?.length ?? 0}',
    );
    if (response.statusCode != 200 && reply.error == null) throw BambooAiException();
    return reply;
  } catch (error) {
    if (error is! BambooAiException) print('bamboo reply failed before a body: $error');
    if (error is BambooAiException) rethrow;
    throw BambooAiException();
  } finally {
    if (owned) httpClient.close();
  }
}

BambooReply _reply(Map body) {
  final transcript = _text(body['transcript']);
  var answer = _text(body['answer']);
  if (answer.isEmpty) answer = _text(body['answer_english']);
  final error = _text(body['error']);
  final mime = _text(body['audio_mime']);
  final encoded = _text(body['audio_base64']);
  Uint8List? audio;
  if (encoded.isNotEmpty) {
    final payload = encoded.startsWith('data:') ? encoded.substring(encoded.indexOf(',') + 1) : encoded;
    try {
      final bytes = base64Decode(payload);
      if (bytes.isNotEmpty) audio = bytes;
    } catch (error) {
      print('bamboo reply audio base64 failed to decode: $error');
    }
  }
  return BambooReply(
    transcript: transcript,
    answer: answer,
    audio: audio,
    mime: mime.isEmpty ? null : mime,
    error: error.isEmpty ? null : error,
  );
}

String _text(Object? value) => value is String ? value.trim() : '';
