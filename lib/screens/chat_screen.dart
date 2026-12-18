import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../services/bamboo_ai.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatMessage {
  const _ChatMessage({
    required this.id,
    required this.text,
    required this.fromUser,
    this.audio,
    this.mime,
    this.thinking = false,
    this.voice = false,
  });

  final int id;
  final String text;
  final bool fromUser;
  final Uint8List? audio;
  final String? mime;

  /// Assistant bubble still waiting for its answer.
  final bool thinking;

  /// User bubble that came from the microphone. Empty text means the clip is
  /// still being transcribed.
  final bool voice;
}

enum _Mode { idle, listening, thinking, speaking }

const _red = Color(0xFFE5484D);

class _ChatScreenState extends State<ChatScreen> {
  static const _rise = Duration(milliseconds: 450);
  static const _think = Duration(milliseconds: 900);
  static const _shortest = Duration(milliseconds: 600);
  static const _longest = Duration(seconds: 60);
  static const _failed = 'The assistant could not answer just now.';
  static const _noInternet = "I can't reach the internet right now. Check your connection, then tap Retry.";

  final _messages = <_ChatMessage>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _http = http.Client();
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  StreamSubscription<Amplitude>? _levelsSub;
  StreamSubscription<void>? _doneSub;
  final _levels = <double>[];
  var _nextId = 0;
  var _recording = false;
  var _hearing = false;
  var _hasText = false;
  DateTime? _recordStart;
  int? _speakingId;

  /// The last attempt could not reach the server at all.
  var _offline = false;

  /// The question that failed because of the connection, so Retry can ask again.
  ({int user, int wait, String text})? _failedTurn;

  @override
  void initState() {
    super.initState();
    _input.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _levelsSub?.cancel();
    _doneSub?.cancel();
    _http.close();
    _player?.stop();
    _player?.dispose();
    _recorder?.dispose();
    _input
      ..removeListener(_onInputChanged)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _chatting => _messages.isNotEmpty;

  _Mode get _mode {
    if (_recording) return _Mode.listening;
    if (_hearing || _messages.any((message) => message.thinking)) return _Mode.thinking;
    if (_speakingId != null) return _Mode.speaking;
    return _Mode.idle;
  }

  AudioRecorder get _mic => _recorder ??= AudioRecorder();

  AudioPlayer get _voice {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _doneSub = player.onPlayerComplete.listen((_) {
      debugPrint('bamboo voice finished speaking id=$_speakingId');
      if (mounted) setState(() => _speakingId = null);
    });
    return _player = player;
  }

  void _onInputChanged() {
    final has = _input.text.trim().isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  Future<String> _clipPath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/bamboo-question.m4a';
  }

  /// Keyboard "send" action.
  void _onCompose() {
    if (_recording) {
      _stopAndAsk();
      return;
    }
    if (_hearing) return;
    _send();
  }

  /// The round button on the right: mic when empty, send when typed, stop
  /// while listening.
  void _onAction() {
    if (_recording) {
      _stopAndAsk();
      return;
    }
    if (_hearing) return;
    if (_hasText) {
      _send();
      return;
    }
    _startListening();
  }

  ({int user, int wait}) _addTurn(String text, {bool voice = false}) {
    final first = !_chatting;
    final user = _ChatMessage(id: _nextId++, text: text, fromUser: true, voice: voice);
    final wait = _ChatMessage(id: _nextId++, text: '', fromUser: false, thinking: true);
    setState(() {
      _messages
        ..add(user)
        ..add(wait);
    });
    if (first) {
      Future<void>.delayed(_rise, _revealLatest);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealLatest());
    }
    return (user: user.id, wait: wait.id);
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.selectionClick();
    FocusManager.instance.primaryFocus?.unfocus();
    _stopSpeaking();
    final started = DateTime.now();
    final turn = _addTurn(text);
    _input.clear();
    _answerTyped(turn, text, started);
  }

