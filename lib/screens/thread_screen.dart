import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import '../widgets/person_avatar.dart';
import '../widgets/tracking_steps.dart';
import 'payment_screen.dart';

const _advanceText = 'Send 50% advance to my UPI first';
const _warnRed = Color(0xFFB3261E);
Future<void> askMaker(BuildContext context, Product product) async {
  final state = AppScope.of(context);
  if (state.threadFor(product.id) == null) {
    final maker = product.maker.isNotEmpty ? product.maker : product.seller;
    final request = await showModalBottomSheet<_QuoteRequest>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AskSheet(maker: maker),
    );
    if (request == null || !context.mounted) return;
    AppScope.of(context).confirmQuote(product, request.qty, request.neededBy, request.deliverTo);
  }
  if (!context.mounted) return;
  Navigator.of(context).push(slideIn(ThreadScreen(productId: product.id)));
}

String _clock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour < 12 ? 'am' : 'pm'}';
}

String _dayLabel(DateTime time) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(time.year, time.month, time.day);
  final gap = today.difference(day).inDays;
  if (gap == 0) return 'Today';
  if (gap == 1) return 'Yesterday';
  return shortDate(time);
}

/// Waiting for the maker's first reply, so show them "typing".
bool _awaitingReply(QuoteThread thread) =>
    !thread.asSeller && thread.messages.isNotEmpty && !thread.messages.any((message) => message.fromSeller);

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final threads = state.quoteThreads;
    return SubScreen(
      title: 'Messages',
      body: threads.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: 'comment',
                  title: 'No chats yet',
                  message: 'Open any product and tap Message to talk to its maker.',
                  action: 'Browse the market',
                  onAction: () {
                    state.setTab(AppTab.market);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
              itemCount: threads.length,
              separatorBuilder: (_, _) => Padding(
                padding: const EdgeInsets.only(left: 76),
                child: Divider(height: 1, thickness: 1, color: colors.line),
              ),
              itemBuilder: (context, index) => _InboxRow(thread: threads[index]),
            ),
    );
  }
}

class _InboxRow extends StatelessWidget {
  const _InboxRow({required this.thread});

