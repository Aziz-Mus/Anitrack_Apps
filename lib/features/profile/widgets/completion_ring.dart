import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CompletionRing extends StatelessWidget {
  final double percentage;

  const CompletionRing({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    // Mengubah angka desimal menjadi angka bulat untuk UI
    final int displayPercent = (percentage * 100).toInt();

    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        fit:
            StackFit.expand, // Memaksa isi stack untuk memenuhi ukuran SizedBox
        children: [
          // LAPISAN BAWAH : Lingkaran Progress
          CircularProgressIndicator(
            value: percentage,
            strokeWidth: 12.0,
            color: AppColors.primaryAccent,
            backgroundColor: AppColors.surface,
            strokeCap: StrokeCap.round,
          ),

          // LAPISAN ATAS : Teks di tengah
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$displayPercent%',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'COMPLETED',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
