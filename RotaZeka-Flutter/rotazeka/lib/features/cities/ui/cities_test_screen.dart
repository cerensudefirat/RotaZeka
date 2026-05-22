import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:rotazeka/core/http/api_client.dart';
import '../data/cities_api.dart';
import '../data/city.dart';

class CitiesTestScreen extends StatefulWidget {
  const CitiesTestScreen({super.key});

  @override
  State<CitiesTestScreen> createState() => _CitiesTestScreenState();
}

class _CitiesTestScreenState extends State<CitiesTestScreen> {
  late Future<List<City>> _futureCities;

  @override
  void initState() {
    super.initState();

    final api = CitiesApi(client: context.read<ApiClient>());

    _futureCities = api.fetchCities();
  }

  Future<void> _refresh() async {
    final api = CitiesApi(client: context.read<ApiClient>());

    setState(() {
      _futureCities = api.fetchCities();
    });

    await _futureCities;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      appBar: AppBar(
        title: const Text('Cities Test'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<City>>(
          future: _futureCities,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _StatusCard(
                    icon: Icons.cloud_off_rounded,
                    iconColor: Color(0xFFE76F51),
                    title: 'Şehirler yüklenemedi',
                    subtitle: snapshot.error.toString(),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Tekrar Dene'),
                  ),
                ],
              );
            }

            final cities = snapshot.data ?? [];
            final firstThree = cities.take(3).toList();

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _StatusCard(
                  icon: Icons.check_circle_rounded,
                  iconColor: Color(0xFF00A896),
                  title: 'API bağlantısı başarılı',
                  subtitle: '${cities.length} şehir başarıyla getirildi.',
                ),

                const SizedBox(height: 18),

                const Text(
                  'İlk 3 şehir',
                  style: TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 12),

                if (firstThree.isEmpty)
                  const _StatusCard(
                    icon: Icons.location_off_outlined,
                    iconColor: Color(0xFF627D98),
                    title: 'Şehir bulunamadı',
                    subtitle: 'API çalıştı ama şehir listesi boş döndü.',
                  )
                else
                  ...firstThree.asMap().entries.map((entry) {
                    final index = entry.key;
                    final city = entry.value;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CityTestCard(
                        index: index + 1,
                        name: city.name,
                        plateCode: city.plateCodePretty,
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _StatusCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE0F2F1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF102A43).withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF627D98),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CityTestCard extends StatelessWidget {
  final int index;
  final String name;
  final String plateCode;

  const _CityTestCard({
    required this.index,
    required this.name,
    required this.plateCode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0F2F1)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00A896), Color(0xFF05668D)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '$index',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Plaka: $plateCode',
                  style: const TextStyle(
                    color: Color(0xFF627D98),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
