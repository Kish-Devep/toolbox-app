import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../theme.dart';

class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});
  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _gender, _name, _error;
  double? _probability;
  int? _count;
  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
  }

  @override
  void dispose() { _ctrl.dispose(); _anim.dispose(); super.dispose(); }

  bool get _isMale => _gender == 'male';

  Future<void> _predict() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    setState(() { _loading = true; _error = null; _gender = null; });
    _anim.reset();
    try {
      final res = await http.get(Uri.parse('https://api.genderize.io/?name=${Uri.encodeComponent(name)}'));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        setState(() {
          _gender = d['gender'];
          _probability = (d['probability'] as num?)?.toDouble();
          _count = d['count'];
          _name = d['name'];
          _loading = false;
        });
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
      colors: _gender == null ? null : (_isMale
          ? [const Color(0xFFE3F2FD), const Color(0xFFF9F9F9)]
          : [const Color(0xFFFCE4EC), const Color(0xFFF9F9F9)]),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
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
                title: 'Predictor de\nGénero',
                subtitle: 'Averigua el género probable basado en un nombre.',
              ),

              const SizedBox(height: 36),

              PillTextField(
                controller: _ctrl,
                hint: 'Escribe un nombre...',
                prefixIcon: Icons.person_outline_rounded,
                onSubmitted: _predict,
              ),

              const SizedBox(height: 12),

              DarkPillButton(
                label: 'Predecir Género',
                icon: Icons.auto_awesome_rounded,
                onPressed: _predict,
                isLoading: _loading,
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.outline),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.textSecondary),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Datos basados en estadísticas internacionales.',
                        style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13,
                            fontWeight: FontWeight.w300, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              if (_error != null)
                _ErrorBanner(message: _error!)
              else if (_gender != null)
                FadeTransition(
                  opacity: _fade,
                  child: _GenderCard(
                    name: _name ?? '',
                    isMale: _isMale,
                    probability: _probability ?? 0,
                    count: _count ?? 0,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final String name;
  final bool isMale;
  final double probability;
  final int count;

  const _GenderCard({required this.name, required this.isMale,
      required this.probability, required this.count});

  @override
  Widget build(BuildContext context) {
    final color = isMale ? const Color(0xFF1565C0) : const Color(0xFFAD1457);
    final bgColor = isMale ? const Color(0xFFE3F2FD) : const Color(0xFFFCE4EC);

    return FloatingCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusCard)),
            ),
            child: Column(
              children: [
                Text(
                  isMale ? '♂' : '♀',
                  style: TextStyle(fontSize: 72, color: color, height: 1),
                ),
                const SizedBox(height: 12),
                Text(
                  name.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  ),
                  child: Text(
                    isMale ? 'MASCULINO' : 'FEMENINO',
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(child: _StatCol(label: 'Probabilidad',
                    value: '${(probability * 100).toStringAsFixed(1)}%', color: color)),
                Container(width: 1, height: 40, color: AppTheme.outline),
                Expanded(child: _StatCol(label: 'Muestras',
                    value: count.toString(), color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatCol({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 26,
            fontWeight: FontWeight.w900, color: color, letterSpacing: -0.5)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 12,
            fontWeight: FontWeight.w400, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded, color: Color(0xFFC62828), size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(message,
            style: const TextStyle(fontFamily: 'PlusJakartaSans',
                color: Color(0xFFC62828), fontSize: 13))),
      ]),
    );
  }
}