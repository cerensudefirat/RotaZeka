import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rotazeka/core/http/api_client.dart';
import 'package:rotazeka/core/location/location_service.dart';
import 'package:rotazeka/features/ai/ui/ai_recommend_screen.dart';
import 'package:rotazeka/features/cities/place_detail/ui/place_detail_provider.dart';
import 'package:rotazeka/features/cities/place_detail/ui/place_detail_screen.dart';

import '../data/cities_api.dart';
import 'city_detail_provider.dart';

class CityDetailScreen extends StatelessWidget {
  final int cityId;
  final bool openAiOnLoad;

  const CityDetailScreen({
    super.key,
    required this.cityId,
    this.openAiOnLoad = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) =>
          CityDetailProvider(api: CitiesApi(client: ctx.read<ApiClient>()))
            ..load(cityId),
      child: _CityDetailView(openAiOnLoad: openAiOnLoad),
    );
  }
}

class _CityDetailView extends StatefulWidget {
  final bool openAiOnLoad;

  const _CityDetailView({required this.openAiOnLoad});

  @override
  State<_CityDetailView> createState() => _CityDetailViewState();
}

class _CityDetailViewState extends State<_CityDetailView> {
  GoogleMapController? _mapController;
  bool _autoAiOpened = false;

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;

    for (final latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }

    return LatLngBounds(
      southwest: LatLng(x0!, y0!),
      northeast: LatLng(x1!, y1!),
    );
  }

  Future<void> _openPlace(
    BuildContext context, {
    required int placeId,
    required int cityId,
  }) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (routeContext) => ChangeNotifierProvider(
          create: (_) =>
              PlaceDetailProvider(client: routeContext.read<ApiClient>()),
          child: PlaceDetailScreen(placeId: placeId),
        ),
      ),
    );

    if (changed == true && context.mounted) {
      await context.read<CityDetailProvider>().load(cityId);
    }
  }

  Future<void> _goToMyLocation() async {
    final pos = await LocationService.getCurrentPosition();

    if (pos == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konum izni verilmedi veya konum servisleri kapalı.'),
        ),
      );
      return;
    }

    await _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(pos.latitude, pos.longitude), 15),
    );
  }

  Future<void> _openAiForCity(BuildContext context, int cityId) async {
    final p = context.read<CityDetailProvider>();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AiRecommendScreen(cityId: cityId)),
    );

    if (result is List<int>) {
      p.setHighlightedPlaceIds(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CityDetailProvider>();

    if (widget.openAiOnLoad &&
        !_autoAiOpened &&
        !p.isLoading &&
        p.data != null) {
      _autoAiOpened = true;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await _openAiForCity(context, p.data!.id);
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      floatingActionButton: p.data == null
          ? null
          : FloatingActionButton(
              backgroundColor: const Color(0xFF00A896),
              foregroundColor: Colors.white,
              elevation: 0,
              onPressed: _goToMyLocation,
              child: const Icon(Icons.my_location_rounded),
            ),
      body: SafeArea(
        child: Builder(
          builder: (_) {
            if (p.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (p.error != null) {
              return _ErrorState(
                message: p.error!,
                onRetry: () {
                  final data = p.data;
                  if (data != null) {
                    p.load(data.id);
                  } else {
                    Navigator.pop(context);
                  }
                },
              );
            }

            final d = p.data;

            if (d == null) {
              return const _EmptyState(
                icon: Icons.location_off_outlined,
                title: 'Veri yok',
                subtitle: 'Bu şehir için detay verisi bulunamadı.',
              );
            }

            final placesForMap = [
              ...d.top5,
              ...d.top20,
            ].where((x) => x.latitude != null && x.longitude != null).toList();

            final markers = placesForMap.map((pl) {
              final highlighted = p.isHighlighted(pl.id);

              return Marker(
                markerId: MarkerId(pl.id.toString()),
                position: LatLng(pl.latitude!, pl.longitude!),
                infoWindow: InfoWindow(title: pl.name),
                icon: highlighted
                    ? BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueAzure,
                      )
                    : BitmapDescriptor.defaultMarker,
              );
            }).toSet();

            final initialCamera = placesForMap.isNotEmpty
                ? CameraPosition(
                    target: LatLng(
                      placesForMap.first.latitude!,
                      placesForMap.first.longitude!,
                    ),
                    zoom: 12,
                  )
                : const CameraPosition(target: LatLng(0, 0), zoom: 1);

            return RefreshIndicator(
              onRefresh: () => p.load(d.id),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
                children: [
                  _buildTopBar(d.name),

                  const SizedBox(height: 18),

                  _HeroCityHeader(
                    cityName: d.name,
                    plateCode: d.plateCodePretty,
                    totalPlaceCount: d.totalPlaceCount,
                    highlightedCount: p.highlightedPlaceIds.length,
                    onAiTap: () => _openAiForCity(context, d.id),
                  ),

                  const SizedBox(height: 18),

                  _ProgressCard(
                    percent: d.visitedPercent,
                    visited: d.visitedCount,
                    total: d.totalPlaceCount,
                  ),

                  const SizedBox(height: 18),

                  _MapCard(
                    placesForMap: placesForMap,
                    markers: markers,
                    initialCamera: initialCamera,
                    onMapCreated: (controller) async {
                      _mapController = controller;

                      if (placesForMap.length <= 1) return;

                      final points = placesForMap
                          .map((p) => LatLng(p.latitude!, p.longitude!))
                          .toList();

                      final bounds = _boundsFromLatLngList(points);

                      await Future.delayed(const Duration(milliseconds: 300));

                      await controller.animateCamera(
                        CameraUpdate.newLatLngBounds(bounds, 60),
                      );
                    },
                    onLocationTap: _goToMyLocation,
                  ),

                  const SizedBox(height: 24),

                  _SectionHeader(
                    title: 'Top 5',
                    subtitle: 'Şehirde mutlaka görmen gereken yerler',
                    icon: Icons.star_rounded,
                    color: const Color(0xFFF4A261),
                  ),

                  const SizedBox(height: 12),

                  if (d.top5.isEmpty)
                    const _SmallInfoCard(
                      text: 'Top 5 listesi henüz bulunmuyor.',
                    )
                  else
                    SizedBox(
                      height: 156,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: d.top5.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final item = d.top5[i];

                          return _TopPlaceCard(
                            index: i,
                            name: item.name,
                            description: item.shortDescription,
                            highlighted: p.isHighlighted(item.id),
                            onTap: () => _openPlace(
                              context,
                              placeId: item.id,
                              cityId: d.id,
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),

                  _SectionHeader(
                    title: 'Top 20',
                    subtitle: 'Popüler keşif noktaları',
                    icon: Icons.travel_explore_rounded,
                    color: const Color(0xFF00A896),
                  ),

                  const SizedBox(height: 12),

                  if (d.top20.isEmpty)
                    const _SmallInfoCard(
                      text: 'Top 20 listesi henüz bulunmuyor.',
                    )
                  else
                    ...d.top20.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PlaceListCard(
                          name: item.name,
                          description: item.shortDescription,
                          highlighted: p.isHighlighted(item.id),
                          icon: Icons.place_rounded,
                          onTap: () => _openPlace(
                            context,
                            placeId: item.id,
                            cityId: d.id,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  _SectionHeader(
                    title: 'Diğerleri',
                    subtitle: 'Daha fazla keşif noktası',
                    icon: Icons.more_horiz_rounded,
                    color: const Color(0xFF05668D),
                  ),

                  const SizedBox(height: 12),

                  if (d.others.isEmpty)
                    const _SmallInfoCard(
                      text: 'Diğer mekanlar listesi henüz bulunmuyor.',
                    )
                  else
                    ...d.others.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PlaceListCard(
                          name: item.name,
                          description: item.shortDescription,
                          highlighted: p.isHighlighted(item.id),
                          icon: Icons.location_on_outlined,
                          onTap: () => _openPlace(
                            context,
                            placeId: item.id,
                            cityId: d.id,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(String cityName) {
    return Row(
      children: [
        _CircleButton(
          icon: Icons.arrow_back_rounded,
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            cityName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF102A43),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 12),
        _CircleButton(
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFFF4A261),
          onTap: () {
            final data = context.read<CityDetailProvider>().data;
            if (data != null) {
              _openAiForCity(context, data.id);
            }
          },
        ),
      ],
    );
  }
}

class _HeroCityHeader extends StatelessWidget {
  final String cityName;
  final String plateCode;
  final int totalPlaceCount;
  final int highlightedCount;
  final VoidCallback onAiTap;

  const _HeroCityHeader({
    required this.cityName,
    required this.plateCode,
    required this.totalPlaceCount,
    required this.highlightedCount,
    required this.onAiTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00A896), Color(0xFF05668D)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00A896).withOpacity(0.26),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.explore_rounded, color: Colors.white, size: 34),
          const SizedBox(height: 16),
          Text(
            cityName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.9,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Plaka $plateCode • $totalPlaceCount keşif noktası',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _HeroInfoChip(
                  icon: Icons.location_city_rounded,
                  text: '$totalPlaceCount mekan',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroInfoChip(
                  icon: Icons.auto_awesome_rounded,
                  text: highlightedCount > 0
                      ? '$highlightedCount AI önerisi'
                      : 'AI hazır',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAiTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF05668D),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text(
                'Bu şehir için AI rota önerisi al',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroInfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroInfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final double percent;
  final int visited;
  final int total;

  const _ProgressCard({
    required this.percent,
    required this.visited,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final value = (percent / 100).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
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
          SizedBox(
            width: 106,
            height: 106,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 11,
                    backgroundColor: const Color(0xFFE0F2F1),
                    color: const Color(0xFF00A896),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '%${percent.toStringAsFixed(1)}',
                      style: const TextStyle(
                        color: Color(0xFF102A43),
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$visited / $total',
                      style: const TextStyle(
                        color: Color(0xFF627D98),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gezilme Oranı',
                  style: TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Ziyaret ettiğin yerler üzerinden şehir ilerlemen hesaplanır.',
                  style: TextStyle(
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

class _MapCard extends StatelessWidget {
  final List placesForMap;
  final Set<Marker> markers;
  final CameraPosition initialCamera;
  final Future<void> Function(GoogleMapController controller) onMapCreated;
  final VoidCallback onLocationTap;

  const _MapCard({
    required this.placesForMap,
    required this.markers,
    required this.initialCamera,
    required this.onMapCreated,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    if (placesForMap.isEmpty) {
      return const _SmallInfoCard(
        text:
            'Harita için koordinat bulunamadı. Latitude/longitude verisi yok.',
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE0F2F1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF102A43).withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
            child: Row(
              children: [
                const Icon(Icons.map_rounded, color: Color(0xFF00A896)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Harita',
                    style: TextStyle(
                      color: Color(0xFF102A43),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onLocationTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A896).withOpacity(0.11),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.my_location_rounded,
                          color: Color(0xFF00A896),
                          size: 16,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Konumum',
                          style: TextStyle(
                            color: Color(0xFF00A896),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
            child: SizedBox(
              height: 250,
              child: GoogleMap(
                initialCameraPosition: initialCamera,
                markers: markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                onMapCreated: onMapCreated,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.13),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF102A43),
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF627D98),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopPlaceCard extends StatelessWidget {
  final int index;
  final String name;
  final String description;
  final bool highlighted;
  final VoidCallback onTap;

  const _TopPlaceCard({
    required this.index,
    required this.name,
    required this.description,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradients = [
      const [Color(0xFFF4A261), Color(0xFFE76F51)],
      const [Color(0xFF00A896), Color(0xFF05668D)],
      const [Color(0xFF43AA8B), Color(0xFF277DA1)],
      const [Color(0xFF4ECDC4), Color(0xFF1A535C)],
      const [Color(0xFF90BE6D), Color(0xFF43AA8B)],
    ];

    final selectedGradient = gradients[index % gradients.length];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: 238,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selectedGradient,
          ),
          boxShadow: [
            BoxShadow(
              color: selectedGradient.first.withOpacity(0.24),
              blurRadius: 22,
              offset: const Offset(0, 13),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (highlighted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceListCard extends StatelessWidget {
  final String name;
  final String description;
  final bool highlighted;
  final IconData icon;
  final VoidCallback onTap;

  const _PlaceListCard({
    required this.name,
    required this.description,
    required this.highlighted,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: highlighted
                ? const Color(0xFF00A896)
                : const Color(0xFFE0F2F1),
            width: highlighted ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF102A43).withOpacity(0.055),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: highlighted
                    ? const Color(0xFF00A896).withOpacity(0.13)
                    : const Color(0xFFF5FAFA),
                borderRadius: BorderRadius.circular(19),
              ),
              child: Icon(
                highlighted ? Icons.auto_awesome_rounded : icon,
                color: highlighted
                    ? const Color(0xFF00A896)
                    : const Color(0xFF627D98),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF102A43),
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (highlighted)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00A896).withOpacity(0.11),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'AI',
                            style: TextStyle(
                              color: Color(0xFF00A896),
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF627D98),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.28,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF00A896)),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.color = const Color(0xFF102A43),
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE0F2F1)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF102A43).withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

class _SmallInfoCard extends StatelessWidget {
  final String text;

  const _SmallInfoCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0F2F1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFF00A896)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF627D98),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFE0F2F1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: Color(0xFFE76F51),
                size: 44,
              ),
              const SizedBox(height: 14),
              const Text(
                'Şehir detayı yüklenemedi',
                style: TextStyle(
                  color: Color(0xFF102A43),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF627D98),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Tekrar Dene'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFE0F2F1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: const Color(0xFF00A896), size: 46),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF102A43),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF627D98),
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
