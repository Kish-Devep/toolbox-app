import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});
  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final _ctrl = TextEditingController(text: 'pikachu');
  bool _loading = false, _playing = false;
  Map<String, dynamic>? _data;
  String? _error;
  final _audio = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _audio.onPlayerComplete.listen((_) { if (mounted) setState(() => _playing = false); });
    _search();
  }
  @override
  void dispose() { _ctrl.dispose(); _audio.dispose(); super.dispose(); }

  static const _typeColors = {
    'fire': Color(0xFFE64A19), 'water': Color(0xFF1565C0),
    'grass': Color(0xFF2E7D32), 'electric': Color(0xFFF9A825),
    'psychic': Color(0xFFAD1457), 'ice': Color(0xFF00838F),
    'dragon': Color(0xFF4527A0), 'dark': Color(0xFF37474F),
    'fairy': Color(0xFFAD1457), 'fighting': Color(0xFFBF360C),
    'poison': Color(0xFF6A1B9A), 'rock': Color(0xFF5D4037),
    'ghost': Color(0xFF4A148C), 'steel': Color(0xFF455A64),
    'ground': Color(0xFF6D4C41), 'flying': Color(0xFF0277BD),
    'bug': Color(0xFF558B2F), 'normal': Color(0xFF616161),
  };

  Color _typeColor(String t) => _typeColors[t] ?? AppTheme.primary;

  Future<void> _search() async {
    final name = _ctrl.text.trim().toLowerCase();
    if (name.isEmpty) return;
    setState(() { _loading = true; _error = null; _data = null; });
    try {
      final res = await http.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/$name'));
      if (res.statusCode == 200) {
        setState(() { _data = jsonDecode(res.body); _loading = false; });
      } else if (res.statusCode == 404) {
        setState(() { _error = 'Pokémon no encontrado. Verifica el nombre.'; _loading = false; });
      } else {
        setState(() { _error = 'Error al consultar la PokéAPI.'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Error de conexión.'; _loading = false; });
    }
  }

  Future<void> _playSound() async {
    if (_data == null) return;
    final url = _data!['cries']?['latest'] as String?;
    if (url == null) return;
    try {
      setState(() => _playing = true);
      await _audio.stop();
      await _audio.play(UrlSource(url));
    } catch (_) {
      setState(() => _playing = false);
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryType = _data != null
        ? (_data!['types'][0]['type']['name'] as String) : 'normal';
    final typeColor = _typeColor(primaryType);
    final bgColor = typeColor.withOpacity(0.08);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTheme.pad, 20, AppTheme.pad, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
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
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                        border: Border.all(color: AppTheme.outline),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
                            blurRadius: 12, offset: const Offset(0, 2))]),
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: (_) => _search(),
                      textCapitalization: TextCapitalization.none,
                      style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'pikachu, charizard...',
                        hintStyle: TextStyle(color: AppTheme.textHint, fontWeight: FontWeight.w300),
                        prefixIcon: Icon(Icons.catching_pokemon, color: AppTheme.textSecondary, size: 18),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 8)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _loading ? null : _search,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppTheme.dark, shape: BoxShape.circle),
                    child: const Icon(Icons.search_rounded, color: Colors.white, size: 20)),
                ),
              ]),
            ]),
          ),

          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
              : _error != null
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('😵', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 16),
                      Text(_error!, textAlign: TextAlign.center,
                          style: const TextStyle(fontFamily: 'PlusJakartaSans',
                              color: AppTheme.textSecondary)),
                    ])))
                : _data == null
                  ? const SizedBox()
                  : _PokemonDetail(data: _data!, typeColor: typeColor,
                      bgColor: bgColor, playing: _playing, onSound: _playSound,
                      typeColorFn: _typeColor),
          ),
        ]),
      ),
    );
  }
}

class _PokemonDetail extends StatelessWidget {
  final Map<String, dynamic> data;
  final Color typeColor, bgColor;
  final bool playing;
  final VoidCallback onSound;
  final Color Function(String) typeColorFn;

  const _PokemonDetail({required this.data, required this.typeColor,
      required this.bgColor, required this.playing,
      required this.onSound, required this.typeColorFn});

