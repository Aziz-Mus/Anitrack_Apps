import 'package:anitrack/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'firebase_options.dart';

// Import Theme dan Core
import 'core/theme/app_theme.dart';
import 'core/widgets/app_loading_indicator.dart';

// Import Services
import 'providers/auth_provider.dart';
import 'providers/season_provider.dart';
import 'providers/watchlist_provider.dart';
import 'providers/profile_provider.dart';

// Import Screens
import 'features/auth/screens/welcome_screen.dart';
import 'navigation/main_nav_wrapper.dart';

void main() async {
  // 1. Kunci biding sebelum panggil native code
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Nyalakan mesin Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 3. Jalankan aplikasi
  runApp(const AniTrackApp());
}

class AniTrackApp extends StatelessWidget {
  const AniTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // A. Provider Independen
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SeasonProvider()),
        ChangeNotifierProvider(create: (_) => WatchlistProvider()),

        // B. ProxyProvider: ProfileProvider memantau data WatchlistProvider
        ChangeNotifierProxyProvider<WatchlistProvider, ProfileProvider>(
          create: (_) => ProfileProvider(),
          update: (context, watchlistProvider, previousProfileProvider) {
            previousProfileProvider!.updateWatchlistUpdate(
              watchlistProvider.fullWatchlist, // <--- SEKARANG AMAN!
            );
            return previousProfileProvider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Anitrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AuthGate(),
      ),
    );
  }
}

// AuthGate: Gerbang otomatis penentu halaman
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // 1. Saat Firebase memeriksa sesi login
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: AppLoadingIndicator());
        }

        // 2. Jika user sudah login -> Masuk ke aplikasi utama
        if (snapshot.hasData) {
          return const MainNavWrapper();
        }

        // 3. Jika belum login / logout -> Masuk ke layar welcome
        return const WelcomeScreen();
      },
    );
  }
}
