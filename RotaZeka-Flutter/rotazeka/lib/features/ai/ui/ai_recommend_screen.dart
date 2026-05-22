import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rotazeka/core/http/api_client.dart';
import 'package:rotazeka/features/cities/place_detail/ui/place_detail_provider.dart';
import 'package:rotazeka/features/cities/place_detail/ui/place_detail_screen.dart';
import 'package:rotazeka/features/cities/ui/city_detail_screen.dart';

import 'ai_provider.dart';

class AiRecommendScreen extends StatefulWidget {
  final int? cityId;
  const AiRecommendScreen({super.key, this.cityId});

  @override
  State<AiRecommendScreen> createState() => _AiRecommendScreenState();
}

class _AiRecommendScreenState extends State<AiRecommendScreen> {
  final _text = TextEditingController();

  bool _nearbyMode = false;

  @override
  void initState() {
    super.initState();
    _nearbyMode = false;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _showNeedCityDetailMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Haritada göstermek ve “yakınımdan” öneri almak için bir şehir seçip Şehir Detayı ekranından AI öneriyi açmalısın.',
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final p = context.read<AiProvider>();
    final text = _text.text.trim();
    if (text.isEmpty) return;

    if (_nearbyMode) {
      if (widget.cityId == null) {
        _showNeedCityDetailMessage();
        return;
      }
      await p.recommendNearby(
        text: text,
        originCityId: widget.cityId!,
        limit: 8,
      );
      return;
    }

    await p.recommend(text: text, cityId: widget.cityId, limit: 8);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AiProvider>();
    final hasCity = widget.cityId != null;
    final showNearbyToggle = hasCity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Rota Önerisi'),
        actions: [
          if (!hasCity)
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'Harita için şehir seç',
              onPressed: _showNeedCityDetailMessage,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (showNearbyToggle) ...[
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Bu şehir içinde'),
                    icon: Icon(Icons.location_on),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Yakınımdan'),
                    icon: Icon(Icons.near_me),
                  ),
                ],
                selected: {_nearbyMode},
                onSelectionChanged: (s) {
                  setState(() => _nearbyMode = s.first);
                  context.read<AiProvider>().clear();
                },
              ),
              const SizedBox(height: 12),
            ],

            TextField(
              controller: _text,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Ne istiyorsun?',
                hintText: 'Örn: sıcak, açık hava, 2 saatlik rota…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: p.isLoading ? null : _submit,
                child: p.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_nearbyMode ? 'Yakınımdan Öner' : 'Öneri Al'),
              ),
            ),
            const SizedBox(height: 12),

            if (p.error != null) ...[
              Text('❌ ${p.error}', style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
            ],

            if (p.nearby != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Önerilen şehir: ${p.nearby!.destinationCity.name} • ${p.nearby!.destinationCity.distanceKm.toStringAsFixed(1)} km',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.nearby!.reason,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Şehre Git'),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CityDetailScreen(
                                  cityId: p.nearby!.destinationCity.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (p.data != null) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (!hasCity) {
                          _showNeedCityDetailMessage();
                          return;
                        }
                        final ids = p.data!.places.map((e) => e.id).toList();
                        Navigator.pop(context, ids);
                      },
                      icon: const Icon(Icons.map),
                      label: const Text('Haritada Göster'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          context.read<AiProvider>().sortPlacesByNearest(),
                      icon: const Icon(Icons.route),
                      label: const Text('Rota Sırala'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Text(
                p.data!.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(p.data!.reason),
              const SizedBox(height: 12),

              ...p.data!.places.map((item) {
                return Card(
                  child: ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                      '${item.category} • ${item.shortDescription}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (routeContext) => ChangeNotifierProvider(
                            create: (_) => PlaceDetailProvider(
                              client: routeContext.read<ApiClient>(),
                            ),
                            child: PlaceDetailScreen(placeId: item.id),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            ] else ...[
              const SizedBox(height: 24),
              const Center(child: Text('Bir istek yazıp butona bas.')),
            ],
          ],
        ),
      ),
    );
  }
}