  Future<void> _answerTyped(({int user, int wait}) turn, String text, DateTime started) async {
    BambooReply? reply;
    var offline = false;
    try {
      reply = await askBamboo(text, client: _http);
    } on BambooAiException catch (error) {
      offline = error.offline;
    } catch (_) {}
    await _holdThinking(started);
    if (!mounted) return;
    _fill(turn.wait, reply, offline: offline, retry: (user: turn.user, wait: turn.wait, text: text));
  }

  /// Asks the question that failed for lack of a connection again.
  void _retry() {
    final failed = _failedTurn;
    if (failed == null) return;
    _stopSpeaking();
    setState(() {
      _failedTurn = null;
      _messages.removeWhere((message) => message.id == failed.user || message.id == failed.wait);
    });
    _answerTyped(_addTurn(failed.text), failed.text, DateTime.now());
  }

  /// Keeps the thinking dots up for a moment so fast replies don't flash.
  Future<void> _holdThinking(DateTime started) async {
    final remain = _think - DateTime.now().difference(started);
    if (remain > Duration.zero) await Future<void>.delayed(remain);
  }

  /// Replaces a thinking bubble with the reply and starts speaking it.
  void _fill(int id, BambooReply? reply, {bool offline = false, ({int user, int wait, String text})? retry}) {
    final index = _messages.indexWhere((message) => message.id == id);
    if (index == -1) return;
    final error = reply?.error;
    final answer = reply?.answer ?? '';
    final audio = reply != null && error == null ? reply.audio : null;
    final mime = audio == null ? null : reply?.mime;
    debugPrint(
      'bamboo chat reply id=$id failed=${reply == null} error=$error '
      'answerChars=${answer.length} audioBytes=${audio?.length ?? 0}',
    );
    setState(() {
      _offline = offline;
      _failedTurn = offline ? retry : null;
      _messages[index] = _ChatMessage(
        id: id,
        text: offline ? _noInternet : error ?? (answer.isEmpty ? _failed : answer),
        fromUser: false,
        audio: audio,
        mime: mime,
      );
    });
    _revealLatest();
    if (audio != null) _play(id, audio, mime);
  }

  void _setText(int id, String text) {
    final index = _messages.indexWhere((message) => message.id == id);
    if (index == -1) return;
    final old = _messages[index];
    setState(() {
      _messages[index] = _ChatMessage(id: id, text: text, fromUser: old.fromUser, voice: old.voice);
    });
  }

  Future<void> _play(int id, Uint8List bytes, String? mime) async {
    try {
      await _voice.stop();
      final dir = await getTemporaryDirectory();
      final ext = mime != null && mime.contains('wav') ? 'wav' : 'mp3';
      final file = File('${dir.path}/bamboo-reply.$ext');
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      setState(() => _speakingId = id);
      debugPrint('bamboo voice speaking id=$id bytes=${bytes.length} mime=$mime');
      await _voice.play(DeviceFileSource(file.path, mimeType: mime ?? 'audio/mpeg'));
    } catch (error) {
      debugPrint('bamboo voice playback failed: $error');
      if (mounted) setState(() => _speakingId = null);
    }
  }

  void _replay(int id) {
    final index = _messages.indexWhere((message) => message.id == id);
    if (index == -1) return;
    final audio = _messages[index].audio;
    if (audio == null) return;
    debugPrint('bamboo voice replay id=$id');
    _play(id, audio, _messages[index].mime);
  }

  void _stopSpeaking() {
    if (_speakingId == null) return;
    debugPrint('bamboo voice stopped id=$_speakingId');
    _player?.stop();
    setState(() => _speakingId = null);
  }

