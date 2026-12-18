import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import '../widgets/painters.dart';

Future<Uint8List?> pickPhoto() async {
  try {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 70);
    if (file == null) return null;
    return await file.readAsBytes();
  } catch (_) {
    return null;
  }
}

void openNotifications(BuildContext context) {
  AppScope.of(context).markNotificationsSeen();
  showAppSheet<void>(context, const _NotificationsSheet());
}

void openComments(BuildContext context, Post post) {
  showAppSheet<void>(context, CommentsSheet(post: post));
}

void openPostPreview(BuildContext context, Post post) {
  showAppSheet<void>(
    context,
    Builder(
      builder: (context) {
        final media = MediaQuery.of(context);
        final available = media.size.height - media.padding.top - media.viewInsets.bottom - 36;
        final maxHeight = available < 280 ? 280.0 : available;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: PostPreview(post: post),
        );
      },
    ),
  );
}

void openNewPost(BuildContext context) {
  showAppSheet<void>(context, const NewPostSheet());
}

void openSell(BuildContext context) {
  showAppSheet<void>(context, const SellSheet());
}

void openEditProfile(BuildContext context) {
  showAppSheet<void>(context, const EditProfileSheet());
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        Text('Notifications', style: BambooType.display(22, colors.ink)),
        const SizedBox(height: 8),
        for (final note in notifications)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                _EmojiTile(emoji: note.$1),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(note.$2, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                      Text(note.$3, style: BambooType.body(13, colors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _EmojiTile extends StatelessWidget {
  const _EmojiTile({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.bg, borderRadius: BorderRadius.circular(16)),
      child: Text(emoji, style: const TextStyle(fontSize: 22)),
    );
  }
}

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({required this.post, super.key});

  final Post post;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    HapticFeedback.selectionClick();
    AppScope.of(context).addComment(widget.post, text);
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final comments = widget.post.comments;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        Text('Comments', style: BambooType.display(22, colors.ink)),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.42),
          child: comments.isEmpty
              ? const Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      compact: true,
                      icon: 'comment',
                      title: 'No comments yet',
                      message: 'Be the first to say something.',
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Avatar(
                            letter: initialOf(comment.user),
                            color: comment.user == 'you' ? colors.green : const Color(0xFF8A9A7A),
                            size: 32,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: comment.user,
                                    style: BambooType.body(14, colors.ink, weight: FontWeight.w700),
                                  ),
                                  TextSpan(text: '  ${comment.text}', style: BambooType.body(14, colors.ink)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(hintText: 'Add a comment...'),
              ),
            ),
            const SizedBox(width: 8),
            Pressable(
              onTap: _send,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(14)),
                child: Text('Post', style: BambooType.body(14, Colors.white, weight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class PostPreview extends StatefulWidget {
  const PostPreview({required this.post, super.key});

  final Post post;

  @override
  State<PostPreview> createState() => _PostPreviewState();
}

class _PostPreviewState extends State<PostPreview> {
  final _comment = TextEditingController();
  final _commentFocus = FocusNode();
  int _burst = 0;

  @override
  void dispose() {
    _comment.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _send() {
    final text = _comment.text;
    if (text.trim().isEmpty) return;
    HapticFeedback.selectionClick();
    AppScope.of(context).addComment(widget.post, text);
    _comment.clear();
    setState(() {});
  }

  Future<void> _share() async {
    final post = widget.post;
    final text = '${post.user}: ${post.caption}';
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: 'Bamboo Loops'));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) showToast(context, 'Link copied to clipboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final post = widget.post;
    final comments = post.comments;
    return Column(
      children: [
        const SheetHandle(),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Row(
                children: [
                  Avatar(letter: initialOf(post.user), color: post.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.user, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                        Text('${post.loc}, ${post.time}', style: BambooType.body(13, colors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onDoubleTap: () {
                  state.likeFromDoubleTap(post);
                  setState(() => _burst++);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 1.15,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ArtOrPhoto(seed: post.artIndex, photo: post.photo),
                        if (_burst > 0)
                          IgnorePointer(
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey(_burst),
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 800),
                              builder: (context, value, child) {
                                final opacity = value < 0.3 ? value / 0.3 : 1 - ((value - 0.3) / 0.7);
                                return Opacity(
                                  opacity: opacity.clamp(0, 1),
                                  child: Transform.scale(scale: 0.3 + value * 0.9, child: child),
                                );
                              },
                              child: const Center(
                                child: LoopIcon('heart', size: 96, color: Colors.white, filled: true),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  _SheetIcon(
                    icon: 'heart',
                    color: post.liked ? const Color(0xFFE5484D) : colors.ink,
                    filled: post.liked,
                    onTap: () => state.toggleLike(post),
                  ),
                  _SheetIcon(icon: 'comment', color: colors.ink, onTap: _commentFocus.requestFocus),
                  _SheetIcon(icon: 'share', color: colors.ink, onTap: _share),
                  const Spacer(),
                  _SheetIcon(
                    icon: 'bm',
                    color: post.saved ? colors.green : colors.ink,
                    filled: post.saved,
                    onTap: () {
                      state.toggleSave(post);
                      showToast(context, post.saved ? 'Saved to your collection' : 'Removed from saved');
                    },
                  ),
                ],
              ),
              Text('${grouped(post.likes)} likes', style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: post.user,
                      style: BambooType.body(14, colors.ink, weight: FontWeight.w700),
                    ),
                    TextSpan(text: ' ${post.caption} ', style: BambooType.body(14, colors.ink)),
                    if (post.tags.isNotEmpty) TextSpan(text: post.tags, style: BambooType.body(14, colors.green)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('Comments', style: BambooType.display(18, colors.ink)),
              const SizedBox(height: 6),
              if (comments.isEmpty)
                const EmptyState(
                  compact: true,
                  icon: 'comment',
                  title: 'No comments yet',
                  message: 'Be the first to say something.',
                )
              else
                for (final comment in comments)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Avatar(
                          letter: initialOf(comment.user),
                          color: comment.user == 'you' ? colors.green : const Color(0xFF8A9A7A),
                          size: 32,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: comment.user,
                                  style: BambooType.body(14, colors.ink, weight: FontWeight.w700),
                                ),
                                TextSpan(text: '  ${comment.text}', style: BambooType.body(14, colors.ink)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _comment,
                focusNode: _commentFocus,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(hintText: 'Add a comment...'),
              ),
            ),
            const SizedBox(width: 8),
            Pressable(
              onTap: _send,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(14)),
                child: Text('Post', style: BambooType.body(14, Colors.white, weight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SheetIcon extends StatelessWidget {
  const _SheetIcon({required this.icon, required this.color, required this.onTap, this.filled = false});

  final String icon;
  final Color color;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 8, 10, 6),
        child: LoopIcon(icon, size: 26, color: color, filled: filled),
      ),
    );
  }
}

class NewPostSheet extends StatefulWidget {
  const NewPostSheet({super.key});

  @override
  State<NewPostSheet> createState() => _NewPostSheetState();
}

class _NewPostSheetState extends State<NewPostSheet> {
  final _caption = TextEditingController();
  final _tags = TextEditingController();
  Uint8List? _photo;

  @override
  void dispose() {
    _caption.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final bytes = await pickPhoto();
    if (bytes == null || !mounted) return;
    setState(() => _photo = bytes);
  }

  void _share() {
    if (_photo == null && _caption.text.trim().isEmpty) {
      showToast(context, 'Add a photo or a caption');
      return;
    }
    final navigator = Navigator.of(context);
    AppScope.of(context).addPost(caption: _caption.text.trim(), tags: _tags.text.trim(), photo: _photo);
    navigator.pop();
    showToast(navigator.context, 'Posted to your grove');
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Text('New post', style: BambooType.display(22, colors.ink)),
          const SizedBox(height: 10),
          PhotoDrop(photo: _photo, label: 'Tap to add a photo', onTap: _pick),
          const SizedBox(height: 8),
          TextField(
            controller: _caption,
            minLines: 3,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Write a caption...'),
          ),
          TextField(
            controller: _tags,
            decoration: const InputDecoration(hintText: '#tags (optional)'),
          ),
          const SizedBox(height: 8),
          AppButton(label: 'Share post', onTap: _share),
        ],
      ),
    );
  }
}

class SellSheet extends StatefulWidget {
  const SellSheet({super.key});

  @override
  State<SellSheet> createState() => _SellSheetState();
}

class _SellSheetState extends State<SellSheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  String _category = categories.first;
  Uint8List? _photo;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final bytes = await pickPhoto();
    if (bytes == null || !mounted) return;
    setState(() => _photo = bytes);
  }

  void _list() {
    final price = int.tryParse(_price.text.trim()) ?? 0;
    if (_name.text.trim().isEmpty || price < 1) {
      showToast(context, 'Enter a name and a price');
      return;
    }
    final navigator = Navigator.of(context);
    AppScope.of(context).addProduct(name: _name.text.trim(), price: price, category: _category, photo: _photo);
    navigator.pop();
    showToast(navigator.context, 'Your product is live');
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Text('Sell your bamboo', style: BambooType.display(22, colors.ink)),
          const SizedBox(height: 10),
          PhotoDrop(photo: _photo, label: 'Add a product photo', onTap: _pick),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            decoration: const InputDecoration(hintText: 'Product name'),
          ),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Price in ₹'),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _category,
            items: [for (final category in categories) DropdownMenuItem(value: category, child: Text(category))],
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 8),
          AppButton(label: 'List product', onTap: _list),
        ],
      ),
    );
  }
}

