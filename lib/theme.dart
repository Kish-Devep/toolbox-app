import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary       = Color(0xFF006D35);
  static const Color accent        = Color(0xFF00E676);
  static const Color background    = Color(0xFFF9F9F9);
  static const Color surface       = Color(0xFFFFFFFF);
  static const Color textPrimary   = Color(0xFF1A1C1C);
  static const Color textSecondary = Color(0xFF6B7B6C);
  static const Color textHint      = Color(0xFF9E9E9E);
  static const Color outline       = Color(0xFFE8E8E8);
  static const Color dark          = Color(0xFF0A0A0A);

  static const double radiusCard = 24.0;
  static const double radiusPill = 999.0;
  static const double pad        = 24.0;
  static const double gap        = 16.0;

  static TextStyle display(double size, FontWeight w, Color c, {double? spacing, double? height}) =>
    GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: w, color: c,
        letterSpacing: spacing, height: height);

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    textTheme: GoogleFonts.plusJakartaSansTextTheme(),
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: primary, surface: surface),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent, elevation: 0,
      scrolledUnderElevation: 0, foregroundColor: textPrimary,
      titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface, elevation: 0,
      indicatorColor: accent.withOpacity(0.18),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        final active = s.contains(WidgetState.selected);
        return GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? primary : textSecondary);
      }),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
        color: s.contains(WidgetState.selected) ? primary : textSecondary, size: 22)),
    ),
  );
}

class MeshBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  const MeshBackground({super.key, required this.child, this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft, radius: 2.0,
          colors: colors ?? [const Color(0xFFD8F5E8), AppTheme.background])),
      child: Stack(children: [
        Positioned(top: -80, right: -80,
          child: Container(width: 260, height: 260,
            decoration: BoxDecoration(
              color: const Color(0xFF00E676).withOpacity(0.10),
              borderRadius: BorderRadius.circular(130)))),
        Positioned(bottom: 120, left: -50,
          child: Container(width: 180, height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFF2196F3).withOpacity(0.07),
              borderRadius: BorderRadius.circular(90)))),
        child,
      ]),
    );
  }
}

class FloatingCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? radius;
  const FloatingCard({super.key, required this.child, this.padding, this.radius});

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? const EdgeInsets.all(AppTheme.pad),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(radius ?? AppTheme.radiusCard),
      boxShadow: [BoxShadow(
        color: Colors.black.withOpacity(0.055),
        blurRadius: 24, offset: const Offset(0, 4))]),
    child: child,
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const SectionTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: GoogleFonts.plusJakartaSans(
          fontSize: 38, fontWeight: FontWeight.w900,
          color: AppTheme.textPrimary, letterSpacing: -1.4, height: 1.05)),
      if (subtitle != null) ...[
        const SizedBox(height: 8),
        Text(subtitle!, style: GoogleFonts.plusJakartaSans(
            fontSize: 15, fontWeight: FontWeight.w300,
            color: AppTheme.textSecondary, height: 1.5)),
      ],
    ],
  );
}

class PillTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final VoidCallback? onSubmitted;
  final TextInputAction textInputAction;
  const PillTextField({super.key, required this.controller,
      required this.hint, required this.prefixIcon,
      this.onSubmitted, this.textInputAction = TextInputAction.done});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      border: Border.all(color: AppTheme.outline),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
          blurRadius: 12, offset: const Offset(0, 2))]),
    child: TextField(
      controller: controller,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted != null ? (_) => onSubmitted!() : null,
      style: GoogleFonts.plusJakartaSans(fontSize: 15,
          fontWeight: FontWeight.w400, color: AppTheme.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
            color: AppTheme.textHint, fontWeight: FontWeight.w300),
        prefixIcon: Icon(prefixIcon, color: AppTheme.textSecondary, size: 20),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8)),
    ),
  );
}

class DarkPillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  const DarkPillButton({super.key, required this.label,
      this.icon, this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity, height: 54,
    child: ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.dark, foregroundColor: Colors.white,
        disabledBackgroundColor: AppTheme.dark.withOpacity(0.4),
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusPill))),
      child: isLoading
        ? const SizedBox(width: 20, height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
        : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
            Text(label, style: GoogleFonts.plusJakartaSans(
                fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
          ]),
    ),
  );
}