  void _watchLevels() {
    _levelsSub?.cancel();
    _levels
      ..clear()
      ..addAll(List.filled(28, 0.12));
    _levelsSub = _mic.onAmplitudeChanged(const Duration(milliseconds: 80)).listen((amp) {
      if (!mounted || !_recording) return;
      final level = (0.12 + 0.88 * ((amp.current + 45) / 45)).clamp(0.12, 1.0).toDouble();
      setState(() {
        _levels.add(level);
        if (_levels.length > 28) _levels.removeAt(0);
      });
      final start = _recordStart;
      if (start != null && DateTime.now().difference(start) >= _longest) {
        debugPrint('bamboo mic reached ${_longest.inSeconds}s, sending automatically');
        _stopAndAsk();
      }
    }, onError: (Object error) => debugPrint('bamboo mic level stream failed: $error'));
  }

  void _stopLevels() {
    _levelsSub?.cancel();
    _levelsSub = null;
  }

  Future<void> _startListening() async {
    if (_recording || _hearing) return;
    _stopSpeaking();
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final allowed = await _mic.hasPermission();
      debugPrint('bamboo mic permission=$allowed');
      if (!mounted) return;
      if (!allowed) {
        showToast(context, 'Microphone permission is needed to talk to the assistant.');
        return;
      }
      final path = await _clipPath();
      final clip = File(path);
      if (await clip.exists()) await clip.delete();
      await _mic.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      debugPrint('bamboo mic recording $path');
      if (!mounted) return;
      setState(() {
        _recording = true;
        _recordStart = DateTime.now();
      });
      _watchLevels();
    } catch (error) {
      debugPrint('bamboo mic start failed: $error');
      if (!mounted) return;
      setState(() => _recording = false);
      showToast(context, 'Could not start the microphone.');
    }
  }

  Future<void> _cancelListening() async {
    if (!_recording) return;
    _stopLevels();
    setState(() => _recording = false);
    try {
      await _mic.cancel();
    } catch (error) {
      debugPrint('bamboo mic cancel failed: $error');
    }
    debugPrint('bamboo mic cancelled');
  }

  /// Stops the mic and runs one voice turn: the clip is transcribed and
  /// answered by the backend, and the answer is spoken back.
  Future<void> _stopAndAsk() async {
    if (!_recording) return;
    _stopLevels();
    final start = _recordStart;
    final held = start == null ? Duration.zero : DateTime.now().difference(start);
    setState(() => _recording = false);
    String? path;
    try {
      path = await _mic.stop();
    } catch (error) {
      debugPrint('bamboo mic stop failed: $error');
    }
    final clip = path == null || path.isEmpty ? null : File(path);
    final bytes = clip != null && await clip.exists() ? await clip.length() : 0;
    debugPrint('bamboo mic stopped path=$path bytes=$bytes held=${held.inMilliseconds}ms');
    if (!mounted) return;
    if (clip == null || bytes == 0) {
      showToast(context, 'Could not save that recording.');
      return;
    }
    if (held < _shortest) {
      await clip.delete();
      if (!mounted) return;
      showToast(context, 'Tap the mic, speak, then tap stop.');
      return;
    }

    final started = DateTime.now();
    final turn = _addTurn('', voice: true);
    setState(() => _hearing = true);
    BambooReply? reply;
    var offline = false;
    try {
      reply = await transcribeBambooAudio(clip.path, client: _http);
    } on BambooAiException catch (error) {
      offline = error.offline;
    } catch (_) {
    } finally {
      if (await clip.exists()) await clip.delete();
    }
    if (!mounted) return;

    final spoken = reply?.transcript ?? '';
    if (reply == null || spoken.isEmpty) {
      debugPrint('bamboo voice turn had no transcript error=${reply?.error}');
      setState(() {
        _hearing = false;
        _offline = offline;
        if (offline) _failedTurn = null;
        _messages.removeWhere((message) => message.id == turn.user || message.id == turn.wait);
      });
      showToast(
        context,
        offline
            ? 'No internet. Check your connection and try again.'
            : reply?.error ?? 'Could not catch that. Please try again.',
      );
      return;
    }
    _setText(turn.user, spoken);

    if (reply.answer.isEmpty && reply.error == null) {
      debugPrint('bamboo voice reply had a transcript but no answer, asking with the transcript');
      try {
        reply = await askBamboo(spoken, client: _http);
      } on BambooAiException catch (error) {
        reply = null;
        offline = error.offline;
      } catch (_) {
        reply = null;
      }
    }
    await _holdThinking(started);
    if (!mounted) return;
    setState(() => _hearing = false);
    _fill(turn.wait, reply, offline: offline, retry: (user: turn.user, wait: turn.wait, text: spoken));
  }

  void _revealLatest() {
    if (!mounted || !_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _pinLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  String get _clock {
    final start = _recordStart;
    final held = start == null ? Duration.zero : DateTime.now().difference(start);
    final seconds = held.inSeconds;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  String _status(_Mode mode) {
    switch (mode) {
      case _Mode.listening:
        return 'Listening… tap stop when you\'re done';
      case _Mode.thinking:
        return 'Thinking…';
      case _Mode.speaking:
        return 'Speaking…';
      case _Mode.idle:
        return 'How can I help you?';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    return ColoredBox(
      color: page,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          children: [
            Row(
              children: [
                CircleButton(
                  semanticLabel: 'Back',
                  onTap: state.leaveAssistant,
                  icon: LoopIcon('back', size: 22, color: colors.ink),
                ),
                Expanded(
                  child: Text(
                    'Bamboo assistant',
                    textAlign: TextAlign.center,
                    style: BambooType.display(22, colors.ink),
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _offline
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _OfflineBar(
                        onRetry: _failedTurn == null || _mode != _Mode.idle && _mode != _Mode.speaking ? null : _retry,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 8),
            Expanded(child: _thread(state.name)),
            const SizedBox(height: 8),
            _composer(colors),
          ],
        ),
      ),
    );
  }

  Widget _composer(BambooColors colors) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _recording ? _red.withValues(alpha: 0.5) : colors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_recording)
            Semantics(
              button: true,
              label: 'Cancel recording',
              child: Pressable(
                onTap: _cancelListening,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.line, shape: BoxShape.circle),
                  child: LoopIcon('x', size: 16, color: colors.ink),
                ),
              ),
            ),
          Expanded(
            child: _recording
                ? Row(
                    children: [
                      Expanded(
                        child: _AudioGraph(levels: _levels, color: _red),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(_clock, style: BambooType.body(13, colors.muted, weight: FontWeight.w600)),
                      ),
                    ],
                  )
                : TextField(
                    controller: _input,
                    enabled: !_hearing,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _onCompose(),
                    style: BambooType.body(15, colors.ink),
                    decoration: InputDecoration(
                      hintText: _hearing ? 'Thinking…' : 'Ask anything, or tap the mic',
                      hintStyle: BambooType.body(15, colors.muted),
                      filled: false,
                      isDense: true,
                      contentPadding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
          ),
          _actionButton(colors),
        ],
      ),
    );
  }

  Widget _actionButton(BambooColors colors) {
    final busy = _hearing && !_recording;
    final String icon;
    final String label;
    final Color fill;
    if (_recording) {
      icon = 'stop';
      label = 'Stop and send';
      fill = _red;
    } else if (_hasText) {
      icon = 'send';
      label = 'Send';
      fill = colors.green;
    } else {
      icon = 'mic';
      label = 'Talk to the assistant';
      fill = colors.green;
    }
    final Widget glyph = busy
        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
        : LoopIcon(icon, size: icon == 'stop' ? 14 : 18, color: Colors.white, filled: icon == 'stop');
    return Semantics(
      button: true,
      label: busy ? 'Thinking' : label,
      child: Pressable(
        onTap: busy ? null : _onAction,
        child: _PulseRing(
          active: _recording,
          color: _red,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: busy ? colors.muted : fill, shape: BoxShape.circle),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: KeyedSubtree(key: ValueKey('$icon-$busy'), child: glyph),
            ),
          ),
        ),
      ),
    );
  }

  Widget _thread(String name) {
    final colors = BambooColors.of(context);
    final chatting = _chatting;
    final mode = _mode;
    final level = mode == _Mode.listening && _levels.isNotEmpty ? _levels.last : 0.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        const welcome = 148.0 + 22 + 34 + 6 + 22 + 22 + 40;
        final openGap = ((constraints.maxHeight - welcome) / 2).clamp(12.0, 240.0);
        return ListView(
          controller: _scroll,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            AnimatedContainer(duration: _rise, curve: Curves.easeInOutCubic, height: chatting ? 4 : openGap),
            Center(
              child: Pressable(
                onTap: mode == _Mode.speaking ? _stopSpeaking : null,
                child: AnimatedContainer(
                  duration: _rise,
                  curve: Curves.easeInOutCubic,
                  width: chatting ? 64 : 148,
                  height: chatting ? 64 : 148,
                  child: _Orb(lively: mode != _Mode.idle, level: level),
                ),
              ),
            ),
            AnimatedPadding(
              duration: _rise,
              curve: Curves.easeInOutCubic,
              padding: EdgeInsets.only(top: chatting ? 10 : 22, bottom: chatting ? 2 : 6),
              child: Text('Hello, $name', textAlign: TextAlign.center, style: BambooType.display(28, colors.ink)),
            ),
            AnimatedPadding(
              duration: _rise,
              curve: Curves.easeInOutCubic,
              padding: EdgeInsets.only(bottom: chatting ? 14 : 0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _status(mode),
                  key: ValueKey(mode),
                  textAlign: TextAlign.center,
                  style: BambooType.body(16, mode == _Mode.listening ? _red : colors.muted),
                ),
              ),
            ),
            ClipRect(
              child: AnimatedAlign(
                duration: _rise,
                curve: Curves.easeInOutCubic,
                alignment: Alignment.topCenter,
                heightFactor: chatting ? 0 : 1,
                child: AnimatedOpacity(
                  duration: _rise,
                  curve: Curves.easeInOutCubic,
                  opacity: chatting ? 0 : 1,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _PromptPill(label: 'Talk to me', onTap: _startListening),
                        _PromptPill(
                          label: 'Find products',
                          onTap: () {
                            final state = AppScope.of(context);
                            state.setSettlement('');
                            state.setTab(AppTab.market);
                          },
                        ),
                        _PromptPill(label: 'Learn bamboo', onTap: () => AppScope.of(context).setTab(AppTab.learn)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            for (final message in _messages)
              _Bubble(
                message: message,
                speaking: message.id == _speakingId,
                onTick: message.fromUser ? null : _pinLatest,
                onPlay: () => _replay(message.id),
                onStop: _stopSpeaking,
              ),
          ],
        );
      },
    );
  }
}