  final QuoteThread thread;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final product = state.productById(thread.productId);
    final last = thread.messages.isEmpty ? null : thread.messages.last;
    final typing = _awaitingReply(thread);
    final mine = last != null && !last.system && last.fromSeller == thread.asSeller;
    final count = thread.unread;
    final unread = count > 0;
    return Pressable(
      onTap: () => Navigator.of(context).push(slideIn(ThreadScreen(productId: thread.productId))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          children: [
            PersonAvatar(name: thread.maker, size: 52, online: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.maker,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BambooType.body(16, colors.ink, weight: unread ? FontWeight.w800 : FontWeight.w700),
                        ),
                      ),
                      if (last != null)
                        Text(
                          _clock(last.sentAt),
                          style: BambooType.body(13, unread ? colors.green : colors.muted, weight: FontWeight.w600),
                        ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BambooType.body(13, colors.muted),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (mine && !typing) ...[
                        LoopIcon('check', size: 14, color: colors.green),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          typing ? 'typing…' : (mine ? 'You: ${last.text}' : (last?.text ?? '')),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: typing
                              ? BambooType.body(14, colors.green, weight: FontWeight.w600)
                              : BambooType.body(
                                  14,
                                  unread ? colors.ink : colors.muted,
                                  weight: unread ? FontWeight.w600 : FontWeight.w400,
                                ),
                        ),
                      ),
                      if (unread && !typing)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          constraints: const BoxConstraints(minWidth: 20),
                          height: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            '$count',
                            semanticsLabel: '$count unread',
                            style: BambooType.body(12, Colors.white, weight: FontWeight.w700, height: 1),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ThreadScreen extends StatefulWidget {
  const ThreadScreen({required this.productId, super.key});

  final int productId;

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  var _count = -1;
  var _hasText = false;
  AppState? _state;
  bool? _visible;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state = AppScope.of(context);
    // The chat only counts as open while it is the top screen. When payment
    // is pushed over it, new replies should count as unread again.
    final visible = ModalRoute.of(context)?.isCurrent ?? true;
    if (visible == _visible) return;
    _visible = visible;
    // After the frame: marking the chat read notifies listeners, which is not
    // allowed while this screen is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (visible) {
        _state?.openThread(widget.productId);
      } else {
        _state?.closeThread(widget.productId);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      final has = _text.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _state?.closeThread(widget.productId);
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _stickToEnd(int count) {
    if (count == _count) return;
    final first = _count == -1;
    _count = count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      if (first) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      } else {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send(AppState state) {
    if (_text.text.trim().isEmpty) return;
    HapticFeedback.selectionClick();
    state.sendQuote(widget.productId, _text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final page = dark ? colors.bg : Colors.white;
    final wallpaper = dark ? colors.bg : const Color(0xFFF3F6EE);
    final thread = state.threadFor(widget.productId);
    if (thread == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final product = state.productById(widget.productId);
    final typing = _awaitingReply(thread);
    final person = thread.asSeller ? 'Buyer' : thread.maker;
    _stickToEnd(thread.messages.length + (typing ? 1 : 0));
    return Scaffold(
      backgroundColor: wallpaper,
      body: Column(
        children: [
          // Header: who you are texting.
          DecoratedBox(
            decoration: BoxDecoration(
              color: page,
              border: Border(bottom: BorderSide(color: colors.line)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 12, 8),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Back',
                      child: Pressable(
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: const EdgeInsets.all(11),
                          child: LoopIcon('back', size: 22, color: colors.ink),
                        ),
                      ),
                    ),
                    PersonAvatar(name: person, size: 40, online: true),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            person,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BambooType.body(16, colors.ink, weight: FontWeight.w700),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              typing ? 'typing…' : 'Online',
                              key: ValueKey(typing),
                              style: BambooType.body(
                                13,
                                typing ? colors.green : colors.muted,
                                weight: typing ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SideSwitch(
                      asSeller: thread.asSeller,
                      onChanged: (asSeller) => state.setQuoteSide(widget.productId, asSeller),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Pinned product and quote actions.
          _DealCard(thread: thread, product: product, page: page),
          if (thread.grievance)
            Container(
              width: double.infinity,
              color: _warnRed.withValues(alpha: 0.08),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Complaint GRV-000123 created. Response within 48 h.',
                style: BambooType.body(13, _warnRed, weight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              itemCount: thread.messages.length + (typing ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == thread.messages.length) return const _TypingBubble();
                final message = thread.messages[index];
                final previous = index > 0 ? thread.messages[index - 1] : null;
                final next = index + 1 < thread.messages.length ? thread.messages[index + 1] : null;
                final newDay = previous == null || _dayLabel(previous.sentAt) != _dayLabel(message.sentAt);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (newDay) _DayChip(label: _dayLabel(message.sentAt)),
                    if (message.system)
                      _SystemNotice(message: message)
                    else
                      _MessageBubble(
                        message: message,
                        mine: message.fromSeller == thread.asSeller,
                        // Same sender as the message above: tuck it in tight.
                        joinsAbove:
                            previous != null &&
                            !previous.system &&
                            !newDay &&
                            previous.fromSeller == message.fromSeller,
                        // Last of a run gets the tail and the time.
                        endsRun: next == null || next.system || next.fromSeller != message.fromSeller,
                        showWarning: message.flagged && !thread.asSeller,
                        onToggleOriginal: () => state.toggleQuoteOriginal(widget.productId, index),
                        onReport: () => state.reportQuote(widget.productId, index),
                      ),
                  ],
                );
              },
            ),
          ),
          // Composer.
          DecoratedBox(
            decoration: BoxDecoration(
              color: page,
              border: Border(top: BorderSide(color: colors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (thread.asSeller)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Pressable(
                          onTap: () => state.sendQuote(widget.productId, _advanceText, flagged: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: colors.line),
                            ),
                            child: Text(_advanceText, style: BambooType.body(13, colors.ink, weight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: dark ? colors.card : const Color(0xFFF1F4EC),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextField(
                              controller: _text,
                              minLines: 1,
                              maxLines: 5,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _send(state),
                              style: BambooType.body(15, colors.ink),
                              decoration: InputDecoration(
                                hintText: 'Message ${thread.asSeller ? 'the buyer' : thread.maker}',
                                hintStyle: BambooType.body(15, colors.muted),
                                filled: false,
                                isDense: true,
                                contentPadding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          button: true,
                          label: 'Send',
                          child: Pressable(
                            onTap: _hasText ? () => _send(state) : null,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _hasText ? colors.green : colors.line,
                                shape: BoxShape.circle,
                              ),
                              child: LoopIcon('send', size: 20, color: _hasText ? Colors.white : colors.muted),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact Buyer / Seller toggle. Demo only: picks who sends the next message.
class _SideSwitch extends StatelessWidget {
  const _SideSwitch({required this.asSeller, required this.onChanged});

  final bool asSeller;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    Widget option(String label, bool seller) {
      final selected = asSeller == seller;
      return Pressable(
        onTap: () => onChanged(seller),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? colors.green : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: BambooType.body(13, selected ? Colors.white : colors.muted, weight: FontWeight.w700),
          ),
        ),
      );
    }

    return Tooltip(
      message: 'Demo: switch who sends the next message',
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.line),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [option('Buyer', false), option('Seller', true)]),
      ),
    );
  }
}

/// The product being discussed, pinned under the header, with the next step
/// of the deal (accept the quote, then pay).
class _DealCard extends StatelessWidget {
  const _DealCard({required this.thread, required this.product, required this.page});

  final QuoteThread thread;
  final Product product;
  final Color page;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final ordered = state.orderFor(thread.productId) != null;
    final price = thread.quotePrice;
    final String status;
    if (ordered) {
      status = 'Order placed';
    } else if (price == null) {
      status = 'Waiting for a quote';
    } else {
      status = 'Quote ${inr(price)} each';
    }

    Widget? action;
    if (!ordered && price != null) {
      if (!thread.accepted && !thread.asSeller) {
        action = _PillButton(
          label: 'Accept quote',
          onTap: () {
            HapticFeedback.mediumImpact();
            state.acceptQuote(thread.productId);
          },
        );
      } else if (thread.accepted && !thread.asSeller) {
        action = _PillButton(
          label: 'Make payment',
          onTap: () => Navigator.of(context).push(slideUp(PaymentScreen(productId: thread.productId))),
        );
      }
    }

    return Container(
      color: page,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.line),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 48,
                height: 48,
                child: ArtOrPhoto(seed: product.artIndex, photo: product.photo, asset: product.asset),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BambooType.body(14, colors.ink, weight: FontWeight.w700),
                  ),
                  Text(
                    '${thread.qty} pcs · by ${thread.neededBy} · $status',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BambooType.body(13, colors.muted),
                  ),
                  if (thread.accepted && !ordered)
                    Text('Quote accepted', style: BambooType.body(13, colors.green, weight: FontWeight.w700)),
                ],
              ),
            ),
            if (action != null) ...[const SizedBox(width: 8), action],
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: BambooType.body(13, Colors.white, weight: FontWeight.w700)),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: BambooType.body(13, colors.muted, weight: FontWeight.w600)),
      ),
    );
  }
}

class _SystemNotice extends StatelessWidget {
  const _SystemNotice({required this.message});

  final QuoteMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.line),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      LoopIcon('box', size: 16, color: colors.green),
                      const SizedBox(width: 6),
                      Text('Order update', style: BambooType.body(13, colors.green, weight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(message.text, style: BambooType.body(13, colors.ink, weight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  const TrackingSteps(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.joinsAbove,
    required this.endsRun,
    required this.showWarning,
    required this.onToggleOriginal,
    required this.onReport,
  });

  final QuoteMessage message;
  final bool mine;
  final bool joinsAbove;
  final bool endsRun;
  final bool showWarning;
  final VoidCallback onToggleOriginal;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final ink = mine ? Colors.white : colors.ink;
    final faint = mine ? Colors.white.withValues(alpha: 0.75) : colors.muted;
    const round = Radius.circular(18);
    const tight = Radius.circular(5);
    // Corners on the sender's side tighten inside a run, and the last bubble
    // keeps a small "tail" corner at the bottom.
    final radius = BorderRadius.only(
      topLeft: !mine && joinsAbove ? tight : round,
      topRight: mine && joinsAbove ? tight : round,
      bottomLeft: !mine ? tight : round,
      bottomRight: mine ? tight : round,
    );
    final maxWidth = math.min(MediaQuery.sizeOf(context).width * 0.78, 320.0);
    return Padding(
      padding: EdgeInsets.only(top: joinsAbove ? 2 : 8),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: mine ? colors.green : colors.card,
              borderRadius: radius,
              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 2, offset: Offset(0, 1))],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message.text, style: BambooType.body(15, ink, height: 1.35)),
                  if (message.showOriginal && message.original != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: faint, width: 2)),
                      ),
                      child: Text(message.original!, style: BambooType.body(14, ink, height: 1.35)),
                    ),
                  ],
                  if (message.original != null) ...[
                    Pressable(
                      onTap: onToggleOriginal,
                      // Padding makes the small link easier to hit.
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 6),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: 'Translated from Malayalam · ', style: BambooType.body(12, faint)),
                              TextSpan(
                                text: message.showOriginal ? 'Hide original' : 'Show original',
                                style: BambooType.body(13, mine ? Colors.white : colors.green, weight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (showWarning) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                      decoration: BoxDecoration(
                        color: _warnRed.withValues(alpha: mine ? 0.25 : 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Never pay outside the app or share OTPs.',
                            style: BambooType.body(13, mine ? Colors.white : _warnRed, weight: FontWeight.w700),
                          ),
                          if (!message.reported)
                            Pressable(
                              onTap: onReport,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4, bottom: 6, right: 16),
                                child: Text(
                                  'Report',
                                  style: BambooType.body(14, colors.green, weight: FontWeight.w700),
                                ),
                              ),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('Reported', style: BambooType.body(13, faint, weight: FontWeight.w600)),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (endsRun) ...[
                    const SizedBox(height: 3),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_clock(message.sentAt), style: BambooType.body(12, faint)),
                          if (mine) ...[const SizedBox(width: 3), LoopIcon('check', size: 13, color: faint)],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The other person's "typing…" bubble with bouncing dots.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(5),
            ),
          ),
          child: AnimatedBuilder(
            animation: _motion,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Transform.translate(
                    offset: Offset(0, -3 * math.max(0, math.sin((_motion.value - i * 0.15) * 2 * math.pi))),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: colors.muted, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a "maker replied" banner at the top of the screen, over whatever is
/// open. Tapping it opens the chat; it hides itself after a few seconds.
void showMessageBanner(BuildContext context, int productId) {
  final state = AppScope.of(context);
  final thread = state.threadFor(productId);
  if (thread == null || thread.messages.isEmpty) return;
  final navigator = Navigator.of(context);
  final overlay = navigator.overlay;
  if (overlay == null) return;
  final message = thread.messages.last;
  final who = thread.asSeller ? 'Buyer' : thread.maker;
  late OverlayEntry entry;
  void close() {
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => _MessageBanner(
      name: who,
      text: message.text,
      product: state.productById(productId).name,
      onTap: () {
        close();
        navigator.push(slideIn(ThreadScreen(productId: productId)));
      },
      onDone: close,
    ),
  );
  overlay.insert(entry);
}

class _MessageBanner extends StatefulWidget {
  const _MessageBanner({
    required this.name,
    required this.text,
    required this.product,
    required this.onTap,
    required this.onDone,
  });

  final String name;
  final String text;
  final String product;
  final VoidCallback onTap;
  final VoidCallback onDone;

  @override
  State<_MessageBanner> createState() => _MessageBannerState();
}

class _MessageBannerState extends State<_MessageBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))
    ..forward();

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 4), _hide);
  }

  Future<void> _hide() async {
    _timer?.cancel();
    if (!mounted) return;
    await _slide.reverse();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final top = MediaQuery.paddingOf(context).top + 8;
    return Positioned(
      top: top,
      left: 12,
      right: 12,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, -1.4),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _slide, curve: Curves.easeOutCubic)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 456),
            child: Material(
              color: Colors.transparent,
              child: Semantics(
                button: true,
                liveRegion: true,
                label: '${widget.name} replied: ${widget.text}',
                child: GestureDetector(
                  onTap: widget.onTap,
                  // Flick it upwards to dismiss.
                  onVerticalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) < 0) _hide();
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.line),
                      boxShadow: const [BoxShadow(color: Color(0x29000000), blurRadius: 18, offset: Offset(0, 6))],
                    ),
                    child: Row(
                      children: [
                        PersonAvatar(name: widget.name, size: 40),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: widget.name,
                                      style: BambooType.body(14, colors.ink, weight: FontWeight.w700),
                                    ),
                                    TextSpan(
                                      text: ' replied · ${widget.product}',
                                      style: BambooType.body(13, colors.muted),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: BambooType.body(13, colors.ink, height: 1.3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        LoopIcon('comment', size: 18, color: colors.green),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round − / + button for the quantity stepper. Greys out when [onTap] is null.
class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.line),
          ),
          child: LoopIcon(icon, size: 18, color: enabled ? colors.ink : colors.line),
        ),
      ),
    );
  }
}

