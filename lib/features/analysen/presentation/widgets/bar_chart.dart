import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Wiederverwendbares Balkendiagramm mit Y-Achse, X-Achsenbeschriftung,
/// optional hervorgehobenem Balken und Tooltip.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.maxValue,
    required this.yLabels,
    required this.xLabels,
    this.highlightIndex,
    this.tooltip,
    this.barsHeight = 88,
  });

  final List<double> values;
  final double maxValue;
  final List<String> yLabels; // oben → unten
  final List<String> xLabels;
  final int? highlightIndex;
  final String? tooltip;
  final double barsHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: barsHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final l in yLabels)
                      Text(
                        l,
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final h = c.maxHeight;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < values.length; i++) ...[
                              if (i > 0) const SizedBox(width: 3),
                              Expanded(
                                child: Container(
                                  height: (values[i] / maxValue)
                                          .clamp(0.0, 1.0)
                                          .toDouble() *
                                      h,
                                  decoration: BoxDecoration(
                                    color: i == highlightIndex
                                        ? AppColors.darkGreen
                                        : AppColors.lightGreen,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (tooltip != null && highlightIndex != null)
                          _tooltip(c.maxWidth, h),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final l in xLabels)
                Text(
                  l,
                  style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tooltip(double width, double h) {
    final n = values.length;
    final centerX = (highlightIndex! + 0.5) / n * width;
    final barTop = h - (values[highlightIndex!] / maxValue).clamp(0.0, 1.0) * h;
    return Positioned(
      left: (centerX - 26).clamp(0.0, width - 52),
      top: (barTop - 22).clamp(0.0, h),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          tooltip!,
          style: const TextStyle(fontSize: 9, color: AppColors.white),
        ),
      ),
    );
  }
}
