import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const _palettes = [
  ['#d9f0c4', '#7cc060', '#2e7d4b'],
  ['#fde9c0', '#e2a94b', '#7a8f3a'],
  ['#cfe9ee', '#6bb7a8', '#25664f'],
  ['#f6d9cf', '#c98b6b', '#3c7a4a'],
  ['#e2e0f5', '#8f9ed8', '#2f6f58'],
  ['#e9f2c8', '#a8c64a', '#3a6b2a'],
];

final _svgCache = <int, String>{};

String bambooSvg(int seed) {
  return _svgCache.putIfAbsent(seed, () {
    final index = seed.abs();
    final palette = _palettes[index % _palettes.length];
    final sunX = 280 + (index * 7) % 60;
    final buffer = StringBuffer()
      ..write("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 400 400'>")
      ..write("<defs><linearGradient id='g$index' x1='0' y1='0' x2='0' y2='1'>")
      ..write("<stop offset='0' stop-color='${palette[0]}'/>")
      ..write("<stop offset='1' stop-color='${palette[1]}'/></linearGradient></defs>")
      ..write("<rect width='400' height='400' fill='url(#g$index)'/>")
      ..write("<circle cx='$sunX' cy='90' r='46' fill='#ffffff' opacity='0.5'/>");
    for (var k = 0; k < 5; k++) {
      final x = 50 + k * 70 + ((index * 37 + k * 19) % 30);
      final width = 22 + (k % 2) * 8;
      final opacity = (0.55 + k * 0.1).toStringAsFixed(2);
      buffer.write(
        "<rect x='$x' y='${30 + k * 12}' width='$width' height='400' rx='9' fill='${palette[2]}' opacity='$opacity'/>",
      );
      for (var n = 0; n < 7; n++) {
        buffer.write(
          "<rect x='${x - 2}' y='${60 + k * 12 + n * 52}' width='${width + 4}' height='6' rx='3' fill='#ffffff' opacity='0.35'/>",
        );
      }
      final cx = x + 42;
      final cy = 90 + k * 40;
      buffer.write("<ellipse cx='$cx' cy='$cy' rx='34' ry='9' fill='${palette[2]}' transform='rotate(-25 $cx $cy)'/>");
    }
    buffer.write('</svg>');
    return buffer.toString();
  });
}

class BambooArt extends StatelessWidget {
  const BambooArt({required this.seed, super.key});

  final int seed;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(bambooSvg(seed), fit: BoxFit.cover, width: double.infinity, height: double.infinity);
  }
}

class ArtOrPhoto extends StatelessWidget {
  const ArtOrPhoto({required this.seed, this.photo, super.key});

  final int seed;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    if (photo != null) {
      return Image.memory(photo!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, gaplessPlayback: true);
    }
    return BambooArt(seed: seed);
  }
}
