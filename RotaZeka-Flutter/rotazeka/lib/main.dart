import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/auth/token_store.dart';
import 'core/http/api_client.dart';

import 'features/cities/data/cities_api.dart';
import 'features/cities/ui/cities_list_screen.dart';
import 'features/cities/ui/cities_provider.dart';

import 'features/auth/data/auth_api.dart';
import 'features/auth/data/ui/auth_provider.dart';
import 'features/auth/data/ui/login_screen.dart';

import 'features/ai/data/ai_api.dart';
import 'features/ai/ui/ai_provider.dart';

import 'features/profile/data/profile_api.dart';
import 'features/profile/ui/profile_provider.dart';

/// Global navigatorKey
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

/// Session expired mesajını LoginScreen’de göstermek için flag
bool sessionExpired = false;

void main() {
  runApp(const MyApp());
}

class AppColors {
  static const primary = Color(0xFF00A896);
  static const primaryDark = Color(0xFF05668D);
  static const accent = Color(0xFFF4A261);
  static const background = Color(0xFFF5FAFA);
  static const surface = Color(0xFFFFFFFF);
  static const textDark = Color(0xFF102A43);
  static const textMuted = Color(0xFF627D98);
  static const error = Color(0xFFE76F51);
  static const border = Color(0xFFE0F2F1);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final tokenStore = TokenStore();

    late final AuthProvider authProvider;

    final apiClient = ApiClient(
      tokenStore: tokenStore,
      onUnauthorized: () async {
        await authProvider.logout(reason: 'unauthorized');
        sessionExpired = true;

        navKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      },
    );

    final authApi = AuthApi(client: apiClient, tokenStore: tokenStore);

    authProvider = AuthProvider(api: authApi, store: tokenStore)..checkAuth();

    return MultiProvider(
      providers: [
        Provider<TokenStore>.value(value: tokenStore),
        Provider<ApiClient>.value(value: apiClient),

        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),

        ChangeNotifierProvider(
          create: (ctx) =>
              CitiesProvider(api: CitiesApi(client: ctx.read<ApiClient>())),
        ),

        ChangeNotifierProvider(
          create: (ctx) =>
              AiProvider(api: AiApi(client: ctx.read<ApiClient>())),
        ),

        ChangeNotifierProvider(
          create: (ctx) =>
              ProfileProvider(api: ProfileApi(ctx.read<ApiClient>())),
        ),
      ],
      child: const MyAppView(),
    );
  }
}

class MyAppView extends StatelessWidget {
  const MyAppView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      navigatorKey: navKey,
      debugShowCheckedModeBanner: false,
      title: 'RotaZeka',
      theme: AppTheme.lightTheme,
      home: auth.isCheckingAuth
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : auth.isAuthenticated
          ? const CitiesListScreen()
          : const LoginScreen(),
    );
  }
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.error,
      ),

      fontFamily: 'Roboto',

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textDark,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: AppColors.textDark),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.textDark,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        headlineMedium: TextStyle(
          color: AppColors.textDark,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleLarge: TextStyle(
          color: AppColors.textDark,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: AppColors.textDark,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: AppColors.textMuted,
          fontSize: 16,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textMuted,
          fontSize: 14,
          height: 1.4,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        prefixIconColor: AppColors.textMuted,
        labelStyle: const TextStyle(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.error, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.error, width: 1.6),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withOpacity(0.45),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),

      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textDark,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}
