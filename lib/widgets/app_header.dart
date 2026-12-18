import 'package:flutter/material.dart';

import '../navigation.dart';
import '../screens/sheets.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'loop_icon.dart';

/// The one header every main tab uses: a small eyebrow line, the page title,
/// and the same three actions in the same order everywhere:
/// Messages, Notifications, Profile.
class AppHeader extends StatelessWidget {
  const AppHeader({required this.eyebrow, required this.title, super.key});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, maxLines: 1, overflow: TextOverflow.ellipsis, style: BambooType.body(13, colors.muted)),
              // Long titles shrink to fit next to the actions instead of
              // wrapping onto a second line.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(title, maxLines: 1, style: BambooType.display(28, colors.ink)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CircleButton(
          semanticLabel: state.unreadMessages > 0 ? 'Messages, ${state.unreadMessages} unread' : 'Messages',
          badge: state.unreadMessages,
          onTap: () => openInbox(context),
          icon: LoopIcon('comment', size: 20, color: colors.ink),
        ),
        const SizedBox(width: 8),
        CircleButton(
          semanticLabel: 'Notifications',
          onTap: () => openNotifications(context),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              LoopIcon('bell', size: 22, color: colors.ink),
              if (!state.notificationsSeen)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5484D),
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.card, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CircleButton(
          semanticLabel: 'Profile',
          onTap: () => openProfile(context),
          icon: LoopIcon('user', size: 22, color: colors.ink),
        ),
      ],
    );
  }
}
