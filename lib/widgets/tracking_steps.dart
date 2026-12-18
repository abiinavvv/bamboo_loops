import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const trackingSteps = ['Placed', 'Packed', 'Shipped', 'Delivered'];

class TrackingSteps extends StatelessWidget {
  const TrackingSteps({this.step = 0, super.key});

  final int step;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final current = step.clamp(0, trackingSteps.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (current + 0.35) / trackingSteps.length,
            minHeight: 6,
            backgroundColor: colors.line,
            color: colors.green,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < trackingSteps.length; i++)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: i == 0
                      ? Alignment.centerLeft
                      : i == trackingSteps.length - 1
                      ? Alignment.centerRight
                      : Alignment.center,
                  child: Text(
                    trackingSteps[i],
                    style: BambooType.body(
                      12,
                      i <= current ? colors.green : colors.muted,
                      weight: i == current ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The same four steps as [TrackingSteps], drawn top to bottom with a line
/// of detail under each, for the orders list.
class TrackingTimeline extends StatelessWidget {
  const TrackingTimeline({required this.notes, this.step = 0, super.key});

  final int step;

  /// One line per step in [trackingSteps].
  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final current = step.clamp(0, trackingSteps.length - 1);
    return Column(
      children: [
        for (var i = 0; i < trackingSteps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 22,
                  child: Column(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= current ? colors.green : colors.card,
                          border: Border.all(color: i <= current ? colors.green : colors.line, width: 2),
                        ),
                      ),
                      if (i < trackingSteps.length - 1)
                        Expanded(child: Container(width: 2, color: i < current ? colors.green : colors.line)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < trackingSteps.length - 1 ? 12 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trackingSteps[i],
                          style: BambooType.body(
                            14,
                            i <= current ? colors.ink : colors.muted,
                            weight: i == current ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        if (i < notes.length) Text(notes[i], style: BambooType.body(13, colors.muted)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
