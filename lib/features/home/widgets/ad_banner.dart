import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/localized_text.dart';
import '../../../l10n/app_localizations.dart';

/// One sample ad. V1 has no `banners` table yet (planned for V1.1), so the
/// ads are written here. All names and offers are made up, for testing.
class _Ad {
  const _Ad({
    required this.brandAr,
    required this.brandEn,
    required this.headlineAr,
    required this.headlineEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.ctaAr,
    required this.ctaEn,
    required this.icon,
    required this.image,
    required this.categoryIcon,
    required this.colors,
  });

  final String brandAr;
  final String brandEn;
  final String headlineAr;
  final String headlineEn;
  final String bodyAr;
  final String bodyEn;
  final String ctaAr;
  final String ctaEn;
  final IconData icon;

  /// Picture shown behind the text (the gradient shows if it fails to load).
  final String image;

  /// Category icon name (e.g. 'sweets') the button opens in Discover.
  final String categoryIcon;
  final List<Color> colors;
}

const _ads = [
  _Ad(
    brandAr: 'برغر دمشق',
    brandEn: 'Damascus Burger',
    headlineAr: 'خصم ٢٥٪',
    headlineEn: '25% off',
    bodyAr: 'على كل وجبات البرغر',
    bodyEn: 'on all burger meals',
    ctaAr: 'استكشف',
    ctaEn: 'Explore',
    icon: Icons.lunch_dining,
    image: 'assets/images/banners/banner_burger.jpg',
    categoryIcon: 'fast_food',
    colors: [Color(0xFFF2A33C), Color(0xFF4A1F0E)],
  ),
  _Ad(
    brandAr: 'حلويات الشام',
    brandEn: 'Sham Sweets',
    headlineAr: 'جرّب الجديد',
    headlineEn: 'Try the new',
    bodyAr: 'بقلاوة وكنافة طازجة كل يوم',
    bodyEn: 'fresh baklava and knafeh daily',
    ctaAr: 'استكشف',
    ctaEn: 'Explore',
    icon: Icons.cake_outlined,
    image: 'assets/images/banners/banner_sweets.jpg',
    categoryIcon: 'sweets',
    colors: [Color(0xFF8E3050), Color(0xFF3A1020)],
  ),
  _Ad(
    brandAr: 'قهوة الصباح',
    brandEn: 'Morning Coffee',
    headlineAr: 'ابدأ يومك',
    headlineEn: 'Start your day',
    bodyAr: 'أفضل المقاهي في دمشق',
    bodyEn: 'the best cafés in Damascus',
    ctaAr: 'استكشف',
    ctaEn: 'Explore',
    icon: Icons.coffee_outlined,
    image: 'assets/images/banners/banner_cafes.jpg',
    categoryIcon: 'cafes',
    colors: [Color(0xFF3F9A94), Color(0xFF14403D)],
  ),
];

/// The ad banner on Home (V4): ratio 2.2:1, rounded, changes every 5 seconds,
/// with an "Ad" tag and dots. The text is drawn by the app, not inside an
/// image, so it works in Arabic and English.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key, required this.onCategory});

  /// Called with the category icon name when the button is tapped.
  final ValueChanged<String> onCategory;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients) return;
      _controller.animateToPage(
        (_page + 1) % _ads.length,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 2.2,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: PageView.builder(
              controller: _controller,
              itemCount: _ads.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => _AdSlide(
                ad: _ads[i],
                onTap: () => widget.onCategory(_ads[i].categoryIcon),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _ads.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 26 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _page
                      ? const Color(0xFF2A1A1F)
                      : const Color(0xFFD9D2C9),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _AdSlide extends StatelessWidget {
  const _AdSlide({required this.ad, required this.onTap});

  final _Ad ad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerEnd,
          end: AlignmentDirectional.centerStart,
          colors: ad.colors,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              ad.image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          ),
          // Dark fade so the white text can be read on top of any picture.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    Colors.black.withValues(alpha: 0.72),
                    Colors.black.withValues(alpha: 0.30),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          pickText(context, ad.brandAr, ad.brandEn),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xE6FFFFFF),
                          ),
                        ),
                        Text(
                          pickText(context, ad.headlineAr, ad.headlineEn),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          pickText(context, ad.bodyAr, ad.bodyEn),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xE6FFFFFF),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Material(
                          color: Colors.white,
                          shape: const StadiumBorder(),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: onTap,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 7,
                              ),
                              child: Text(
                                pickText(context, ad.ctaAr, ad.ctaEn),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2A1A1F),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
          PositionedDirectional(
            top: 10,
            end: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                l10n.adTag,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
