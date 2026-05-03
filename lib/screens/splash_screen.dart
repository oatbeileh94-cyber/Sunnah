import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/tasks_provider.dart';
import '../theme/app_theme.dart';
import 'auth/login_screen.dart';
import 'home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _ring;
  late AnimationController _fade;
  late Animation<double> _ringAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ring = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fade = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _ringAnim =
        CurvedAnimation(parent: _ring, curve: Curves.easeOutCubic);
    _fadeAnim = CurvedAnimation(parent: _fade, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _ring, curve: Curves.elasticOut));
    _ring.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _fade.forward();
    });
  }

  @override
  void dispose() {
    _ring.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.status == AuthStatus.authenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final tasks = context.read<TasksProvider>();
            await tasks.loadForUser(auth.user!.uid);
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            }
          });
        } else if (auth.status == AuthStatus.unauthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            }
          });
        }

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppDesign.headerGradient,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo ring
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppDesign.emeraldLight, Color(0xFF0D9488)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: AppDesign.glowShadow(
                            AppDesign.emerald,
                            intensity: 0.5),
                      ),
                      child: const Icon(
                        Icons.mosque_outlined,
                        color: Colors.white,
                        size: 54,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      children: [
                        Text('Sunnah Tracker',
                            style: headline(30,
                                weight: FontWeight.w800,
                                color: AppDesign.textPrimary)),
                        const SizedBox(height: 6),
                        Text('متتبع السنة',
                            style: arabic(22,
                                weight: FontWeight.w500,
                                color: AppDesign.emerald)),
                        const SizedBox(height: 48),
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            color: AppDesign.emerald.withOpacity(0.7),
                            strokeWidth: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
