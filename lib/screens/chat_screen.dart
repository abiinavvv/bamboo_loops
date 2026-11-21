import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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
  const _ChatMessage({required this.id, required this.text, required this.fromUser});

  final int id;
  final String text;
  final bool fromUser;
}

class _ChatScreenState extends State<ChatScreen> {
  static const _rise = Duration(milliseconds: 450);
  static const _waiting = 'Thinking…';
  static const _failed = 'The assistant could not answer just now.';

  final _messages = <_ChatMessage>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _http = http.Client();
  AudioRecorder? _recorder;
  var _nextId = 0;
  var _recording = false;
  var _hearing = false;

  @override
  void dispose() {
    _http.close();
    _recorder?.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _chatting => _messages.any((message) => message.fromUser);

  AudioRecorder get _mic => _recorder ??= AudioRecorder();

  String get _clipPath => '${Directory.systemTemp.path}/bamboo-question.m4a';

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final first = !_chatting;
    final user = _ChatMessage(id: _nextId++, text: text, fromUser: true);
    final wait = _ChatMessage(id: _nextId++, text: _waiting, fromUser: false);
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
    _answer(wait.id, text);
  }

  Future<void> _answer(int id, String text) async {
    String reply;
    try {
      reply = await askBamboo(text, client: _http);
    } catch (_) {
      reply = _failed;
    }
    if (!mounted) return;
    final index = _messages.indexWhere((message) => message.id == id);
    if (index == -1) return;
    setState(() {
      _messages[index] = _ChatMessage(id: id, text: reply, fromUser: false);
    });
    _revealLatest();
  }

  Future<void> _toggleMic() async {
    if (_hearing) return;
    if (_recording) {
      String? path;
      try {
        path = await _mic.stop();
      } catch (_) {
        path = null;
      }
      if (!mounted) return;
      setState(() => _recording = false);
      if (path == null || path.isEmpty) {
        showToast(context, 'Could not transcribe that recording.');
        return;
      }
      setState(() => _hearing = true);
      try {
        final text = await transcribeBambooAudio(path, client: _http);
        if (!mounted) return;
        _input.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      } catch (_) {
        if (!mounted) return;
        showToast(context, 'Could not transcribe that recording.');
      } finally {
        final clip = File(path);
        if (await clip.exists()) await clip.delete();
        if (mounted) setState(() => _hearing = false);
      }
      return;
    }
    try {
      final allowed = await _mic.hasPermission();
      if (!mounted) return;
      if (!allowed) {
        showToast(context, 'Microphone permission is needed to transcribe.');
        return;
      }
      final clip = File(_clipPath);
      if (await clip.exists()) await clip.delete();
      await _mic.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: _clipPath);
      if (!mounted) return;
      setState(() => _recording = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _recording = false);
      showToast(context, 'Could not transcribe that recording.');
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
            Row(
              children: [
                Pressable(
                  onTap: _toggleMic,
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _recording ? const Color(0xFFE5484D) : colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const LoopIcon('mic', size: 20, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: BambooType.body(15, colors.ink),
                    decoration: InputDecoration(
                      hintText: 'Ask anything about bamboo',
                      hintStyle: BambooType.body(15, colors.muted),
                      filled: true,
                      fillColor: colors.card,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: colors.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: colors.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: colors.green),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Pressable(
                  onTap: _send,
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: colors.green, shape: BoxShape.circle),
                    child: const LoopIcon('spark', size: 18, color: Colors.white),
                  ),
                ),
              ],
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
        const welcome = 148.0 + 22 + 34 + 6 + 22 + 22 + 72;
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
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _PromptCard(
                          title: 'Find products',
                          subtitle: 'Poles, furniture, and crafts',
                          onTap: () => AppScope.of(context).setTab(AppTab.market),
                        ),
                        _PromptCard(
                          title: 'Learn bamboo',
                          subtitle: 'Lessons from growers',
                          onTap: () => AppScope.of(context).setTab(AppTab.learn),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            for (final message in _messages) _Bubble(message: message),
          ],
        );
      },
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

class _PromptCard extends StatelessWidget {
  const _PromptCard({required this.title, required this.subtitle, required this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.line),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.dark ? const Color(0x80000000) : const Color(0x2E12261A),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(subtitle, style: BambooType.body(12, colors.muted, height: 1.3)),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final fromUser = message.fromUser;
    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: fromUser ? colors.green : colors.card,
          borderRadius: BorderRadius.circular(18),
          border: fromUser ? null : Border.all(color: colors.line),
        ),
        child: Text(message.text, style: BambooType.body(14, fromUser ? Colors.white : colors.ink)),
      ),
    );
  }
}
