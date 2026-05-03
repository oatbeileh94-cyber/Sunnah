import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppDesign {
  // ─── Background ───────────────────────────────────────────────────────────
  static const bg = Color(0xFF080F1D);
  static const surface = Color(0xFF0E1929);
  static const card = Color(0xFF122033);
  static const cardBorder = Color(0xFF1C3050);
  static const cardShine = Color(0xFF1E3660);

  // ─── Brand ────────────────────────────────────────────────────────────────
  static const emerald = Color(0xFF10B981);
  static const emeraldLight = Color(0xFF34D399);
  static const emeraldDark = Color(0xFF065F46);
  static const gold = Color(0xFFF59E0B);
  static const goldLight = Color(0xFFFCD34D);
  static const purple = Color(0xFF7C3AED);
  static const purpleLight = Color(0xFFA78BFA);
  static const blue = Color(0xFF3B82F6);
  static const blueLight = Color(0xFF93C5FD);
  static const rose = Color(0xFFE11D48);
  static const roseLight = Color(0xFFFB7185);

  // ─── Text ────────────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFFEFF6FF);
  static const textSecondary = Color(0xFF7B9EC4);
  static const textMuted = Color(0xFF3B5978);

  // ─── Category gradients ──────────────────────────────────────────────────
  static const Map<String, List<Color>> categoryGradients = {
    'prayers': [Color(0xFF10B981), Color(0xFF0891B2)],
    'fasting': [Color(0xFFF59E0B), Color(0xFFEF4444)],
    'dhikr': [Color(0xFF7C3AED), Color(0xFFEC4899)],
    'quran': [Color(0xFF3B82F6), Color(0xFF6366F1)],
    'other': [Color(0xFF34D399), Color(0xFF14B8A6)],
  };

  static List<Color> categoryColors(String cat) =>
      categoryGradients[cat] ?? [emerald, emeraldLight];

  // ─── Gradients ────────────────────────────────────────────────────────────
  static const primaryGradient = LinearGradient(
    colors: [emeraldLight, Color(0xFF0D9488)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const goldGradient = LinearGradient(
    colors: [goldLight, gold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const headerGradient = LinearGradient(
    colors: [Color(0xFF0A1628), Color(0xFF0F2040), Color(0xFF081525)],
    begin: Alignment.topLeft,
    end: Alignment.bottomCenter,
  );

  // ─── Shadows ─────────────────────────────────────────────────────────────
  static List<BoxShadow> glowShadow(Color color, {double intensity = 0.25}) => [
        BoxShadow(
            color: color.withOpacity(intensity),
            blurRadius: 20,
            offset: const Offset(0, 6)),
        BoxShadow(
            color: color.withOpacity(intensity * 0.4),
            blurRadius: 40,
            offset: const Offset(0, 12)),
      ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
        color: Colors.black.withOpacity(0.4),
        blurRadius: 20,
        offset: const Offset(0, 8)),
  ];

  // ─── Border radius ────────────────────────────────────────────────────────
  static const radius = BorderRadius.all(Radius.circular(20));
  static const radiusMd = BorderRadius.all(Radius.circular(14));
  static const radiusSm = BorderRadius.all(Radius.circular(10));
  static const radiusFull = BorderRadius.all(Radius.circular(100));
}

// ─── Text helpers ─────────────────────────────────────────────────────────────
TextStyle headline(double size, {FontWeight weight = FontWeight.bold, Color? color}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppDesign.textPrimary,
      letterSpacing: -0.5,
    );

TextStyle arabic(double size, {FontWeight weight = FontWeight.w600, Color? color}) =>
    GoogleFonts.cairo(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppDesign.textPrimary,
    );

TextStyle body(double size, {FontWeight weight = FontWeight.normal, Color? color}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppDesign.textSecondary,
    );

// ─── Reusable card decoration ────────────────────────────────────────────────
BoxDecoration cardDecoration({
  List<Color>? gradient,
  Color? borderColor,
  double radius = 20,
  bool glow = false,
  Color? glowColor,
}) =>
    BoxDecoration(
      gradient: LinearGradient(
        colors: gradient ?? [AppDesign.card, AppDesign.surface],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? AppDesign.cardBorder,
        width: 1,
      ),
      boxShadow: glow && glowColor != null
          ? AppDesign.glowShadow(glowColor)
          : AppDesign.cardShadow,
    );

class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppDesign.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppDesign.emerald,
          secondary: AppDesign.gold,
          surface: AppDesign.surface,
          background: AppDesign.bg,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: AppDesign.textPrimary),
          titleTextStyle: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppDesign.textPrimary,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.transparent,
          selectedItemColor: AppDesign.emerald,
          unselectedItemColor: AppDesign.textMuted,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppDesign.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppDesign.cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppDesign.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppDesign.emerald, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppDesign.rose),
          ),
          labelStyle: body(14),
          hintStyle: body(14, color: AppDesign.textMuted),
          prefixIconColor: AppDesign.textMuted,
          suffixIconColor: AppDesign.textMuted,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        dividerTheme: const DividerThemeData(
          color: AppDesign.cardBorder,
          thickness: 1,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppDesign.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppDesign.cardShine,
          contentTextStyle: body(14, color: AppDesign.textPrimary),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),
      );
}

// ─── Gradient button widget ───────────────────────────────────────────────────
class GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final List<Color> colors;
  final double height;
  final double borderRadius;
  final bool isLoading;

  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.colors = const [AppDesign.emeraldLight, Color(0xFF0D9488)],
    this.height = 54,
    this.borderRadius = 14,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: onPressed == null ? 0.5 : 1.0,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: AppDesign.glowShadow(colors.first),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(borderRadius),
            splashColor: Colors.white.withOpacity(0.1),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : child,
            ),
          ),
        ),
      ),
    );
  }
}
