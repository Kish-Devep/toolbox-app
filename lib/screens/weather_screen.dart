import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../theme.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _loading = true;
  Map<String, dynamic>? _data;
  String? _error;

  static const double _lat = 18.4861, _lon = -69.9312;
  static const String _city = 'Santo Domingo, RD';

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await http.get(Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$_lat&longitude=$_lon'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,'
        'precipitation,weather_code,wind_speed_10m,uv_index'
        '&daily=temperature_2m_max,temperature_2m_min,precipitation_sum,weather_code'
        '&timezone=America%2FSanto_Domingo&forecast_days=5'));
      if (res.statusCode == 200) {
        setState(() { _data = jsonDecode(res.body); _loading = false; });
      } else {
        setState(() { _error = 'Error al obtener clima.'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Error de conexión.'; _loading = false; });
    }
  }

  String _desc(int code) {
    if (code == 0) return 'Cielo despejado';
    if (code <= 3) return 'Parcialmente nublado';
    if (code <= 48) return 'Nublado';
    if (code <= 67) return 'Lluvia';
    if (code <= 82) return 'Chubascos';
    return 'Tormenta';
  }

  IconData _icon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.cloud_queue_rounded;
    if (code <= 48) return Icons.cloud_rounded;
    if (code <= 67) return Icons.water_drop_rounded;
    if (code <= 82) return Icons.grain_rounded;
    return Icons.thunderstorm_rounded;
  }

  String _day(String dateStr, int i) {
    if (i == 0) return 'Hoy';
    if (i == 1) return 'Mañana';
    final d = DateTime.parse(dateStr);
    const days = ['Dom','Lun','Mar','Mié','Jue','Vie','Sáb'];
    return days[d.weekday % 7];
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(child: CircularProgressIndicator(color: AppTheme.primary)));

    if (_error != null) return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.wifi_off_rounded, size: 64, color: AppTheme.textSecondary),
        const SizedBox(height: 16),
        Text(_error!, style: const TextStyle(color: AppTheme.textSecondary,
            fontFamily: 'PlusJakartaSans')),
        const SizedBox(height: 20),
        GestureDetector(onTap: _fetch,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(color: AppTheme.dark,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
            child: const Text('Reintentar', style: TextStyle(fontFamily: 'PlusJakartaSans',
                color: Colors.white, fontWeight: FontWeight.w700)))),
      ])));

    final cur = _data!['current'];
    final daily = _data!['daily'];
    final code = (cur['weather_code'] as num).toInt();
    final temp = (cur['temperature_2m'] as num).toDouble();
    final feels = (cur['apparent_temperature'] as num).toDouble();
    final humidity = (cur['relative_humidity_2m'] as num).toInt();
    final wind = (cur['wind_speed_10m'] as num).toDouble();
    final uv = (cur['uv_index'] as num?)?.toDouble() ?? 0;
    final rain = (cur['precipitation'] as num).toDouble();

    final days = List<String>.from(daily['time']);
    final maxT = List<num>.from(daily['temperature_2m_max']);
    final minT = List<num>.from(daily['temperature_2m_min']);
    final codes = List<num>.from(daily['weather_code']);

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
                GestureDetector(onTap: _fetch,
                  child: Icon(Icons.refresh_rounded, color: AppTheme.textSecondary, size: 20)),
              ]),
            ),

            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.pad),
              child: Column(children: [
                Text(_city.toUpperCase(),
                  style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 11,
                      fontWeight: FontWeight.w600, color: AppTheme.textSecondary,
                      letterSpacing: 2)),
                const SizedBox(height: 16),
                Icon(_icon(code), size: 80, color: AppTheme.primary),
                const SizedBox(height: 8),
                RichText(text: TextSpan(
                  text: '${temp.toStringAsFixed(0)}',
                  style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 88,
                      fontWeight: FontWeight.w900, color: AppTheme.textPrimary,
                      letterSpacing: -3, height: 1),
                  children: const [TextSpan(text: '°C',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w300,
                        color: AppTheme.textSecondary))])),
                const SizedBox(height: 4),
                Text(_desc(code), style: const TextStyle(fontFamily: 'PlusJakartaSans',
                    fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary,
                    letterSpacing: -0.3)),
                const SizedBox(height: 4),
                Text('Sensación: ${feels.toStringAsFixed(0)}°C',
                  style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14,
                      fontWeight: FontWeight.w300, color: AppTheme.textSecondary)),
              ]),
            ),

            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.pad),
              child: FloatingCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _WStat(icon: Icons.water_drop_outlined, label: 'HUMEDAD', value: '$humidity%'),
                    _Divider(),
                    _WStat(icon: Icons.air_rounded, label: 'VIENTO', value: '${wind.toStringAsFixed(0)} km/h'),
                    _Divider(),
                    _WStat(icon: Icons.umbrella_rounded, label: 'LLUVIA', value: '${rain.toStringAsFixed(0)}%'),
                    _Divider(),
                    _WStat(icon: Icons.wb_sunny_outlined, label: 'ÍNDICE UV', value: '${uv.toStringAsFixed(0)} (${uv > 7 ? "Alto" : uv > 4 ? "Mod" : "Bajo"})'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.pad),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('PRONÓSTICO 5 DÍAS',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 11,
                      fontWeight: FontWeight.w600, color: AppTheme.textSecondary,
                      letterSpacing: 1.5)),
                const SizedBox(height: 12),
                ...List.generate(days.length, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppTheme.outline, width: 0.5))),
                    child: Row(children: [
                      SizedBox(width: 56, child: Text(_day(days[i], i),
                        style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14,
                            fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textPrimary))),
                      Icon(_icon(codes[i].toInt()), size: 20, color: AppTheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(_desc(codes[i].toInt()),
                        style: const TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 13, fontWeight: FontWeight.w300,
                            color: AppTheme.textSecondary))),
                      Text('${maxT[i].toStringAsFixed(0)}°',
                        style: const TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(width: 4),
                      Text('${minT[i].toStringAsFixed(0)}°',
                        style: const TextStyle(fontFamily: 'PlusJakartaSans',
                            fontSize: 14, fontWeight: FontWeight.w300, color: AppTheme.textSecondary)),
                    ]),
                  ),
                )),
              ]),
            ),

          const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }
}

class _WStat extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _WStat({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, size: 20, color: AppTheme.primary),
    const SizedBox(height: 6),
    Text(label, style: const TextStyle(fontFamily: 'PlusJakartaSans',
        fontSize: 9, fontWeight: FontWeight.w600, color: AppTheme.textSecondary, letterSpacing: 0.5)),
    const SizedBox(height: 2),
    Text(value, style: const TextStyle(fontFamily: 'PlusJakartaSans',
        fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
  ]);
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
    Container(width: 0.5, height: 40, color: AppTheme.outline);
}