/// A soft ring that pulses outward around its child while [active].
class _PulseRing extends StatefulWidget {
  const _PulseRing({required this.active, required this.color, required this.child});

  final bool active;
  final Color color;
  final Widget child;

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _motion.repeat();
  }

  @override
  void didUpdateWidget(_PulseRing old) {
    super.didUpdateWidget(old);
    if (widget.active && !_motion.isAnimating) _motion.repeat();
    if (!widget.active && _motion.isAnimating) _motion.reset();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motion,
      builder: (context, child) =>
          CustomPaint(painter: widget.active ? _RingPainter(_motion.value, widget.color) : null, child: child),
      child: widget.child,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2;
    final paint = Paint()..color = color.withValues(alpha: 0.35 * (1 - progress));
    canvas.drawCircle(center, base + 6 * progress, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color;
}

class _AudioGraph extends StatelessWidget {
  const _AudioGraph({required this.levels, required this.color});

  final List<double> levels;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        height: 40,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Each bar is 3px wide with a 4px gap; show only the newest bars
            // that fit so narrow composers never overflow.
            final fit = ((constraints.maxWidth + 4) / 7).floor().clamp(0, levels.length);
            final shown = levels.sublist(levels.length - fit);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  SizedBox(
                    width: 3,
                    height: math.max(4, 32 * shown[i]),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Orb extends StatefulWidget {
  const _Orb({this.lively = false, this.level = 0});

  /// Breathes faster while the assistant is listening, thinking or speaking.
  final bool lively;

  /// Latest microphone level (0..1); swells the orb while the user talks.
  final double level;

  @override
  State<_Orb> createState() => _OrbState();
}

class _OrbState extends State<_Orb> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: _pace)..repeat(reverse: true);
  }

  Duration get _pace => Duration(milliseconds: widget.lively ? 1100 : 3200);

  @override
  void didUpdateWidget(_Orb old) {
    super.didUpdateWidget(old);
    if (old.lively != widget.lively) {
      _motion
        ..duration = _pace
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motion,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_motion.value);
        final scale = 1 + (0.04 * t) + (0.1 * widget.level);
        final float = 4 + (-8 * t);
        final blur = 22 + (10 * t);
        final shadowY = 8 + (6 * t);
        final glow = Alignment.lerp(const Alignment(-0.3, -0.35), const Alignment(-0.08, -0.12), t)!;
        final highlight = Alignment.lerp(const Alignment(-0.35, -0.4), const Alignment(-0.12, -0.16), t)!;
        return Transform.translate(
          offset: Offset(0, float),
          child: Transform.scale(
            scale: scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: glow,
                  colors: const [Color(0xFFFFFFFF), Color(0xFFE7F8C8), Color(0xFF8FD6A4), Color(0xFF2E8B57)],
                  stops: const [0.08, 0.36, 0.68, 1],
                ),
                boxShadow: [BoxShadow(color: const Color(0x662E8B57), blurRadius: blur, offset: Offset(0, shadowY))],
              ),
              child: Align(
                alignment: highlight,
                child: const FractionallySizedBox(
                  widthFactor: 54 / 148,
                  heightFactor: 54 / 148,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [Color(0xCCFFFFFF), Color(0x00FFFFFF)]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PromptPill extends StatelessWidget {
  const _PromptPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.line),
        ),
        child: Text(label, style: BambooType.body(14, colors.ink, weight: FontWeight.w600)),
      ),
    );
  }
}

