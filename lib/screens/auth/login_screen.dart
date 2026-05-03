import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../constants/app_strings.dart';
import '../../theme/app_theme.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _resetSent = false;
  late AnimationController _anim;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok =
        await context.read<AuthProvider>().signIn(_emailCtrl.text, _passwordCtrl.text);
    if (mounted) setState(() => _loading = false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.read<AuthProvider>().error ?? 'Error'),
      ));
    }
  }

  Future<void> _resetPassword() async {
    if (_emailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter your email first')));
      return;
    }
    final ok = await context
        .read<AuthProvider>()
        .sendPasswordReset(_emailCtrl.text);
    if (mounted) setState(() => _resetSent = ok);
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    final s = t(locale);
    final isAr = locale == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppDesign.headerGradient),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 48),
                        // Logo
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppDesign.emeraldLight, Color(0xFF0D9488)],
                            ),
                            boxShadow: AppDesign.glowShadow(AppDesign.emerald,
                                intensity: 0.5),
                          ),
                          child: const Icon(Icons.mosque_outlined,
                              color: Colors.white, size: 40),
                        ),
                        const SizedBox(height: 20),
                        Text(s.appName,
                            style: arabic(26,
                                weight: FontWeight.w800,
                                color: AppDesign.textPrimary)),
                        const SizedBox(height: 6),
                        Text(
                          isAr ? 'مرحباً بعودتك' : 'Welcome back',
                          style: body(14, color: AppDesign.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        // Language toggle
                        GestureDetector(
                          onTap: () => context
                              .read<LocaleProvider>()
                              .setLocale(isAr ? 'en' : 'ar'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppDesign.emerald.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: AppDesign.emerald.withOpacity(0.3)),
                            ),
                            child: Text(
                              isAr ? 'English' : 'العربية',
                              style: body(13,
                                  color: AppDesign.emerald,
                                  weight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        // Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: cardDecoration(),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                textDirection: TextDirection.ltr,
                                style: body(14,
                                    color: AppDesign.textPrimary),
                                decoration: InputDecoration(
                                  labelText: s.email,
                                  prefixIcon: const Icon(Icons.email_outlined,
                                      size: 20),
                                ),
                                validator: (v) =>
                                    (v == null || !v.contains('@'))
                                        ? s.errorEmail
                                        : null,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordCtrl,
                                obscureText: _obscure,
                                textDirection: TextDirection.ltr,
                                style: body(14,
                                    color: AppDesign.textPrimary),
                                decoration: InputDecoration(
                                  labelText: s.password,
                                  prefixIcon: const Icon(Icons.lock_outline,
                                      size: 20),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                        _obscure
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        size: 20),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: (v) =>
                                    (v == null || v.length < 6)
                                        ? s.errorPassword
                                        : null,
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: isAr
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: _resetPassword,
                                  child: Text(
                                    _resetSent ? s.resetSent : s.forgotPassword,
                                    style: body(12,
                                        color: _resetSent
                                            ? AppDesign.emerald
                                            : AppDesign.gold,
                                        weight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Error
                        if (context.watch<AuthProvider>().error != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppDesign.rose.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: AppDesign.rose.withOpacity(0.3)),
                            ),
                            child: Text(
                              context.watch<AuthProvider>().error!,
                              style: body(13, color: AppDesign.roseLight),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        // Login button
                        SizedBox(
                          width: double.infinity,
                          child: GradientButton(
                            onPressed: _loading ? null : _login,
                            isLoading: _loading,
                            child: Text(s.loginButton,
                                style: headline(16,
                                    weight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(s.noAccount,
                                style: body(13,
                                    color: AppDesign.textSecondary)),
                            GestureDetector(
                              onTap: () => Navigator.push(context,
                                  MaterialPageRoute(
                                      builder: (_) => const RegisterScreen())),
                              child: Text(s.register,
                                  style: body(13,
                                      color: AppDesign.emerald,
                                      weight: FontWeight.w700)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
