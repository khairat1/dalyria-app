import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dalyria_chip.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import '../places/category_icons.dart';
import '../places/data/catalog.dart';
import '../places/data/discover_filters.dart';
import '../places/data/models.dart';
import '../places/data/places_repository.dart';
import '../places/widgets/place_card.dart';

/// Home tab: welcome card with a search bar, categories, popular areas and
/// a few featured places. Tapping one opens Discover already filtered.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Catalog> _future;

  @override
  void initState() {
    super.initState();
    _future = placesRepository.catalog();
  }

  void _retry() {
    placesRepository.refresh();
    setState(() {
      _future = placesRepository.catalog();
    });
  }

  void _openDiscover({int? areaId, int? categoryId}) {
    discoverFilters.areaId.value = areaId;
    discoverFilters.categoryId.value = categoryId;
    context.go(AppRoutes.discover);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _WelcomeCard(onSearch: () => _openDiscover()),
            const SizedBox(height: 20),
            FutureBuilder<Catalog>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return LoadErrorView(
                    onRetry: _retry,
                    details: '${snapshot.error}',
                  );
                }
                final catalog = snapshot.requireData;
                final popular = catalog.popularAreas;
                final featured = catalog.places.take(4).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _title(l10n.browseByCategory),
                    _CategoryGrid(
                      categories: catalog.categories,
                      onTap: (c) => _openDiscover(categoryId: c.id),
                    ),
                    if (popular.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _title(l10n.popularAreas),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in popular)
                            DalyriaChip(
                              icon: Icons.place_outlined,
                              label: pickText(context, a.nameAr, a.nameEn),
                              onTap: () => _openDiscover(areaId: a.id),
                            ),
                        ],
                      ),
                    ],
                    if (featured.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _title(l10n.featuredPlaces),
                      for (final p in featured)
                        PlaceCard(place: p, horizontalPadding: 0),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
      );
}

/// Wine card at the top: where you are, a line of welcome, a search bar.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.wineLight, AppTheme.wineDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place, size: 16, color: AppTheme.sand),
              const SizedBox(width: 4),
              Text(
                l10n.currentLocation,
                style: const TextStyle(fontSize: 12, color: AppTheme.sandTint),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.cityDamascus,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.homeTagline,
            style: const TextStyle(fontSize: 15, color: AppTheme.sandTint),
          ),
          const SizedBox(height: 18),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onSearch,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppTheme.wine),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.searchPlacesHint,
                        style: const TextStyle(color: AppTheme.softText),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Four categories per row, each with its icon.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.onTap});

  final List<PlaceCategory> categories;
  final ValueChanged<PlaceCategory> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.82,
      children: [
        for (final c in categories)
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppTheme.line),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onTap(c),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppTheme.sandTint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        categoryIcon(c.nameEn),
                        color: AppTheme.wine,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      pickText(context, c.nameAr, c.nameEn),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.charcoal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