class _QuoteRequest {
  const _QuoteRequest({required this.qty, required this.neededBy, required this.deliverTo});

  final int qty;
  final String neededBy;
  final String deliverTo;
}

class _AskSheet extends StatefulWidget {
  const _AskSheet({required this.maker});

  final String maker;

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  final _deliver = TextEditingController(text: 'Kozhikode');
  var _qty = 1;
  var _neededBy = '30 Nov';

  @override
  void dispose() {
    _deliver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: page,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Request quote', style: BambooType.display(22, colors.ink)),
              const SizedBox(height: 6),
              Text(widget.maker, style: BambooType.body(15, colors.ink, weight: FontWeight.w600)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text('Quantity', style: BambooType.body(14, colors.muted)),
                  const Spacer(),
                  _StepButton(icon: 'minus', label: 'Fewer', onTap: _qty > 1 ? () => setState(() => _qty -= 1) : null),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '$_qty',
                      textAlign: TextAlign.center,
                      style: BambooType.body(16, colors.ink, weight: FontWeight.w700),
                    ),
                  ),
                  _StepButton(icon: 'plus', label: 'More', onTap: () => setState(() => _qty += 1)),
                ],
              ),
              const SizedBox(height: 8),
              Text('Needed by', style: BambooType.body(14, colors.muted)),
              const SizedBox(height: 8),
              Wrap(
                runSpacing: 8,
                children: [
                  for (final day in ['21 Nov', '30 Nov', '15 Dec']) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pressable(
                        onTap: () => setState(() => _neededBy = day),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: _neededBy == day ? colors.green : colors.card,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: _neededBy == day ? colors.green : colors.line),
                          ),
                          child: Text(
                            day,
                            style: BambooType.body(
                              13,
                              _neededBy == day ? Colors.white : colors.ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text('Deliver to', style: BambooType.body(14, colors.muted)),
              TextField(
                controller: _deliver,
                style: BambooType.body(15, colors.ink),
                decoration: const InputDecoration(isDense: true),
              ),
              const SizedBox(height: 8),
              Text('They see your name only. Your phone stays hidden.', style: BambooType.body(13, colors.muted)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: colors.line),
                        ),
                        child: Text('Edit', style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Pressable(
                      onTap: () => Navigator.pop(
                        context,
                        _QuoteRequest(
                          qty: _qty,
                          neededBy: _neededBy,
                          deliverTo: _deliver.text.trim().isEmpty ? 'Kozhikode' : _deliver.text.trim(),
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(18)),
                        child: Text('Confirm', style: BambooType.body(15, Colors.white, weight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
