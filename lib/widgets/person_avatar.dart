import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const _avatarColors = [
  Color(0xFF2E8B57),
  Color(0xFF3B7EA1),
  Color(0xFFB7791F),
  Color(0xFF8E5BB5),
  Color(0xFFC2553D),
  Color(0xFF2F8F8A),
];

/// "green_mason" -> "GM", "Ammini Kutty" -> "AK".
String _initials(String name) {
  final words = name.split(RegExp(r'[\s_.\-]+')).where((word) => word.isNotEmpty).toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
  return (words[0].substring(0, 1) + words[1].substring(0, 1)).toUpperCase();
}

Color _avatarColor(String name) {
  var hash = 0;
  for (final unit in name.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return _avatarColors[hash % _avatarColors.length];
}

/// Round initials avatar with a colour picked from the name, so the same
/// person looks the same in chats, banners and product pages.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({required this.name, this.size = 44, this.online = false, super.key});

  final String name;
  final double size;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _avatarColor(name), shape: BoxShape.circle),
            child: Text(
              _initials(name),
              style: BambooType.body(size * 0.36, Colors.white, weight: FontWeight.w700, height: 1),
            ),
          ),
          if (online)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: const Color(0xFF34C759),
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.card, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
