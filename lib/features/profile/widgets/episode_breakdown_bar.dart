import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class EpisodeBreakdownBar extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final Color barColor;

  const EpisodeBreakdownBar({
    super.key,
    required this.label,
    required this.value,
    required this.maxValue,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    // Matematika progress
    double progress = 0.0;
    if (maxValue > 0) {
      progress = value / maxValue;
      if (progress > 1.0) progress = 1.0; // maksimal 100%
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LAPISAN ATAS : Label (Kiri) dan Angka (Kanan)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                value.toString(),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // LAPISAN BAWAH : Garis Progress
          ClipRRect(
            borderRadius: BorderRadius.circular(10.0),
            child: LinearProgressIndicator(
              value: progress,
              color: barColor,
              backgroundColor: AppColors.background,
              minHeight: 6.0,
            ),
          )
        ],
      ),
    );
  }
}
