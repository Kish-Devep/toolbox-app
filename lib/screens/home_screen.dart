import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _tools = [
    _Tool(Icons.person_rounded,    'Género',        Color(0xFF1565C0), Color(0xFFE3F2FD)),
    _Tool(Icons.cake_rounded,      'Edad',          Color(0xFF2E7D32), Color(0xFFE8F5E9)),
    _Tool(Icons.school_rounded,    'Universidades', Color(0xFF6A1B9A), Color(0xFFF3E5F5)),
    _Tool(Icons.wb_sunny_rounded,  'Clima',         Color(0xFFF57F17), Color(0xFFFFF8E1)),
    _Tool(Icons.catching_pokemon,  'Pokémon',       Color(0xFFC62828), Color(0xFFFFEBEE)),
    _Tool(Icons.newspaper_rounded, 'Noticias',      Color(0xFF00695C), Color(0xFFE0F2F1)),
    _Tool(Icons.info_rounded,      'Acerca de',     Color(0xFF37474F), Color(0xFFECEFF1)),
  ];

  @override
  Widget build(BuildContext context) {
    return MeshBackground(
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppTheme.pad, 20, AppTheme.pad, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.handyman_rounded,
                          color: AppTheme.primary, size: 22),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Mi Caja de Herramientas',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppTheme.pad, 24, AppTheme.pad, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  child: Stack(
                    children: [
                      SizedBox(
                        height: 180,
                        width: double.infinity,
                        child: Image.network(
                          'https://media.istockphoto.com/id/177436977/es/foto/caja-de-herramientas-roja-con-herramientas-de-madera-sobre-fondo-blanco.jpg?s=612x612&w=0&k=20&c=vh1y5GEKRrop3U9ccYJqTdGtSheFo1Bi9zWSD0KP8Vw=',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 180,
                            color: const Color(0xFF1B5E20),
                            child: const Icon(Icons.handyman_rounded,
                                size: 64, color: Colors.white30),
                          ),
                          loadingBuilder: (_, child, p) => p == null
                              ? child
                              : Container(
                                  height: 180,
                                  color: const Color(0xFFF0F0F0),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                        color: AppTheme.primary),
                                  ),
                                ),
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                              stops: [0.3, 1.0],
                            ),
                          ),
                        ),
                      ),
                      const Positioned(
                        bottom: 20,
                        left: 20,
                        right: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tu caja de herramientas digital',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.4,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '7 herramientas disponibles',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: Colors.white60,
                                fontSize: 13,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppTheme.pad, 28, AppTheme.pad, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Mi Caja de\nHerramientas',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                        letterSpacing: -1.5,
                        height: 1.05,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Selecciona una herramienta',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        fontWeight: FontWeight.w300,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    SizedBox(height: 28),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.pad),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => AnimationConfiguration.staggeredGrid(
                    position: i,
                    duration: const Duration(milliseconds: 450),
                    columnCount: 2,
                    child: SlideAnimation(
                      verticalOffset: 40,
                      child: FadeInAnimation(
                        child: _ToolCard(tool: _tools[i]),
                      ),
                    ),
                  ),
                  childCount: _tools.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

          ],
        ),
      ),
    );
  }
}

class _Tool {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  const _Tool(this.icon, this.label, this.iconColor, this.bgColor);
}

class _ToolCard extends StatelessWidget {
  final _Tool tool;
  const _ToolCard({super.key, required this.tool});

  @override
  Widget build(BuildContext context) {
    return FloatingCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tool.bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(tool.icon, color: tool.iconColor, size: 22),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  tool.label,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 12, color: AppTheme.textSecondary),
            ],
          ),
        ],
      ),
    );
  }
}