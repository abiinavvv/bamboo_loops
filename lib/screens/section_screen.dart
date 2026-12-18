import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';

class SectionScreen extends StatelessWidget {
  const SectionScreen({required this.sectionId, super.key});

  final String sectionId;

  @override
  Widget build(BuildContext context) {
    final section = sectionById(sectionId);
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    return SubScreen(
      title: section.title,
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: section.items.length,
        itemBuilder: (context, index) {
          final item = section.items[index];
          final on = state.sectionOn(section.id, index);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.bg, borderRadius: BorderRadius.circular(16)),
                  child: Text(section.emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                      Text(item.detail, style: BambooType.body(13, colors.muted)),
                    ],
                  ),
                ),
                Pressable(
                  onTap: () {
                    final wasOn = state.toggleSection(section.id, index);
                    showToast(context, wasOn ? 'Removed' : section.doneLabel);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: on ? colors.lime : colors.green,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (on) ...[LoopIcon('check', size: 14, color: colors.dark), const SizedBox(width: 4)],
                        Text(
                          on ? section.doneLabel : section.action,
                          style: BambooType.body(13, on ? colors.dark : Colors.white, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
