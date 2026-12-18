import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const bambooTranscribeUrl =
    'https://7vzho3lxd4fmv673tofvoczhwi0xaasb.lambda-url.ap-south-1.on.aws/irrl/ai/bamboo/transcribe';
// Local sample server, restore while the hosted backend is down:
// const bambooTranscribeUrl = 'http://172.20.10.2:5050/ai/bamboo/transcribe';

class BambooAiException implements Exception {
  const BambooAiException({this.offline = false});

  /// True when the server could not be reached at all (no internet, DNS,
  /// refused connection or a timeout), as opposed to a bad reply.
  final bool offline;
}

class BambooReply {
  const BambooReply({required this.transcript, required this.answer, this.audio, this.mime, this.error});

  final String transcript;
  final String answer;
  final Uint8List? audio;
  final String? mime;
  final String? error;
}

final _endpoint = Uri.parse(bambooTranscribeUrl);
var _requestCount = 0;

/// Debug-only log line for everything that goes to and comes back from the
/// backend. Release builds print nothing.
void _log(String message) {
  if (kDebugMode) debugPrint('[bamboo] $message', wrapWidth: 1000);
}

Future<BambooReply> askBamboo(String text, {http.Client? client}) {
  final id = ++_requestCount;
  _log('#$id -> POST $_endpoint (text) chars=${text.length} text="$text"');
  return _send(id, client, (httpClient) {
    return httpClient.post(
      _endpoint,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );
  });
}

Future<BambooReply> transcribeBambooAudio(String path, {http.Client? client}) {
  final id = ++_requestCount;
  return _send(id, client, (httpClient) async {
    final size = await File(path).length();
    _log('#$id -> POST $_endpoint (audio) file=$path bytes=$size');
    final request = http.MultipartRequest('POST', _endpoint);
    request.files.add(await http.MultipartFile.fromPath('audio', path, filename: 'question.m4a'));
    final streamed = await httpClient.send(request);
    return http.Response.fromStream(streamed);
  });
}

Future<BambooReply> _send(int id, http.Client? client, Future<http.Response> Function(http.Client client) send) async {
  final httpClient = client ?? http.Client();
  final owned = client == null;
  final clock = Stopwatch()..start();
  try {
    final response = await send(httpClient).timeout(const Duration(seconds: 60));
    _log(
      '#$id <- status=${response.statusCode} in ${clock.elapsedMilliseconds}ms '
      'content-type=${response.headers['content-type']} bytes=${response.bodyBytes.length}',
    );
    final Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException catch (error) {
      _log('#$id <- body is not JSON ($error). Raw body: ${_clip(response.body)}');
      throw const BambooAiException();
    }
    if (body is! Map) {
      _log('#$id <- body is JSON but not an object: ${_clip(response.body)}');
      throw const BambooAiException();
    }
    _log('#$id <- body ${_readable(body)}');
    final reply = _reply(id, body);
    _log(
      '#$id <- parsed transcript="${reply.transcript}" '
      'answer="${reply.answer}" error=${reply.error} '
      'audioMime=${reply.mime} audioBytes=${reply.audio?.length ?? 0}',
    );
    if (response.statusCode != 200 && reply.error == null) {
      _log('#$id <- non-200 status with no error message, treating as a failure');
      throw const BambooAiException();
    }
    return reply;
  } on BambooAiException {
    rethrow;
  } catch (error, stack) {
    _log(
      '#$id xx failed after ${clock.elapsedMilliseconds}ms before a usable body: '
      '${error.runtimeType}: $error',
    );
    if (kDebugMode) debugPrintStack(stackTrace: stack, maxFrames: 6);
    final offline = error is SocketException || error is TimeoutException || error is http.ClientException;
    throw BambooAiException(offline: offline);
  } finally {
    if (owned) httpClient.close();
  }
}

/// The body as indented JSON, with the base64 audio replaced by its length so
/// the log stays readable.
String _readable(Map body) {
  final copy = Map<String, Object?>.from(body.map((key, value) => MapEntry('$key', value)));
  final audio = copy['audio_base64'];
  if (audio is String) copy['audio_base64'] = '<${audio.length} base64 chars>';
  return _clip(const JsonEncoder.withIndent('  ').convert(copy));
}

String _clip(String text, [int max = 4000]) =>
    text.length <= max ? text : '${text.substring(0, max)}… (${text.length - max} more chars)';

BambooReply _reply(int id, Map body) {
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
      _log('#$id <- audio_base64 failed to decode: $error');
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
