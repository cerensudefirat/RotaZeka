import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rotazeka/main.dart';
import 'package:rotazeka/features/cities/ui/cities_list_screen.dart';

import 'auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _goHome() async {
    navKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const CitiesListScreen()),
      (route) => false,
    );
  }

  bool _isValidName(String s) {
    final value = s.trim();
    return value.isNotEmpty && value.length <= 50;
  }

  bool _isValidEmail(String email) {
    final value = email.trim();
    return value.isNotEmpty && value.contains('@') && value.contains('.');
  }

  Future<void> _register(AuthProvider auth) async {
    if (kDebugMode) {
      debugPrint('🟢 REGISTER BUTTON CLICKED');
    }

    final firstName = _firstName.text.trim();
    final lastName = _lastName.text.trim();
    final email = _email.text.trim();
    final password = _password.text.trim();

    if (kDebugMode) {
      debugPrint(
        '🟢 FORM DATA: firstName=$firstName lastName=$lastName email=$email',
      );
      debugPrint('🟢 PASSWORD LENGTH: ${password.length}');
    }

    if (!_isValidName(firstName)) {
      _showMessage('Lütfen geçerli bir ad gir. 1–50 karakter olmalı.');
      return;
    }

    if (!_isValidName(lastName)) {
      _showMessage('Lütfen geçerli bir soyad gir. 1–50 karakter olmalı.');
      return;
    }

    if (!_isValidEmail(email)) {
      _showMessage('Lütfen geçerli bir email gir.');
      return;
    }

    if (password.length < 4) {
      _showMessage('Şifre en az 4 karakter olmalı.');
      return;
    }

    try {
      if (kDebugMode) {
        debugPrint('➡️ RegisterScreen: auth.register çağrılıyor');
      }

      await auth.register(email, password, firstName, lastName);

      if (kDebugMode) {
        debugPrint('✅ RegisterScreen: auth.register tamamlandı');
        debugPrint('✅ RegisterScreen: isAuthenticated=${auth.isAuthenticated}');
      }

      if (!mounted) return;

      if (auth.isAuthenticated) {
        await _goHome();
      } else {
        _showMessage('Kayıt başarılı. Şimdi giriş yapabilirsin.');
        Navigator.pop(context);
      }
    } catch (e, s) {
      if (kDebugMode) {
        debugPrint('❌ RegisterScreen error: $e');
        debugPrintStack(stackTrace: s);
      }

      if (!mounted) return;
      _showMessage('Kayıt başarısız: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0F7F4), Color(0xFFF5FAFA), Color(0xFFFFFFFF)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom -
                    40,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTopBar(auth),

                  const SizedBox(height: 18),

                  _buildLogo(),

                  const SizedBox(height: 22),

                  const Text(
                    'RotaZeka’ya Katıl',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF102A43),
                      letterSpacing: -0.8,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Keşiflerini kaydet, şehirleri adım adım tamamla.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF627D98),
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 30),

                  _buildRegisterCard(auth),

                  const SizedBox(height: 18),

                  TextButton(
                    onPressed: auth.isLoading
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    child: const Text('Zaten hesabın var mı? Giriş yap'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(AuthProvider auth) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0F2F1)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF102A43).withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: IconButton(
            onPressed: auth.isLoading
                ? null
                : () {
                    Navigator.pop(context);
                  },
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF102A43),
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildLogo() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            color: const Color(0xFF00A896).withOpacity(0.12),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00A896), Color(0xFF05668D)],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00A896).withOpacity(0.30),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: const Icon(
            Icons.person_add_alt_1_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
        Positioned(
          right: 8,
          bottom: 12,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFF4A261),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Icon(
              Icons.explore_rounded,
              color: Colors.white,
              size: 15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterCard(AuthProvider auth) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE0F2F1), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF102A43).withOpacity(0.08),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Yeni Hesap Oluştur',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: Color(0xFF102A43),
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Kişisel rotalarını ve gezdiğin şehirleri hesabında sakla. TEST',
            style: TextStyle(
              color: Color(0xFF627D98),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _firstName,
                  enabled: !auth.isLoading,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Ad',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _lastName,
                  enabled: !auth.isLoading,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Soyad',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _email,
            enabled: !auth.isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _password,
            enabled: !auth.isLoading,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!auth.isLoading) {
                _register(auth);
              }
            },
            decoration: InputDecoration(
              labelText: 'Şifre',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: auth.isLoading
                    ? null
                    : () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: auth.isLoading ? null : () => _register(auth),
              child: auth.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Kayıt Ol'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF5FAFA),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE0F2F1)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.travel_explore_rounded,
                  color: Color(0xFF00A896),
                  size: 22,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'RotaZeka hesabınla gezdiğin yerleri takip edebilir ve şehir keşiflerini kaydedebilirsin.',
                    style: TextStyle(
                      color: Color(0xFF627D98),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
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
