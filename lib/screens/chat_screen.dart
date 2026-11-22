import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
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
  });

  final int id;
  final String text;
  final bool fromUser;
  final Uint8List? audio;
  final String? mime;
  final bool thinking;
}

class _ChatScreenState extends State<ChatScreen> {
  static const _rise = Duration(milliseconds: 450);
  static const _think = Duration(milliseconds: 1200);
  static const _failed = 'The assistant could not answer just now.';

  final _messages = <_ChatMessage>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _http = http.Client();
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  StreamSubscription<Amplitude>? _levelsSub;
  final _levels = <double>[];
  var _nextId = 0;
  var _recording = false;
  var _hearing = false;
  var _wave = false;

  @override
  void dispose() {
    _levelsSub?.cancel();
    _http.close();
    _player?.stop();
    _player?.dispose();
    _recorder?.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _chatting => _messages.any((message) => message.fromUser);

  AudioRecorder get _mic => _recorder ??= AudioRecorder();

  AudioPlayer get _voice => _player ??= AudioPlayer();

  Future<String> _clipPath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/bamboo-question.m4a';
  }

  void _onCompose() {
    if (_recording) {
      _toggleMic();
      return;
    }
    if (_hearing) return;
    _send();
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
    }, onError: (_) {});
  }

  void _stopLevels() {
    _levelsSub?.cancel();
    _levelsSub = null;
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final first = !_chatting;
    final started = DateTime.now();
    final user = _ChatMessage(id: _nextId++, text: text, fromUser: true);
    final wait = _ChatMessage(id: _nextId++, text: '', fromUser: false, thinking: true);
    setState(() {
      _messages.add(user);
      _messages.add(wait);
      _input.clear();
    });
    if (first) {
      Future<void>.delayed(_rise, _revealLatest);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealLatest());
    }
    _answer(wait.id, text, started);
  }

  Future<void> _answer(int id, String text, DateTime started) async {
    BambooReply? reply;
    try {
      reply = await askBamboo(text, client: _http);
    } catch (_) {}
    final remain = _think - DateTime.now().difference(started);
    if (remain > Duration.zero) await Future<void>.delayed(remain);
    if (!mounted) return;
    final index = _messages.indexWhere((message) => message.id == id);
    if (index == -1) return;
    final failed = reply == null;
    final error = reply?.error;
    final answer = reply?.answer ?? '';
    final spoken = !failed && error == null && reply?.audio != null;
    setState(() {
      _messages[index] = _ChatMessage(
        id: id,
        text: error ?? (answer.isEmpty ? _failed : answer),
        fromUser: false,
        audio: spoken ? reply!.audio : null,
        mime: spoken ? reply!.mime : null,
      );
    });
    _revealLatest();
  }

  void _afterTyped(int id) {
    final index = _messages.indexWhere((message) => message.id == id);
    if (index == -1) return;
    final audio = _messages[index].audio;
    if (audio == null) return;
    _play(audio, _messages[index].mime);
  }

  Future<void> _play(Uint8List bytes, String? mime) async {
    try {
      await _voice.stop();
      final dir = await getTemporaryDirectory();
      final ext = mime != null && mime.contains('wav') ? 'wav' : 'mp3';
      final file = File('${dir.path}/bamboo-reply.$ext');
      await file.writeAsBytes(bytes, flush: true);
      await _voice.play(DeviceFileSource(file.path, mimeType: mime ?? 'audio/mpeg'));
    } catch (_) {}
  }

  Future<void> _toggleMic() async {
    if (_hearing) return;
    if (_recording) {
      _stopLevels();
      String? path;
      try {
        path = await _mic.stop();
      } catch (error) {
        print('bamboo mic stop failed: $error');
        path = null;
      }
      if (!mounted) return;
      setState(() => _recording = false);
      final clip = path == null || path.isEmpty ? null : File(path);
      final bytes = clip != null && await clip.exists() ? await clip.length() : 0;
      print('bamboo mic stopped path=$path bytes=$bytes');
      if (clip == null || bytes == 0) {
        setState(() => _wave = false);
        showToast(context, 'Could not save that recording.');
        return;
      }
      setState(() => _hearing = true);
      try {
        final reply = await transcribeBambooAudio(path!, client: _http);
        if (!mounted) return;
        final spoken = reply.transcript;
        print('bamboo mic transcript="$spoken" error=${reply.error}');
        if (spoken.isEmpty) {
          showToast(context, reply.error ?? 'Could not transcribe that recording.');
        } else {
          _input.value = TextEditingValue(
            text: spoken,
            selection: TextSelection.collapsed(offset: spoken.length),
          );
        }
      } catch (error) {
        print('bamboo mic upload failed: $error');
        if (!mounted) return;
        showToast(context, 'Could not transcribe that recording.');
      } finally {
        if (await clip.exists()) await clip.delete();
        if (mounted) {
          setState(() {
            _hearing = false;
            _wave = false;
          });
        }
      }
      return;
    }
    try {
      final allowed = await _mic.hasPermission();
      print('bamboo mic permission=$allowed');
      if (!mounted) return;
      if (!allowed) {
        showToast(context, 'Microphone permission is needed to transcribe.');
        return;
      }
      final path = await _clipPath();
      final clip = File(path);
      if (await clip.exists()) await clip.delete();
      await _mic.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      print('bamboo mic recording $path');
      if (!mounted) return;
      setState(() {
        _recording = true;
        _wave = true;
      });
      _watchLevels();
    } catch (error) {
      print('bamboo mic start failed: $error');
      if (!mounted) return;
      setState(() => _recording = false);
      showToast(context, 'Could not start the microphone.');
    }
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
                const SizedBox(width: 42),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(child: _thread(state.name)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: colors.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Pressable(
                    onTap: _toggleMic,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _recording ? const Color(0xFFE5484D) : colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const LoopIcon('mic', size: 18, color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: _wave
                        ? _AudioGraph(levels: _levels, color: colors.green)
                        : TextField(
                            controller: _input,
                            minLines: 1,
                            maxLines: 5,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _onCompose(),
                            style: BambooType.body(15, colors.ink),
                            decoration: InputDecoration(
                              hintText: 'Ask anything',
                              hintStyle: BambooType.body(15, colors.muted),
                              filled: false,
                              isDense: true,
                              contentPadding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                  ),
                  Pressable(
                    onTap: _onCompose,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: colors.green, shape: BoxShape.circle),
                      child: const LoopIcon('send', size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thread(String name) {
    final colors = BambooColors.of(context);
    final chatting = _chatting;
    return LayoutBuilder(
      builder: (context, constraints) {
        const welcome = 148.0 + 22 + 34 + 6 + 22 + 22 + 40;
        final openGap = ((constraints.maxHeight - welcome) / 2).clamp(12.0, 240.0);
        return ListView(
          controller: _scroll,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            AnimatedContainer(
              duration: _rise,
              curve: Curves.easeInOutCubic,
              height: chatting ? 4 : openGap,
            ),
            Center(
              child: AnimatedContainer(
                duration: _rise,
                curve: Curves.easeInOutCubic,
                width: chatting ? 64 : 148,
                height: chatting ? 64 : 148,
                child: const _Orb(),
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
              child: Text(
                'How can I help you?',
                textAlign: TextAlign.center,
                style: BambooType.body(16, colors.muted),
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
                        _PromptPill(
                          label: 'Find products',
                          onTap: () => AppScope.of(context).setTab(AppTab.market),
                        ),
                        _PromptPill(
                          label: 'Learn bamboo',
                          onTap: () => AppScope.of(context).setTab(AppTab.learn),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            for (final message in _messages)
              _Bubble(
                message: message,
                onTick: message.fromUser ? null : _pinLatest,
                onTyped: message.fromUser ? null : () => _afterTyped(message.id),
              ),
          ],
        );
      },
    );
  }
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
        height: 36,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < levels.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              SizedBox(
                width: 3,
                height: math.max(4, 32 * levels[i]),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Orb extends StatefulWidget {
  const _Orb();

  @override
  State<_Orb> createState() => _OrbState();
}

class _OrbState extends State<_Orb> with SingleTickerProviderStateMixin {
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
        final scale = 1 + (0.04 * t);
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
                boxShadow: [
                  BoxShadow(color: const Color(0x662E8B57), blurRadius: blur, offset: Offset(0, shadowY)),
                ],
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

class _TypingDots extends StatefulWidget {
  const _TypingDots();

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
    final color = BambooColors.of(context).muted;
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
  const _TypedText({super.key, required this.text, required this.style, this.onTick, this.onDone});

  final String text;
  final TextStyle style;
  final VoidCallback? onTick;
  final VoidCallback? onDone;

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
    if (length == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone?.call());
      return;
    }
    _shown = math.min(_step, length);
    if (_shown >= length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone?.call());
      return;
    }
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
      widget.onDone?.call();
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
  const _Bubble({required this.message, this.onTick, this.onTyped});

  final _ChatMessage message;
  final VoidCallback? onTick;
  final VoidCallback? onTyped;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final fromUser = message.fromUser;
    if (!fromUser) {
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
                    : _TypedText(
                        key: ValueKey(message.id),
                        text: message.text,
                        style: BambooType.body(15, colors.ink, height: 1.45),
                        onTick: onTick,
                        onDone: onTyped,
                      ),
              ),
            ),
          ],
        ),
      );
    }
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(20)),
        child: Text(message.text, style: BambooType.body(15, Colors.white, height: 1.4)),
      ),
    );
  }
}
