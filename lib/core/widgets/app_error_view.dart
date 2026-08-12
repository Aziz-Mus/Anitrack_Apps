import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'secondary_button.dart';

class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AppErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ikon peringatan
            const Icon(
              Icons.wifi_off_rounded,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),

            // 2. Teks Pesan Error
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),

            // 3. Tombol coba lagi
            SecondaryButton(
              label: "Coba Lagi",
              icon: Icons.refresh,
              onPressed: onRetry,
            )
          ],
        ),
      ),
    );
  }
}
