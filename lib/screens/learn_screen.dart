import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';

List<BoxShadow> _learnShadow(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    BoxShadow(
      color: dark ? const Color(0x80000000) : const Color(0x2E12261A),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
}

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  String _topic = 'All';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    final read = state.readLessons.length;
    final query = _search.text.trim().toLowerCase();
    final shown = courses.where((course) {
      if (_topic != 'All' && !course.topics.contains(_topic)) return false;
      if (query.isEmpty) return true;
      final lessonTitles = course.lessonIndexes.map((index) => lessons[index].title);
      final haystack = [
        course.title,
        course.skill,
        course.level,
        ...course.topics,
        ...lessonTitles,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
    return ColoredBox(
      color: page,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, pageBottomGap),
        children: [
          const AppHeader(eyebrow: 'Bamboo academy', title: 'Learn'),
          const SizedBox(height: 14),
          SearchBarButton(hint: 'Search courses', controller: _search, onChanged: (_) => setState(() {})),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: courseFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final topic = courseFilters[index];
                return AppChip(label: topic, selected: _topic == topic, onTap: () => setState(() => _topic = topic));
              },
            ),
          ),
          if (read > 0) ...[
            const SizedBox(height: 14),
            _ContinueCard(read: read, onTap: () => _open(context, courseToContinue(state.readLessons))),
          ],
          const SizedBox(height: 18),
          if (shown.isEmpty)
            EmptyState(
              icon: 'book',
              title: 'No courses match',
              message: 'Try a shorter word, like "craft" or "grow".',
              action: 'Clear search',
              onAction: () => setState(_search.clear),
            ),
          for (var i = 0; i < shown.length; i += 2) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, right: 18),
                    child: _BookCover(
                      course: shown[i],
                      read: shown[i].lessonIndexes.where(state.readLessons.contains).length,
                      tilt: -0.22,
                      onTap: () => _open(context, shown[i]),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18, right: 4),
                    child: i + 1 < shown.length
                        ? _BookCover(
                            course: shown[i + 1],
                            read: shown[i + 1].lessonIndexes.where(state.readLessons.contains).length,
                            tilt: 0.22,
                            onTap: () => _open(context, shown[i + 1]),
                          )
                        : const SizedBox(height: 220),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
          ],
        ],
      ),
    );
  }

  void _open(BuildContext context, Course course) {
    Navigator.of(context).push(slideIn(CourseScreen(course: course)));
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.read, required this.onTap});

  final int read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: _learnShadow(context),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F3D2A), Color(0xFF2E8B57)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('In progress', style: BambooType.body(13, const Color(0xD9EAF8D8), weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('$read of ${lessons.length} lessons read', style: BambooType.display(20, const Color(0xFFEAF8D8))),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                key: const Key('lesson-progress'),
                height: 8,
                width: MediaQuery.sizeOf(context).width * 0.5,
                child: Stack(
                  children: [
                    const ColoredBox(color: Color(0x33FFFFFF), child: SizedBox.expand()),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: lessons.isEmpty ? 0 : read / lessons.length,
                        heightFactor: 1,
                        child: const ColoredBox(key: Key('lesson-progress-fill'), color: Color(0xFFB6E36B)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Binding {
  const _Binding(this.cover, this.spine, this.ink, this.muted);
  final Color cover;
  final Color spine;
  final Color ink;
  final Color muted;
}

const _bindings = [
  _Binding(Color(0xFF1B5E3B), Color(0xFF0E3A24), Color(0xFFEAF8D8), Color(0xFFD7EBD4)),
  _Binding(Color(0xFF8C5A2B), Color(0xFF5C3A18), Color(0xFFFFF6E8), Color(0xFFF3E0C4)),
  _Binding(Color(0xFF245C45), Color(0xFF123228), Color(0xFFE7F6DE), Color(0xFFC9E4C0)),
  _Binding(Color(0xFFF4E4C4), Color(0xFFC6A15A), Color(0xFF1F3D2A), Color(0xFF5C6B58)),
];

_Binding _bindingFor(Course course) {
  final index = courses.indexWhere((item) => item.title == course.title);
  return _bindings[index < 0 ? 0 : index % _bindings.length];
}

class _BookCover extends StatelessWidget {
  const _BookCover({required this.course, required this.read, this.onTap, this.height = 220, this.tilt = 0});

  final Course course;
  final int read;
  final VoidCallback? onTap;
  final double height;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final binding = _bindingFor(course);
    final modules = course.lessonIndexes.length;
    // The cover is a fixed-size drawing of a book, so its text can only grow a
    // little before it runs out of room.
    final book = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: SizedBox(
        height: height,
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateY(tilt)
            ..rotateX(-0.06),
          child: Stack(
            children: [
              Positioned(
                left: 18,
                right: 0,
                top: 14,
                bottom: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7D7BC),
                    boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(4, 6))],
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(width: 7, color: const Color(0xFFF6F0E4)),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 16,
                top: 0,
                height: 12,
                child: ColoredBox(color: Color.lerp(binding.cover, Colors.white, 0.35)!),
              ),
              Positioned(
                left: 0,
                right: 12,
                top: 10,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: binding.cover,
                    boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 12, offset: Offset(5, 8))],
                  ),
                  child: Row(
                    children: [
                      ColoredBox(
                        color: binding.spine,
                        child: const SizedBox(width: 14, height: double.infinity),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 10, 6, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(course.emoji, style: const TextStyle(fontSize: 22)),
                              const SizedBox(height: 6),
                              Text(
                                course.title,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: BambooType.display(15, binding.ink, height: 1.05),
                              ),
                              const Spacer(),
                              Text(
                                'Kerala Bamboo Mission',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: BambooType.body(12, binding.muted, weight: FontWeight.w600, height: 1.2),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                course.skill,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: BambooType.body(12, binding.ink, height: 1.2),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(
                                  value: modules == 0 ? 0 : read / modules,
                                  minHeight: 3,
                                  backgroundColor: binding.ink.withValues(alpha: 0.2),
                                  color: binding.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return book;
    return Pressable(onTap: onTap, child: book);
  }
}

class CourseScreen extends StatefulWidget {
  const CourseScreen({required this.course, super.key});

  final Course course;

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  int? _open;
  final _keys = <int, GlobalKey>{};

  GlobalKey _keyFor(int index) => _keys.putIfAbsent(index, GlobalKey.new);

  void _openModule(int position) {
    setState(() => _open = position);
    AppScope.of(context).markRead(widget.course.lessonIndexes[position]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keyFor(position).currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 240), alignment: 0.2);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    final course = widget.course;
    final outcomes = courseOutcomes(course);
    final readCount = course.lessonIndexes.where(state.readLessons.contains).length;
    final started = readCount > 0;
    final finished = readCount == course.lessonIndexes.length;
    return Scaffold(
      backgroundColor: page,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: CircleButton(
                  semanticLabel: 'Back',
                  onTap: () => Navigator.pop(context),
                  icon: LoopIcon('back', size: 22, color: colors.ink),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Center(
                    child: SizedBox(
                      width: 168,
                      child: _BookCover(course: course, read: readCount, height: 236, tilt: -0.42),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(course.title, style: BambooType.display(28, colors.ink)),
                  const SizedBox(height: 4),
                  Text('Offered by Kerala Bamboo Mission', style: BambooType.body(14, colors.muted)),
                  const SizedBox(height: 6),
                  Text(
                    '${course.level} · ${courseMinutes(course)} min',
                    style: BambooType.body(13, colors.ink, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 18),
                  Text("What you'll learn", style: BambooType.display(18, colors.ink)),
                  const SizedBox(height: 8),
                  for (final line in outcomes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(color: colors.green, shape: BoxShape.circle),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(line, style: BambooType.body(14, colors.ink))),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text('Syllabus', style: BambooType.display(18, colors.ink)),
                  const SizedBox(height: 8),
                  for (var i = 0; i < course.lessonIndexes.length; i++)
                    _ModuleTile(
                      key: _keyFor(i),
                      lesson: lessons[course.lessonIndexes[i]],
                      read: state.readLessons.contains(course.lessonIndexes[i]),
                      open: _open == i,
                      onTap: () => _openModule(i),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: AppButton(
                label: finished
                    ? 'Course complete'
                    : started
                    ? 'Complete the course'
                    : 'Start course',
                onTap: finished
                    ? null
                    : () {
                        if (!started) {
                          _openModule(0);
                          return;
                        }
                        state.completeCourse(course);
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.lesson, required this.read, required this.open, required this.onTap, super.key});

  final Lesson lesson;
  final bool read;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        children: [
          Pressable(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lesson.title, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                        Text(lesson.length, style: BambooType.body(13, colors.muted)),
                        if (read) Text('Read', style: BambooType.body(13, colors.green, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: LoopIcon('chevron-down', size: 20, color: colors.muted),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Text(lesson.body, style: BambooType.body(14, colors.muted)),
            ),
            crossFadeState: open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 240),
          ),
        ],
      ),
    );
  }
}
