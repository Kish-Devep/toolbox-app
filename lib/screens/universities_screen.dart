import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});
  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  final _ctrl = TextEditingController(text: 'Dominican Republic');
  bool _loading = false;
  List<Map<String, dynamic>> _unis = [];
  String? _error, _searchedCountry;

  @override
  void initState() { super.initState(); _fetch(); }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _fetch() async {
    final country = _ctrl.text.trim();
    if (country.isEmpty) return;
    setState(() { _loading = true; _error = null; _unis = []; });
    try {
      final res = await http.get(Uri.parse(
          'https://adamix.net/proxy.php?country=${Uri.encodeComponent(country)}'));
      if (res.statusCode == 200) {
        setState(() {
          _unis = List<Map<String, dynamic>>.from(jsonDecode(res.body));
          _searchedCountry = country;
          _loading = false;
        });
      } else {
        setState(() { _error = 'No se encontraron resultados.'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Error de conexión.'; _loading = false; });
    }
  }

  Future<void> _launch(String url) async {
    if (!url.startsWith('http')) url = 'https://$url';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.pad, 20, AppTheme.pad, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const SizedBox(height: 28),
                  const Text('Universidades',
                    style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 36,
                        fontWeight: FontWeight.w900, color: AppTheme.textPrimary,
                        letterSpacing: -1.2, height: 1.1)),
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                          border: Border.all(color: AppTheme.outline),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
                              blurRadius: 12, offset: const Offset(0, 2))]),
                        child: TextField(
                          controller: _ctrl,
                          onSubmitted: (_) => _fetch(),
                          style: const TextStyle(fontFamily: 'PlusJakartaSans',
                              fontSize: 14, fontWeight: FontWeight.w400),
                          decoration: InputDecoration(
                            hintText: 'Buscar por país (ej. Spain...)',
                            hintStyle: const TextStyle(color: AppTheme.textHint,
                                fontWeight: FontWeight.w300, fontSize: 14),
                            prefixIcon: const Icon(Icons.public_rounded,
                                color: AppTheme.textSecondary, size: 18),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _loading ? null : _fetch,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.dark,
                          borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                        child: const Text('Buscar',
                          style: TextStyle(fontFamily: 'PlusJakartaSans',
                              fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  // Stats row
                  if (_unis.isNotEmpty)
                    Row(children: [
                      _StatBadge(label: 'TOTAL', value: '${_unis.length}+'),
                      const SizedBox(width: 12),
                      _StatBadge(label: 'PAÍS', value: _searchedCountry ?? ''),
                    ]),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            Expanded(
              child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : _error != null
                  ? Center(child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(_error!, textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red, fontFamily: 'PlusJakartaSans'))))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppTheme.pad, 8, AppTheme.pad, 32),
                      itemCount: _unis.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _UniCard(
                        uni: _unis[i], onTapUrl: _launch),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label, value;
  const _StatBadge({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: AppTheme.accent, width: 3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontFamily: 'PlusJakartaSans',
            fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.textSecondary,
            letterSpacing: 1)),
        Text(value, style: const TextStyle(fontFamily: 'PlusJakartaSans',
            fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary,
            letterSpacing: -0.5)),
      ]),
    );
  }
}

class _UniCard extends StatelessWidget {
  final Map<String, dynamic> uni;
  final Function(String) onTapUrl;
  const _UniCard({required this.uni, required this.onTapUrl});

  @override
  Widget build(BuildContext context) {
    final name = uni['name'] ?? 'Sin nombre';
    final domains = List.from(uni['domains'] ?? []);
    final webPages = List.from(uni['web_pages'] ?? []);
    final country = uni['country'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: AppTheme.accent, width: 3)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
            blurRadius: 10, offset: const Offset(0, 2))]),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(name,
            style: const TextStyle(fontFamily: 'PlusJakartaSans',
                fontSize: 14, fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary, height: 1.3))),
          if (country.isNotEmpty) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
              child: Text(country, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                  fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.textSecondary))),
          ],
        ]),
        if (domains.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 4,
            children: domains.map((d) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                border: Border.all(color: AppTheme.accent.withOpacity(0.3))),
              child: Text(d.toString(), style: const TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 11,
                  fontWeight: FontWeight.w600, color: AppTheme.primary)))).toList()),
        ],
        if (webPages.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...webPages.take(1).map((url) => GestureDetector(
            onTap: () => onTapUrl(url.toString()),
            child: Row(children: [
              const Icon(Icons.open_in_new_rounded, size: 13, color: AppTheme.primary),
              const SizedBox(width: 4),
              Expanded(child: Text(url.toString(),
                style: const TextStyle(fontFamily: 'PlusJakartaSans',
                    fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.primary,
                    decoration: TextDecoration.underline),
                overflow: TextOverflow.ellipsis)),
            ]))),
        ],
      ]),
    );
  }
}