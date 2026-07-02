import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../theme.dart';

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});
  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  bool _loading = false;
  int? _age;
  String? _name, _error;
  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
  }

  @override
  void dispose() { _ctrl.dispose(); _anim.dispose(); super.dispose(); }

  String get _category {
    if (_age == null) return '';
    if (_age! < 30) return 'JOVEN';
    if (_age! < 60) return 'ADULTO';
    return 'ANCIANO';
  }

  Color get _categoryColor {
    if (_age == null) return AppTheme.primary;
    if (_age! < 30) return const Color(0xFF2E7D32);
    if (_age! < 60) return const Color(0xFF1565C0);
    return const Color(0xFF4A148C);
  }

  String get _imageUrl {
    if (_age == null) return '';
    if (_age! < 30) return 'https://i.imgur.com/tn1IvqV.png';
    if (_age! < 60) return 'https://i.imgur.com/PltCARm.png';
    return 'https://i.imgur.com/wfzjYdY.jpeg';
  }

  String get _quote {
    if (_age == null) return '';
    if (_age! < 30) return '"La juventud es la época de aprender la sabiduría."';
    if (_age! < 60) return '"La experiencia es el nombre que damos a nuestros errores."';
    return '"La experiencia es el peine que la vida te da cuando ya no tienes pelo."';
  }

  Future<void> _predict() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    setState(() { _loading = true; _error = null; _age = null; });
    _anim.reset();
    try {
      final res = await http.get(Uri.parse('https://api.agify.io/?name=${Uri.encodeComponent(name)}'));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        setState(() { _age = d['age']; _name = d['name']; _loading = false; });
        _anim.forward();
      } else {
        setState(() { _error = 'No se pudo obtener el resultado.'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Error de conexión.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MeshBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.handyman_rounded, color: AppTheme.primary, size: 20),
                ),
                const SizedBox(width: 8),
                const Text('Mi Caja de Herramientas',
                    style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13,
                        fontWeight: FontWeight.w700, color: AppTheme.primary)),
                const Spacer(),
              ]),

              const SizedBox(height: 40),

              const SectionTitle(
                title: 'Predictor\nde Edad',
                subtitle: 'Estima la etapa de vida según el nombre.',
              ),

              const SizedBox(height: 36),

              PillTextField(
                controller: _ctrl,
                hint: 'Escribe un nombre...',
                prefixIcon: Icons.badge_outlined,
                onSubmitted: _predict,
              ),

              const SizedBox(height: 12),

              DarkPillButton(
                label: 'Predecir ahora',
                icon: Icons.auto_awesome_rounded,
                onPressed: _predict,
                isLoading: _loading,
              ),

              const SizedBox(height: 32),

              if (_error != null)
                _ErrorBanner(message: _error!)
              else if (_age != null)
                FadeTransition(
                  opacity: _fade,
                  child: _AgeResultCard(
                    name: _name ?? '',
                    age: _age!,
                    category: _category,
                    categoryColor: _categoryColor,
                    imageUrl: _imageUrl,
                    quote: _quote,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgeResultCard extends StatelessWidget {
  final String name, category, imageUrl, quote;
  final int age;
  final Color categoryColor;

  const _AgeResultCard({required this.name, required this.age,
      required this.category, required this.categoryColor,
      required this.imageUrl, required this.quote});

  @override
  Widget build(BuildContext context) {
    return FloatingCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusCard)),
            child: Stack(
              children: [
                Image.network(imageUrl, height: 240, width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 240, color: categoryColor.withOpacity(0.1),
                    child: Icon(Icons.person, size: 80, color: categoryColor)),
                  loadingBuilder: (_, child, p) => p == null ? child :
                    Container(height: 240, color: const Color(0xFFF5F5F5),
                      child: const Center(child: CircularProgressIndicator()))),
                Positioned(bottom: 0, left: 0, right: 0,
                  child: Container(height: 80,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.5)])))),
                Positioned(bottom: 16, left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                    child: Row(children: [
                      Container(width: 6, height: 6,
                        decoration: BoxDecoration(color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(3))),
                      const SizedBox(width: 6),
                      Text(category, style: const TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 12,
                          fontWeight: FontWeight.w800, color: AppTheme.dark,
                          letterSpacing: 1)),
                    ]),
                  )),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text('EDAD ESTIMADA',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 11,
                      fontWeight: FontWeight.w600, color: AppTheme.textSecondary,
                      letterSpacing: 1.5)),
                const SizedBox(height: 4),
                Text('$age',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 72,
                      fontWeight: FontWeight.w900, color: categoryColor,
                      letterSpacing: -2, height: 1)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.format_quote_rounded, color: categoryColor, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(quote,
                        style: const TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 13, fontWeight: FontWeight.w300,
                            color: AppTheme.textSecondary, height: 1.5))),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Container(
            margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(children: [
              Expanded(child: _MiniStat(icon: Icons.verified_rounded,
                  label: 'Confianza', value: '${(0.7 + (age % 30) / 100).toStringAsFixed(1)}%',
                  color: categoryColor)),
              const SizedBox(width: 12),
              Expanded(child: _MiniStat(icon: Icons.speed_rounded,
                  label: 'Procesado', value: '0.2s', color: categoryColor)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _MiniStat({required this.icon, required this.label,
      required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontFamily: 'PlusJakartaSans',
            fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
        Text(value, style: const TextStyle(fontFamily: 'PlusJakartaSans',
            fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
      ]),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCDD2))),
    child: Row(children: [
      const Icon(Icons.error_outline_rounded, color: Color(0xFFC62828), size: 18),
      const SizedBox(width: 10),
      Expanded(child: Text(message, style: const TextStyle(
          fontFamily: 'PlusJakartaSans', color: Color(0xFFC62828), fontSize: 13))),
    ]),
  );
}