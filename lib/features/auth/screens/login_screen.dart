import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/primary_button.dart';

import '../../../providers/auth_provider.dart';
import '../../../navigation/main_nav_wrapper.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Satpam form (untuk validasi semua kolom sekaligus)
  final _formKey = GlobalKey<FormState>();
  // Pulpen penyimpanan teks
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    // WAJIB: Hancurkan pulpen saat halaman ditutup agar RAM tidak bocor
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    // 1. Panggil satpam depan untuk memvalidasi input email dan password
    if (_formKey.currentState!.validate()) {
      // Tutup keyboard HP agar layar lega
      FocusScope.of(context).unfocus();

      // 2. Panggil Manajer (AuthProvider) untuk melakukan login ke Firebase
      final authProvider = context.read<AuthProvider>();

      await authProvider.login(
        _emailController.text
            .trim(), // Menghapus spasi tidak sengaja diawal/diakhir
        _passwordController.text.trim(),
      );

      // 3. WAJIB: Cek apakah layar masih aktif sebelum melakukan navigasi
      if (!mounted) return;

      // 4. Cek hasil kerja Manajer
      if (authProvider.errorMessage == null) {
        // SUKSES : Masuk ke aplikasi utama
        // pushReplacement menghapus sejarak layar Login agar user tidak bisa "Back" ke login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainNavWrapper()),
        );
      } else {
        // GAGAL : Munculkan pesan error warna merah di bawah layar (SnackBar)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage!),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // ScrollView mencegah layar tertimpa keyboard
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please log in to continue your anime journey',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 48),

                // Form Email
                CustomTextField(
                  hintText: 'Email Address',
                  controller: _emailController,
                  prefixIcon: Icons.email_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email cannot be empty';
                    }
                    if (!value.contains('@')) {
                      return 'Invalid email format';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // FROM PASSWORD
                CustomTextField(
                  hintText: 'Password',
                  controller: _passwordController,
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password cannot be empty';
                    }
                    if (value.length < 8) {
                      return 'Password must be at least 8 characters long';
                    }
                    return null;
                  },
                ),

                // LUPA PASSWORD (UX Tambahan)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(color: AppColors.primaryAccent),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // TOMBOL LOGIN
                SizedBox(
                  width: double.infinity,
                  child: Consumer<AuthProvider>(
                    builder: (context, auth, child) {
                      return PrimaryButton(
                        label: 'Login',
                        isLoading: auth.isLoading, // Spinner putar otomatis saat true
                        onPressed: _handleLogin,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // FOOTER SIGN UP
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        " Sign Up",
                        style: TextStyle(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.bold,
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
    );
  }
}
