import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum SnackBarType { success, error, info }

class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    required SnackBarType type,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    // Tutup snackbar yang sedang tampil (jika ada) agar tidak menumpuk
    ScaffoldMessenger.of(context).clearSnackBars();

    // Tentukan warna & Icon BErdasarkan tipe
    Color themeColor;
    IconData icon;

    switch (type) {
      case SnackBarType.success:
        themeColor = AppColors.success;
        icon = Icons.check_circle_rounded;
        break;
      case SnackBarType.error:
        themeColor = Colors.redAccent;
        icon = Icons.error_rounded;
        break;
      // Info
      default:
        themeColor = Colors.blueAccent;
        icon = Icons.info_rounded;
        break;
    }

    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
      duration: const Duration(seconds: 3),

      // Konten Custom
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          // Garis tepi tipis bercahaya
          border: Border.all(
            color: themeColor.withValues(alpha: 0.5),
            width: 1.5,
          ),
          // Bayanagan glowing
          boxShadow: [
            BoxShadow(
              color: themeColor.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Icon(icon, color: themeColor, size: 24),
            const SizedBox(width: 12),

            // Pesan Teks
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Tombol Aksi (Opsional, khusus untuk fitur seperti UNDO)
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  // Sembunyikan snackbar saat tombol di klik
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  onAction();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      color: themeColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