class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _name = TextEditingController();
  final _bio = TextEditingController();
  var _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    final state = AppScope.of(context);
    _name.text = state.name;
    _bio.text = state.bio;
    _filled = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        Text('Edit profile', style: BambooType.display(22, colors.ink)),
        const SizedBox(height: 10),
        TextField(
          controller: _name,
          decoration: const InputDecoration(hintText: 'Name'),
        ),
        TextField(
          controller: _bio,
          decoration: const InputDecoration(hintText: 'Bio'),
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Save changes',
          onTap: () {
            final navigator = Navigator.of(context);
            AppScope.of(context).updateProfile(_name.text, _bio.text);
            navigator.pop();
            showToast(navigator.context, 'Profile saved');
          },
        ),
      ],
    );
  }
}

class PhotoDrop extends StatelessWidget {
  const PhotoDrop({required this.photo, required this.label, required this.onTap, super.key});

  final Uint8List? photo;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: photo == null ? 170 : 220,
          width: double.infinity,
          child: CustomPaint(
            painter: DashedRRectPainter(color: colors.green),
            child: photo == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LoopIcon('plus', size: 30, color: colors.green),
                      const SizedBox(height: 6),
                      Text(label, style: BambooType.body(14, colors.green, weight: FontWeight.w600)),
                    ],
                  )
                : Image.memory(photo!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
          ),
        ),
      ),
    );
  }
}