  @override
  Widget build(BuildContext context) {
    final name = (data['name'] as String);
    final id = data['id'];
    final exp = data['base_experience'];
    final height = data['height'];
    final weight = data['weight'];
    final types = List.from(data['types']);
    final abilities = List.from(data['abilities']);
    final stats = List.from(data['stats']);
    final imageUrl = data['sprites']?['other']?['official-artwork']?['front_default']
        ?? data['sprites']?['front_default'] as String?;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppTheme.pad, 0, AppTheme.pad, 32),
      child: Column(children: [
        Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Wrap(spacing: 6, children: types.map((t) {
                final tn = t['type']['name'] as String;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: typeColorFn(tn),
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                  child: Text(tn.toUpperCase(), style: const TextStyle(
                      fontFamily: 'PlusJakartaSans', fontSize: 10,
                      fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5)));
              }).toList()),
              Text('#${id.toString().padLeft(3, '0')}',
                style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13,
                    fontWeight: FontWeight.w600, color: typeColor.withOpacity(0.6))),
            ]),
            if (imageUrl != null)
              Image.network(imageUrl, height: 180, fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(Icons.catching_pokemon,
                    size: 100, color: typeColor)),
            Text(name[0].toUpperCase() + name.substring(1),
              style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 32,
                  fontWeight: FontWeight.w900, color: AppTheme.textPrimary, letterSpacing: -1)),
          ]),
        ),

        const SizedBox(height: 12),
        GestureDetector(
          onTap: onSound,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(color: AppTheme.dark,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              playing
                ? const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.volume_up_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(playing ? 'Reproduciendo...' : 'Escuchar sonido',
                style: const TextStyle(fontFamily: 'PlusJakartaSans',
                    fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
            ]),
          ),
        ),

        const SizedBox(height: 12),

        FloatingCard(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(child: _InfoCol(label: 'EXP', value: '$exp')),
            Container(width: 0.5, height: 36, color: AppTheme.outline),
            Expanded(child: _InfoCol(label: 'Altura', value: '${(height/10).toStringAsFixed(1)}m')),
            Container(width: 0.5, height: 36, color: AppTheme.outline),
            Expanded(child: _InfoCol(label: 'Peso', value: '${(weight/10).toStringAsFixed(1)}kg')),
          ]),
        ),

        const SizedBox(height: 12),

        FloatingCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.bolt_rounded, color: typeColor, size: 18),
              const SizedBox(width: 6),
              Text('Habilidades', style: TextStyle(fontFamily: 'PlusJakartaSans',
                  fontSize: 14, fontWeight: FontWeight.w700, color: typeColor)),
            ]),
            const SizedBox(height: 12),
            ...abilities.map((a) {
              final n = (a['ability']['name'] as String).replaceAll('-', ' ');
              final hidden = a['is_hidden'] as bool;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Expanded(child: Text(n[0].toUpperCase() + n.substring(1),
                    style: const TextStyle(fontFamily: 'PlusJakartaSans',
                        fontSize: 14, fontWeight: FontWeight.w500))),
                  if (hidden)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                      child: const Text('Oculta', style: TextStyle(fontFamily: 'PlusJakartaSans',
                          fontSize: 10, fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary)))
                  else
                    Icon(Icons.info_outline_rounded, size: 16, color: typeColor),
                ]),
              );
            }),
          ]),
        ),

        const SizedBox(height: 12),

        FloatingCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.bar_chart_rounded, color: typeColor, size: 18),
              const SizedBox(width: 6),
              Text('Estadísticas Base', style: TextStyle(fontFamily: 'PlusJakartaSans',
                  fontSize: 14, fontWeight: FontWeight.w700, color: typeColor)),
            ]),
            const SizedBox(height: 16),
            ...stats.map((s) {
              final sn = (s['stat']['name'] as String).toUpperCase().replaceAll('-', ' ');
              final sv = s['base_stat'] as int;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(children: [
                  SizedBox(width: 48, child: Text(sn.length > 3 ? sn.substring(0, 3) : sn,
                    style: const TextStyle(fontFamily: 'PlusJakartaSans',
                        fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary))),
                  Expanded(child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: sv / 255,
                      backgroundColor: const Color(0xFFF0F0F0),
                      valueColor: AlwaysStoppedAnimation<Color>(typeColor),
                      minHeight: 6))),
                  const SizedBox(width: 8),
                  SizedBox(width: 28, child: Text('$sv',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontFamily: 'PlusJakartaSans',
                        fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))),
                ]),
              );
            }),
          ]),
        ),
      ]),
    );
  }
}

class _InfoCol extends StatelessWidget {
  final String label, value;
  const _InfoCol({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(label, style: const TextStyle(fontFamily: 'PlusJakartaSans',
        fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
    const SizedBox(height: 4),
    Text(value, style: const TextStyle(fontFamily: 'PlusJakartaSans',
        fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary,
        letterSpacing: -0.5)),
  ]);
}