import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const _paths = {
  'cap': "<path d='M2 9l10-5 10 5-10 5z'/><path d='M6 11v5c0 1.5 3 3 6 3s6-1.5 6-3v-5'/>",
  'gear': "<circle cx='12' cy='12' r='3.5'/><path d='M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M19.1 4.9L17 7M7 17l-2.1 2.1'/>",
  'sprout': "<path d='M12 21v-9'/><path d='M12 12C12 8 9 6 5 6c0 4 2 6 7 6zM12 14c0-3 2-5 6-5 0 4-2 5-6 5z'/>",
  'people': "<circle cx='9' cy='8' r='3.5'/><path d='M2 20c0-4 3-6 7-6s7 2 7 6'/><circle cx='17.5' cy='9' r='2.5'/><path d='M18 14c3 0 4.5 2 4.5 5'/>",
  'cal': "<rect x='3' y='5' width='18' height='16' rx='3'/><path d='M3 10h18M8 3v4M16 3v4'/>",
  'menu': "<path d='M4 7h16M4 12h16M4 17h16'/>",
  'bell': "<path d='M6 9a6 6 0 0112 0c0 6 2 7 2 7H4s2-1 2-7zM10 20a2 2 0 004 0'/>",
  'home': "<path d='M3 11l9-8 9 8v10H3z'/>",
  'shop': "<path d='M4 7h16l-1 13H5z'/><path d='M9 7a3 3 0 016 0'/>",
  'book': "<path d='M3 5h7a2 2 0 012 2v13a2 2 0 00-2-2H3zM21 5h-7a2 2 0 00-2 2v13a2 2 0 012-2h7z'/>",
  'user': "<circle cx='12' cy='8' r='4'/><path d='M4 21c0-4 4-6 8-6s8 2 8 6'/>",
  'heart': "<path d='M12 21s-8-5.5-8-11a4.5 4.5 0 018-2.8A4.5 4.5 0 0120 10c0 5.5-8 11-8 11z'/>",
  'comment': "<path d='M21 12a8 8 0 01-11.5 7.2L3 21l1.8-6A8 8 0 1121 12z'/>",
  'share': "<path d='M22 2L11 13M22 2l-7 20-4-9-9-4z'/>",
  'search': "<circle cx='11' cy='11' r='7'/><path d='M21 21l-5-5'/>",
  'cart': "<circle cx='9' cy='20' r='1.5'/><circle cx='18' cy='20' r='1.5'/><path d='M2 3h3l3 12h11l2-8H6'/>",
  'plus': "<path d='M12 5v14M5 12h14'/>",
  'minus': "<path d='M5 12h14'/>",
  'chevron': "<path d='M9 6l6 6-6 6'/>",
  'chevron-down': "<path d='M6 9l6 6 6-6'/>",
  'star': "<path d='M12 3.5l2.6 5.3 5.8.8-4.2 4.1 1 5.8L12 16.8l-5.2 2.7 1-5.8-4.2-4.1 5.8-.8z'/>",
  'x': "<path d='M6 6l12 12M18 6L6 18'/>",
  'bm': "<path d='M6 3h12v18l-6-4-6 4z'/>",
  'check': "<path d='M5 13l4 4L19 7'/>",
  'box': "<path d='M21 8l-9-5-9 5v8l9 5 9-5zM3 8l9 5 9-5M12 13v8'/>",
  'grid': "<rect x='4' y='4' width='6' height='6' rx='1'/><rect x='14' y='4' width='6' height='6' rx='1'/><rect x='4' y='14' width='6' height='6' rx='1'/><rect x='14' y='14' width='6' height='6' rx='1'/>",
  'poles': "<path d='M7 3v18M12 6v15M17 3v18'/>",
  'chair': "<path d='M7 10V5h10v5M7 10v9M17 10v9M7 14h10'/>",
  'basket': "<path d='M5 10h14l-1.2 9H6.2z'/><path d='M4 10c2.2-4 13.8-4 16 0M9 10v9M15 10v9'/>",
  'utensils': "<path d='M7 3v6a2 2 0 004 0V3M9 9v12M16 3c1.6 1.6 1.6 4.2 0 6v11'/>",
  'lantern': "<path d='M9 4h6M10 4v2h4V4M8 8h8l-1 9H9zM10 17v3M14 17v3M8 12h8'/>",
  'mic': "<path d='M12 3a3 3 0 00-3 3v6a3 3 0 006 0V6a3 3 0 00-3-3z'/><path d='M6 11a6 6 0 0012 0M12 17v4'/>",
  'spark': "<path d='M12 3l1.4 4.6L18 9l-4.6 1.4L12 15l-1.4-4.6L6 9l4.6-1.4z'/><path d='M18 14l.7 2.1L21 17l-2.3.7L18 20l-.7-2.3L15 17l2.3-.9z'/>",
  'back': "<path d='M15 6l-6 6 6 6'/>",
  'send': "<path d='M12 19V5M6 11l6-6 6 6'/>",
  'wifi-off': "<path d='M2 8.8a15 15 0 014.4-2.7M10 5a15 15 0 0112 3.8M5 12.4a10 10 0 015-2.6M15.6 10.3A10 10 0 0119 12.4M8.6 15.9a5 5 0 016.8 0'/><path d='M12 19.5h.01'/><path d='M3 3l18 18'/>",
  'image':
      "<rect x='3' y='5' width='18' height='14' rx='2'/><circle cx='8.5' cy='10' r='1.5'/><path d='M21 16l-5-5-9 8'/>",
  'stop': "<rect x='6' y='6' width='12' height='12' rx='2.5'/>",
  'speaker': "<path d='M4 10v4h3l5 4V6L7 10z'/><path d='M16 9a4 4 0 010 6'/><path d='M18 7a7 7 0 010 10'/>",
};

class LoopIcon extends StatelessWidget {
  const LoopIcon(this.name, {this.size = 22, this.color, this.filled = false, super.key});

  final String name;
  final double size;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final paint = color ?? IconTheme.of(context).color ?? const Color(0xFF12261A);
    final hex = _hex(paint);
    final body = _paths[name] ?? _paths['plus']!;
    final fill = filled ? hex : 'none';
    final svg =
        "<svg xmlns='http://www.w3.org/2000/svg' width='$size' height='$size' viewBox='0 0 24 24' fill='$fill' stroke='$hex' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>$body</svg>";
    return SvgPicture.string(svg, width: size, height: size);
  }

  static String _hex(Color color) {
    final argb = color.toARGB32();
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  }
}
