import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/me_models.dart';
import 'profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<ProfileProvider>().load();
    });
  }

  Future<void> _refresh() async {
    await context.read<ProfileProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfileProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: Builder(
            builder: (_) {
              if (p.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (p.error != null) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 120),
                    _ErrorState(message: p.error!, onRetry: _refresh),
                  ],
                );
              }

              if (p.me == null) {
                return ListView(
                  physics: AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(24),
                  children: [
                    SizedBox(height: 120),
                    _EmptyState(
                      icon: Icons.person_off_outlined,
                      title: 'Profil bulunamadı',
                      subtitle: 'Kullanıcı profil bilgileri getirilemedi.',
                    ),
                  ],
                );
              }

              return _buildContent(context, p.me!);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MeResponse me) {
    final firstName = (me.firstName ?? '').trim();
    final lastName = (me.lastName ?? '').trim();

    final fullName = '$firstName $lastName'.trim();
    final displayName = fullName.isEmpty ? 'RotaZeka Kullanıcısı' : fullName;

    final visitedCityCount = me.visitedCities.length;
    final totalVisitedPlaces = me.visitedCities.fold<int>(
      0,
      (sum, city) => sum + city.visitedPlaceCount,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
      children: [
        _TopBar(onBack: () => Navigator.pop(context)),

        const SizedBox(height: 18),

        _ProfileHeroCard(displayName: displayName, email: me.email),

        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.location_city_rounded,
                title: '$visitedCityCount',
                subtitle: 'Gezilen şehir',
                color: const Color(0xFF00A896),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.place_rounded,
                title: '$totalVisitedPlaces',
                subtitle: 'Gezilen mekân',
                color: const Color(0xFFF4A261),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        const _SectionHeader(
          title: 'Gezdiğim Şehirler',
          subtitle: 'Şehir bazlı keşif ilerlemen',
          icon: Icons.travel_explore_rounded,
        ),

        const SizedBox(height: 12),

        if (me.visitedCities.isEmpty)
          const _EmptyVisitedCard()
        else
          ...me.visitedCities.asMap().entries.map((entry) {
            final index = entry.key;
            final city = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _VisitedCityCard(
                index: index,
                cityName: city.cityName,
                visitedPlaceCount: city.visitedPlaceCount,
                onTap: () {
                  // İstersen sonra buraya CityDetailScreen yönlendirmesi ekleriz.
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (_) => CityDetailScreen(cityId: city.cityId),
                  //   ),
                  // );
                },
              ),
            );
          }),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleButton(icon: Icons.arrow_back_rounded, onTap: onBack),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Profil',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  final String displayName;
  final String email;

  const _ProfileHeroCard({required this.displayName, required this.email});

  String _initials(String name) {
    final parts = name
        .trim()
        .split(' ')
        .where((x) => x.trim().isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'RZ';

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _initials(displayName);

    return Container(
      width: double.infinity,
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
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 5),
                    Text(
                      'Aktif hesap',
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
            'Merhaba, $displayName 👋',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.7,
              height: 1.1,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.email_outlined, color: Colors.white70, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: const Row(
              children: [
                Icon(Icons.map_rounded, color: Colors.white, size: 22),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Gezdiğin şehirleri ve mekanları profilinde takip edebilirsin.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE0F2F1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF102A43).withOpacity(0.055),
            blurRadius: 22,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 23),
          ),

          const SizedBox(height: 14),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF102A43),
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF627D98),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.2,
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

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFF00A896).withOpacity(0.12),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Icon(icon, color: const Color(0xFF00A896)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Gezdiğim Şehirler',
                style: TextStyle(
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

class _VisitedCityCard extends StatelessWidget {
  final int index;
  final String cityName;
  final int visitedPlaceCount;
  final VoidCallback onTap;

  const _VisitedCityCard({
    required this.index,
    required this.cityName,
    required this.visitedPlaceCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradients = [
      const [Color(0xFF00A896), Color(0xFF05668D)],
      const [Color(0xFFF4A261), Color(0xFFE76F51)],
      const [Color(0xFF43AA8B), Color(0xFF277DA1)],
      const [Color(0xFF4ECDC4), Color(0xFF1A535C)],
    ];

    final selectedGradient = gradients[index % gradients.length];

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE0F2F1)),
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
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: selectedGradient,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.location_city_rounded,
                color: Colors.white,
                size: 29,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cityName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF102A43),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        color: Color(0xFF627D98),
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$visitedPlaceCount mekân gezildi',
                        style: const TextStyle(
                          color: Color(0xFF627D98),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFF5FAFA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF00A896),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyVisitedCard extends StatelessWidget {
  const _EmptyVisitedCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE0F2F1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF102A43).withOpacity(0.055),
            blurRadius: 22,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: const Column(
        children: [
          Icon(Icons.explore_off_rounded, color: Color(0xFF00A896), size: 46),
          SizedBox(height: 14),
          Text(
            'Henüz gezdiğin şehir yok',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Bir mekan gezdiğinde şehir ilerlemen burada görünecek.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF627D98),
              fontSize: 14,
              height: 1.35,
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
        child: Icon(icon, color: const Color(0xFF102A43), size: 22),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE0F2F1)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: Color(0xFFE76F51),
            size: 44,
          ),
          const SizedBox(height: 14),
          const Text(
            'Profil yüklenemedi',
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE0F2F1)),
      ),
      child: Column(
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
    );
  }
}