class _GlowOrb extends StatefulWidget {
  const _GlowOrb();

  @override
  State<_GlowOrb> createState() => _GlowOrbState();
}

class _GlowOrbState extends State<_GlowOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motion,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_motion.value);
        final scale = 0.9 + (0.16 * t);
        final blur = 10 + (16 * t);
        final spread = 1 + (5 * t);
        final glow = Alignment.lerp(const Alignment(-0.35, -0.4), const Alignment(0.15, 0.05), t)!;
        return SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: glow,
                    colors: const [Color(0xFFFFFFFF), Color(0xFFE7F8C8), Color(0xFF8FD6A4), Color(0xFF2E8B57)],
                    stops: const [0.08, 0.34, 0.62, 1],
                  ),
                  boxShadow: [
                    BoxShadow(color: const Color(0xAA8FD6A4), blurRadius: blur, spreadRadius: spread),
                    BoxShadow(color: const Color(0x662E8B57), blurRadius: blur + 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shown under the header when the assistant's server can't be reached.
class _OfflineBar extends StatelessWidget {
  const _OfflineBar({this.onRetry});

  final VoidCallback? onRetry;

  static const _amber = Color(0xFF8A5A00);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4DC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2D49B)),
        ),
        child: Row(
          children: [
            const LoopIcon('wifi-off', size: 20, color: _amber),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "You're offline. The assistant needs the internet.",
                style: BambooType.body(14, _amber, weight: FontWeight.w600, height: 1.3),
              ),
            ),
            if (onRetry != null)
              Semantics(
                button: true,
                label: 'Retry',
                child: ExcludeSemantics(
                  child: Pressable(
                    onTap: onRetry,
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: _amber, borderRadius: BorderRadius.circular(22)),
                      child: Text('Retry', style: BambooType.body(14, Colors.white, weight: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots({this.color});

  final Color? color;

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  double _lift(int index) {
    final phase = _motion.value - (index * 0.16);
    final wrapped = phase < 0 ? phase + 1 : phase;
    if (wrapped > 0.42) return 0;
    return math.sin((wrapped / 0.42) * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? BambooColors.of(context).muted;
    return AnimatedBuilder(
      animation: _motion,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Transform.translate(
                offset: Offset(0, -4 * _lift(i)),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TypedText extends StatefulWidget {
  const _TypedText({super.key, required this.text, required this.style, this.onTick});

  final String text;
  final TextStyle style;
  final VoidCallback? onTick;

  @override
  State<_TypedText> createState() => _TypedTextState();
}

class _TypedTextState extends State<_TypedText> {
  static const _pace = Duration(milliseconds: 24);

  Timer? _timer;
  var _shown = 0;
  late final int _step;

  @override
  void initState() {
    super.initState();
    final length = widget.text.length;
    _step = length <= 70 ? 1 : (length / 70).ceil();
    if (length == 0) return;
    _shown = math.min(_step, length);
    if (_shown >= length) return;
    _timer = Timer.periodic(_pace, _tick);
    widget.onTick?.call();
  }

  void _tick(Timer timer) {
    if (!mounted) return;
    final next = math.min(_shown + _step, widget.text.length);
    setState(() => _shown = next);
    widget.onTick?.call();
    if (next >= widget.text.length) {
      timer.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(widget.text.substring(0, _shown), style: widget.style);
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.speaking,
    required this.onPlay,
    required this.onStop,
    this.onTick,
  });

  final _ChatMessage message;
  final bool speaking;
  final VoidCallback onPlay;
  final VoidCallback onStop;
  final VoidCallback? onTick;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    if (!message.fromUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _GlowOrb(),
            const SizedBox(width: 10),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: message.thinking
                    ? const _TypingDots()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TypedText(
                            key: ValueKey(message.id),
                            text: message.text,
                            style: BambooType.body(15, colors.ink, height: 1.45),
                            onTick: onTick,
                          ),
                          if (message.audio != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: _VoiceChip(speaking: speaking, onTap: speaking ? onStop : onPlay),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      );
    }
    final pending = message.voice && message.text.isEmpty;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(20)),
        child: message.voice
            ? Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const LoopIcon('mic', size: 14, color: Colors.white),
                  const SizedBox(width: 8),
                  Flexible(
                    child: pending
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: _TypingDots(color: Colors.white),
                          )
                        : Text(message.text, style: BambooType.body(15, Colors.white, height: 1.4)),
                  ),
                ],
              )
            : Text(message.text, style: BambooType.body(15, Colors.white, height: 1.4)),
      ),
    );
  }
}

/// Small pill under a spoken reply: shows it is being read aloud, stops it,
/// or plays it again.
class _VoiceChip extends StatelessWidget {
  const _VoiceChip({required this.speaking, required this.onTap});

  final bool speaking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Semantics(
      button: true,
      label: speaking ? 'Stop speaking' : 'Play reply',
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: speaking ? colors.green.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: speaking ? colors.green : colors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (speaking) _SpeakingBars(color: colors.green) else LoopIcon('speaker', size: 14, color: colors.green),
              const SizedBox(width: 6),
              Text(
                speaking ? 'Speaking · tap to stop' : 'Play reply',
                style: BambooType.body(13, speaking ? colors.green : colors.muted, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four little bars bouncing like an equaliser while audio plays.
class _SpeakingBars extends StatefulWidget {
  const _SpeakingBars({required this.color});

  final Color color;

  @override
  State<_SpeakingBars> createState() => _SpeakingBarsState();
}

class _SpeakingBarsState extends State<_SpeakingBars> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                width: 2,
                height: 4 + 10 * (0.5 + 0.5 * math.sin((_motion.value + i * 0.22) * 2 * math.pi)),
                decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(2)),
              ),
          ],
        ),
      ),
    );
  }
}
