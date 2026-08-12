import 'package:anitrack/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
// import nanti login screen

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

// Tambahkan SingleTickerProviderStateMixin (Ini mesin penggerak animasi Flutter)
class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Sutradara animasi : Durasi 1.2 detik
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Animasi opacity (Transparant menjadi jelas 1.0)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInCubic, // efek melambat diakhir
      ),
    );

    // Animasi posisi (bergeser dari bawah offset Y: 0.1 menuju posisi asli Y : 0.0)
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInCubic,
          ),
        );

    // Mulai animasinya saat layar dibuka
    _animationController.forward();
  }

  @override
  void dispose() {
    // WAJIB: Hentikan dan buang sutradara saat pindah halaman agar tidak bocor memori
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          // 3. Bungkus Column Dengan Transisi Animasi
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Header: Logo & Judul
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.movie_creation_rounded,
                        color: AppColors.primaryAccent,
                        size: 28,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Anitrack',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),

                  // Tengah: Gambar Ilustrasi (Sesuai Referensi)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(32.0),
                    child: Image.asset(
                      'assets/images/welcome_screen_placeholder.png',
                      height:
                          MediaQuery.of(context).size.height *
                          0.50, // Responsif 45% dari tinggi layar
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                  // Bawah: Teks & Tombol
                  Column(
                    children: [
                      const Text(
                        'Start Your Anime Journey',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Track, discover, and immerse yourself in\nthe world of premium anime content',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Tombol Get Started
                      SizedBox(
                        width: double.infinity,
                        // Efek bayangan menyala pada tombol (Glow)
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryAccent.withValues(
                                  alpha: 0.4,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: PrimaryButton(
                            label: "Get Started",
                            icon: Icons.arrow_forward_rounded,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
