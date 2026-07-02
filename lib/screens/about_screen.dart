import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _name     = 'Manuel José Mella';
  static const _title    = 'Desarrollador de Software';
  static const _career   = 'Tecnología en Desarrollo de Software';
  static const _school   = 'ITLA — Instituto Tecnológico de Las Américas';
  static const _bio      = 'Apasionado por la tecnología y el desarrollo de aplicaciones '
      'móviles. Actualmente cursando estudios en ITLA, con enfoque en Flutter, '
      'REST APIs y diseño de interfaces modernas.';
  static const _email    = 'elmau634@gmail.com';
  static const _phone    = '+1 (849) 915-4267';
  static const _github   = 'https://github.com/Kish-Devep';
  static const _ig       = 'https://instagram.com/mella.man03';
  static const _photoUrl = 'https://ui-avatars.com/api/?name=Manuel+Mella&size=256&background=006D35&color=fff&bold=true';
  static const _skills   = ['Flutter', 'Dart', 'Firebase', 'REST APIs',
      'Git', 'Android', 'MySQL','JavaScript', 'UI/UX'];
  
  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.pad, 20, AppTheme.pad, 0),
              child: Row(children: [
                Container(padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.handyman_rounded, color: AppTheme.primary, size: 20)),
                const SizedBox(width: 8),
                const Text('Mi Caja de Herramientas',
                    style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13,
                        fontWeight: FontWeight.w700, color: AppTheme.primary)),
                const Spacer(),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(AppTheme.pad, 24, AppTheme.pad, 0),
              height: 140,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF004D40), Color(0xFF00897B)]),
                borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
              child: Stack(children: [
                Positioned(right: -20, top: -20,
                  child: Container(width: 120, height: 120,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(60)))),
                Positioned(left: 30, bottom: -30,
                  child: Container(width: 80, height: 80,
                    decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(40)))),
              ]),
            ),

            Transform.translate(
              offset: const Offset(0, -44),
              child: Column(children: [
                Container(
                  width: 88, height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12),
                        blurRadius: 20, offset: const Offset(0, 6))]),
                  child: ClipOval(child: Image.network(_photoUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppTheme.primary,
                      child: const Icon(Icons.person_rounded, size: 44, color: Colors.white))))),

                const SizedBox(height: 12),

                Text(_name, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                    fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.textPrimary,
                    letterSpacing: -0.5)),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                  child: Text(_title, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                      fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.dark))),

                const SizedBox(height: 6),

                Text(_school, textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'PlusJakartaSans',
                      fontSize: 12, fontWeight: FontWeight.w400, color: AppTheme.textSecondary)),
              ]),
            ),

            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.pad),
                child: Column(children: [
                  // About card
                  FloatingCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('SOBRE MÍ', style: TextStyle(fontFamily: 'PlusJakartaSans',
                          fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.textSecondary,
                          letterSpacing: 1.5)),
                      const SizedBox(height: 12),
                      _InfoRow(icon: Icons.school_rounded, label: _career),
                      const SizedBox(height: 10),
                      Text(_bio, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                          fontSize: 14, fontWeight: FontWeight.w300,
                          color: AppTheme.textSecondary, height: 1.6)),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  FloatingCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('HABILIDADES', style: TextStyle(fontFamily: 'PlusJakartaSans',
                          fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.textSecondary,
                          letterSpacing: 1.5)),
                      const SizedBox(height: 12),
                      Wrap(spacing: 8, runSpacing: 8,
                        children: _skills.map((s) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(color: AppTheme.dark,
                              borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                          child: Text(s, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                              fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)))).toList()),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  FloatingCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      _ContactRow(icon: Icons.email_outlined, iconBg: const Color(0xFFFFEBEE),
                        iconColor: const Color(0xFFC62828),
                        title: 'Correo electrónico', subtitle: _email,
                        onTap: () => _launch('mailto:$_email')),
                      _Divider(),
                      _ContactRow(icon: Icons.phone_outlined, iconBg: const Color(0xFFE8F5E9),
                        iconColor: const Color(0xFF2E7D32),
                        title: 'Teléfono', subtitle: _phone,
                        onTap: () => _launch('tel:$_phone')),
                      _Divider(),
                      _ContactRow(icon: Icons.code_rounded, iconBg: const Color(0xFFF5F5F5),
                        iconColor: AppTheme.dark,
                        title: 'Portafolio / GitHub', subtitle: 'github.com/Kish-Devep',
                        onTap: () => _launch(_github)),
                      _Divider(),
                      _ContactRow(icon: Icons.camera_alt_outlined, iconBg: const Color(0xFFFCE4EC),
                        iconColor: const Color(0xFFAD1457),
                        title: 'Redes Sociales', subtitle: '@mella.man03',
                        onTap: () => _launch(_ig), isLast: true),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: const Color(0xFFF0F0F0),
                        borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.handyman_rounded, size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 8),
                      Text('Mi Caja de Herramientas • v1.0.0',
                        style: TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 12, color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w500)),
                    ]),
                  ),

                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoRow({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 15, color: AppTheme.primary),
    const SizedBox(width: 8),
    Expanded(child: Text(label, style: const TextStyle(fontFamily: 'PlusJakartaSans',
        fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary))),
  ]);
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg, iconColor;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool isLast;
  const _ContactRow({required this.icon, required this.iconBg, required this.iconColor,
      required this.title, required this.subtitle, required this.onTap, this.isLast = false});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.vertical(
      top: Radius.zero,
      bottom: isLast ? const Radius.circular(AppTheme.radiusCard) : Radius.zero),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        Container(width: 40, height: 40,
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor, size: 18)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontFamily: 'PlusJakartaSans',
              fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          Text(subtitle, style: const TextStyle(fontFamily: 'PlusJakartaSans',
              fontSize: 12, fontWeight: FontWeight.w300, color: AppTheme.textSecondary)),
        ])),
        Icon(Icons.chevron_right_rounded, size: 18, color: AppTheme.textSecondary),
      ]),
    ),
  );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
    Divider(height: 0, thickness: 0.5, color: AppTheme.outline,
        indent: 74, endIndent: 0);
}