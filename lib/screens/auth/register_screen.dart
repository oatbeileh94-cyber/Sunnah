import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../constants/app_strings.dart';
import '../../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
        _emailCtrl.text, _passwordCtrl.text, _nameCtrl.text.trim());
    if (mounted) setState(() => _loading = false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(auth.error ?? 'Error')));
    }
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
            child: Column(
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppDesign.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppDesign.cardBorder),
                          ),
                          child: Icon(
                            isAr
                                ? Icons.arrow_forward_ios_rounded
                                : Icons.arrow_back_ios_rounded,
                            color: AppDesign.textPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Text(s.register,
                              style: headline(26,
                                  weight: FontWeight.w800,
                                  color: AppDesign.textPrimary)),
                          const SizedBox(height: 6),
                          Text(
                            isAr
                                ? 'ابدأ رحلتك مع السنة النبوية'
                                : 'Start your Sunnah journey today',
                            style:
                                body(14, color: AppDesign.textSecondary),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: cardDecoration(),
                            child: Column(
                              children: [
                                _field(
                                  controller: _nameCtrl,
                                  label: s.fullName,
                                  icon: Icons.person_outline_rounded,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? s.errorName
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                _field(
                                  controller: _emailCtrl,
                                  label: s.email,
                                  icon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  forceLeftToRight: true,
                                  validator: (v) =>
                                      (v == null || !v.contains('@'))
                                          ? s.errorEmail
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                _field(
                                  controller: _passwordCtrl,
                                  label: s.password,
                                  icon: Icons.lock_outline_rounded,
                                  obscure: true,
                                  forceLeftToRight: true,
                                  validator: (v) =>
                                      (v == null || v.length < 6)
                                          ? s.errorPassword
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                _field(
                                  controller: _confirmCtrl,
                                  label: s.confirmPassword,
                                  icon: Icons.lock_outline_rounded,
                                  obscure: true,
                                  forceLeftToRight: true,
                                  validator: (v) =>
                                      v != _passwordCtrl.text
                                          ? s.errorPasswordMatch
                                          : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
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
                          SizedBox(
                            width: double.infinity,
                            child: GradientButton(
                              onPressed: _loading ? null : _register,
                              isLoading: _loading,
                              child: Text(s.registerButton,
                                  style: headline(16,
                                      weight: FontWeight.w700,
                                      color: Colors.white)),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(s.haveAccount,
                                  style: body(13,
                                      color: AppDesign.textSecondary)),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Text(s.login,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
    bool forceLeftToRight = false,
    String? Function(String?)? validator,
  }) {
    bool _obs = obscure;
    return StatefulBuilder(builder: (context, setS) {
      return TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: _obs,
        textDirection:
            forceLeftToRight ? TextDirection.ltr : null,
        style: body(14, color: AppDesign.textPrimary),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          suffixIcon: obscure
              ? IconButton(
                  icon: Icon(
                      _obs
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20),
                  onPressed: () => setS(() => _obs = !_obs),
                )
              : null,
        ),
        validator: validator,
      );
    });
  }
}
