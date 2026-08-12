import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CoralProgressBar extends StatelessWidget {
  final double progress;

  const CoralProgressBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    // ClipRRect (Clip Rounded Rectangle)
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.0),
      child: LinearProgressIndicator(
        value: progress,
        color: AppColors.primaryAccent,
        backgroundColor: AppColors.background,
        minHeight: 6.0,
      ),
    );
  }
}
