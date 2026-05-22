import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'place_detail_provider.dart';

class PlaceDetailScreen extends StatefulWidget {
  final int placeId;

  const PlaceDetailScreen({super.key, required this.placeId});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<PlaceDetailProvider>().fetch(widget.placeId);
    });
  }

  Future<void> _openInMaps(double lat, double lng) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );

    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);

    if (!ok) {
      await launchUrl(url, mode: LaunchMode.platformDefault);
    }
  }

  Future<void> _markVisited(BuildContext context) async {
    final p = context.read<PlaceDetailProvider>();

    await p.markVisited(widget.placeId);

    final msg = p.visitedMessage ?? 'İşlem tamamlandı';

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

    if (p.isVisited && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      body: SafeArea(
        child: Consumer<PlaceDetailProvider>(
          builder: (context, p, _) {
            if (p.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (p.error != null) {
              return _ErrorState(
                message: p.error!,
                onRetry: () => p.fetch(widget.placeId),
              );
            }

            final place = p.place;

            if (place == null) {
              return const _EmptyState(
                icon: Icons.place_outlined,
                title: 'Veri yok',
                subtitle: 'Bu mekan için detay verisi bulunamadı.',
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TopBar(
                    title: 'Mekan Detayı',
                    onBack: () => Navigator.pop(context),
                  ),

                  const SizedBox(height: 18),

                  _HeroPlaceCard(
                    name: place.name,
                    cityName: place.cityName,
                    category: place.category,
                    isVisited: p.isVisited,
                    hasLocation: place.hasLocation,
                    distanceWidget: _DistanceInfo(provider: p),
                  ),

                  const SizedBox(height: 18),

                  _VisitedCard(
                    isVisited: p.isVisited,
                    isVisiting: p.isVisiting,
                    onTap: () => _markVisited(context),
                  ),

                  const SizedBox(height: 18),

                  if (place.hasLocation) ...[
                    _MapCard(
                      name: place.name,
                      latitude: place.latitude!,
                      longitude: place.longitude!,
                      onOpenMaps: () =>
                          _openInMaps(place.latitude!, place.longitude!),
                    ),
                    const SizedBox(height: 18),
                  ] else ...[
                    const _SmallInfoCard(
                      icon: Icons.location_off_outlined,
                      text: 'Bu mekan için konum bilgisi bulunmuyor.',
                    ),
                    const SizedBox(height: 18),
                  ],

                  _DescriptionCard(description: place.shortDescription),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _TopBar({required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleButton(icon: Icons.arrow_back_rounded, onTap: onBack),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF102A43),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroPlaceCard extends StatelessWidget {
  final String name;
  final String cityName;
  final String category;
  final bool isVisited;
  final bool hasLocation;
  final Widget distanceWidget;

  const _HeroPlaceCard({
    required this.name,
    required this.cityName,
    required this.category,
    required this.isVisited,
    required this.hasLocation,
    required this.distanceWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isVisited
              ? const [Color(0xFF43AA8B), Color(0xFF00A896)]
              : const [Color(0xFF00A896), Color(0xFF05668D)],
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
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  isVisited
                      ? Icons.verified_rounded
                      : Icons.travel_explore_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const Spacer(),
              if (isVisited)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Gezildi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 31,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              height: 1.05,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroChip(icon: Icons.location_city_rounded, text: cityName),
              _HeroChip(icon: Icons.category_outlined, text: category),
              _HeroChip(
                icon: hasLocation
                    ? Icons.location_on_rounded
                    : Icons.location_off_outlined,
                text: hasLocation ? 'Konum var' : 'Konum yok',
              ),
            ],
          ),

          const SizedBox(height: 16),

          distanceWidget,
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 15),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DistanceInfo extends StatelessWidget {
  final PlaceDetailProvider provider;

  const _DistanceInfo({required this.provider});

  @override
  Widget build(BuildContext context) {
    final p = provider;
    final place = p.place;

    if (place == null || !place.hasLocation) {
      return const SizedBox.shrink();
    }

    if (p.isLocLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Mesafe hesaplanıyor...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    if (p.distanceText == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(Icons.my_location_outlined, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Mesafe için konum izni vermen gerekiyor.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          const Icon(Icons.route_rounded, color: Colors.white, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '${p.distanceText} • yürüyüş ~${p.etaWalkText} • araç ~${p.etaDriveText}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitedCard extends StatelessWidget {
  final bool isVisited;
  final bool isVisiting;
  final VoidCallback onTap;

  const _VisitedCard({
    required this.isVisited,
    required this.isVisiting,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isVisited
                      ? const Color(0xFF00A896).withOpacity(0.13)
                      : const Color(0xFFF4A261).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Icon(
                  isVisited ? Icons.check_circle_rounded : Icons.flag_rounded,
                  color: isVisited
                      ? const Color(0xFF00A896)
                      : const Color(0xFFF4A261),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVisited ? 'Bu mekan gezildi' : 'Burayı gezdin mi?',
                      style: const TextStyle(
                        color: Color(0xFF102A43),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isVisited
                          ? 'Şehir ilerleme oranına eklendi.'
                          : 'Gezdiysen işaretle, şehir ilerlemen güncellensin.',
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

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: (isVisiting || isVisited) ? null : onTap,
              icon: Icon(isVisited ? Icons.check_rounded : Icons.flag_rounded),
              label: Text(isVisited ? 'Gezildi' : 'Gezdim'),
            ),
          ),

          if (isVisiting) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}

class _MapCard extends StatelessWidget {
  final String name;
  final double latitude;
  final double longitude;
  final VoidCallback onOpenMaps;

  const _MapCard({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.onOpenMaps,
  });

  @override
  Widget build(BuildContext context) {
    final position = LatLng(latitude, longitude);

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
                    'Konum',
                    style: TextStyle(
                      color: Color(0xFF102A43),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onOpenMaps,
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
                          Icons.open_in_new_rounded,
                          color: Color(0xFF00A896),
                          size: 16,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Haritada Aç',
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
                initialCameraPosition: CameraPosition(
                  target: position,
                  zoom: 14,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('place'),
                    position: position,
                    infoWindow: InfoWindow(title: name),
                  ),
                },
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  final String description;

  const _DescriptionCard({required this.description});

  @override
  Widget build(BuildContext context) {
    final text = description.trim().isEmpty
        ? 'Açıklama bulunmuyor.'
        : description.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notes_rounded, color: Color(0xFF00A896)),
              SizedBox(width: 8),
              Text(
                'Açıklama',
                style: TextStyle(
                  color: Color(0xFF102A43),
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF627D98),
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallInfoCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SmallInfoCard({required this.icon, required this.text});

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
          Icon(icon, color: const Color(0xFF00A896)),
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

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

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
        child: const Icon(
          Icons.arrow_back_rounded,
          color: Color(0xFF102A43),
          size: 22,
        ),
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
                'Mekan detayı yüklenemedi',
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
