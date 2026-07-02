import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _posts = [];
  String? _error;
  static const _apiUrl = 'https://itla.edu.do/wp-json/wp/v2';
  static const _siteName = 'ITLA';
  static const _siteUrl = 'https://itla.edu.do';

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await http.get(Uri.parse('$_apiUrl/posts?per_page=3&_fields=id,title,excerpt,link,date'));
      if (res.statusCode == 200) {
        setState(() { _posts = List<Map<String, dynamic>>.from(jsonDecode(res.body)); _loading = false; });
      } else {
        await _fallback();
      }
    } catch (_) { await _fallback(); }
  }

  Future<void> _fallback() async {
    try {
      final res = await http.get(Uri.parse(
          'https://techcrunch.com/wp-json/wp/v2/posts?per_page=3&_fields=id,title,excerpt,link,date'));
      if (res.statusCode == 200) {
        setState(() { _posts = List<Map<String, dynamic>>.from(jsonDecode(res.body)); _loading = false; });
      } else {
        setState(() { _error = 'No se pudieron cargar las noticias.'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Error de conexión.'; _loading = false; });
    }
  }

  String _strip(String html) => html
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&nbsp;', ' ').replaceAll('&amp;', '&')
    .replaceAll('&#8217;', "'").replaceAll('&#8220;', '"')
    .replaceAll('&#8221;', '"').replaceAll('&lt;', '<').replaceAll('&gt;', '>').trim();

  String _date(String s) {
    try {
      final d = DateTime.parse(s);
      const m = ['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'];
      return '${d.day} de ${m[d.month-1]}, ${d.year}';
    } catch (_) { return s; }
  }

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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                GestureDetector(onTap: _fetch,
                  child: Icon(Icons.refresh_rounded, color: AppTheme.textSecondary, size: 20)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.pad, 32, AppTheme.pad, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FloatingCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(children: [
                    Container(
                      width: 56, height: 56,
                      decoration: BoxDecoration(color: const Color(0xFF003366),
                          borderRadius: BorderRadius.circular(14)),
                      child: const Center(child: Text('ITLA',
                        style: TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text(_siteName, style: TextStyle(fontFamily: 'PlusJakartaSans',
                          fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary,
                          letterSpacing: -0.3)),
                      const SizedBox(height: 2),
                      GestureDetector(
                        onTap: () => _launch(_siteUrl),
                        child: const Text(_siteUrl, style: TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 12, fontWeight: FontWeight.w400, color: AppTheme.primary,
                            decoration: TextDecoration.underline))),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                      child: const Text('WordPress', style: TextStyle(fontFamily: 'PlusJakartaSans',
                          fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.primary))),
                  ]),
                ),

                const SizedBox(height: 28),

                const Text('Últimas Noticias', style: TextStyle(fontFamily: 'PlusJakartaSans',
                    fontSize: 36, fontWeight: FontWeight.w900, color: AppTheme.textPrimary,
                    letterSpacing: -1.2, height: 1.1)),
                const SizedBox(height: 6),
                const Text('Mantente al día con las últimas novedades.',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15,
                      fontWeight: FontWeight.w300, color: AppTheme.textSecondary)),

                const SizedBox(height: 24),
              ]),
            ),
            if (_loading)
              const Center(child: Padding(
                padding: EdgeInsets.all(48),
                child: CircularProgressIndicator(color: AppTheme.primary)))
            else if (_error != null)
              Center(child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(children: [
                  const Icon(Icons.wifi_off_rounded, size: 48, color: AppTheme.textSecondary),
                  const SizedBox(height: 12),
                  Text(_error!, textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textSecondary, fontFamily: 'PlusJakartaSans')),
                  const SizedBox(height: 16),
                  GestureDetector(onTap: _fetch,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(color: AppTheme.dark,
                          borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                      child: const Text('Reintentar', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', color: Colors.white, fontWeight: FontWeight.w700)))),
                ])))
            else
              ...List.generate(_posts.length, (i) {
                final p = _posts[i];
                final title = _strip(p['title']?['rendered'] ?? 'Sin título');
                final excerpt = _strip(p['excerpt']?['rendered'] ?? '');
                final link = p['link'] as String? ?? '';
                final date = _date(p['date'] as String? ?? '');
                final short = excerpt.length > 140 ? '${excerpt.substring(0, 140)}...' : excerpt;

                return Padding(
                  padding: const EdgeInsets.fromLTRB(AppTheme.pad, 0, AppTheme.pad, 16),
                  child: FloatingCard(
                    padding: EdgeInsets.zero,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusCard)),
                        child: Container(
                          height: 160, width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft, end: Alignment.bottomRight,
                              colors: [
                                [const Color(0xFF1A237E), const Color(0xFF283593)],
                                [const Color(0xFF004D40), const Color(0xFF00695C)],
                                [const Color(0xFF1B5E20), const Color(0xFF2E7D32)],
                              ][i % 3],
                            ),
                          ),
                          child: Stack(children: [
                            Positioned(right: -20, top: -20,
                              child: Container(width: 100, height: 100,
                                decoration: BoxDecoration(color: Colors.white.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(50)))),
                            Center(child: Icon(Icons.article_rounded,
                                size: 48, color: Colors.white.withOpacity(0.3))),
                          ]),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(date, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                              fontSize: 11, fontWeight: FontWeight.w500,
                              color: AppTheme.textSecondary)),
                          const SizedBox(height: 6),
                          Text(title, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                              fontSize: 16, fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary, height: 1.3, letterSpacing: -0.3)),
                          if (short.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(short, style: const TextStyle(fontFamily: 'PlusJakartaSans',
                                fontSize: 13, fontWeight: FontWeight.w300,
                                color: AppTheme.textSecondary, height: 1.5)),
                          ],
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: () => _launch(link),
                            child: Row(children: [
                              Text('Visitar', style: TextStyle(fontFamily: 'PlusJakartaSans',
                                  fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                              const SizedBox(width: 4),
                              Icon(Icons.arrow_forward_rounded, size: 14, color: AppTheme.primary),
                            ]),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                );
              }),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.pad, 8, AppTheme.pad, 32),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.dark,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('No te pierdas nada', style: TextStyle(fontFamily: 'PlusJakartaSans',
                      fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white,
                      letterSpacing: -0.4)),
                  const SizedBox(height: 6),
                  Text('Visita el sitio para más noticias.',
                    style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13,
                        fontWeight: FontWeight.w300, color: Colors.white.withOpacity(0.6))),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _launch(_siteUrl),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(color: AppTheme.accent,
                          borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                      child: const Text('Visitar sitio', textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.dark))),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
