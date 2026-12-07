import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import '../places/data/catalog.dart';
import '../places/data/discover_filters.dart';
import '../places/data/models.dart';
import '../places/data/places_repository.dart';
import '../places/widgets/area_picker_sheet.dart';
import '../places/widgets/category_glyph.dart';
import '../places/widgets/place_card.dart';
import 'widgets/ad_banner.dart';

/// Home tab, as in the V4 design: pin and area at the top, search bar,
/// category icons, then "picked for you".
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
    _load();
  }

  void _load() {
    _future = placesRepository.catalog();
  }

  void _retry() {
    placesRepository.refresh();
    setState(_load);
  }

  void _openDiscover({int? categoryId}) {
    discoverFilters.categoryId.value = categoryId;
    context.go(AppRoutes.discover);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Catalog>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return LoadErrorView(onRetry: _retry, details: '${snapshot.error}');
            }
            final catalog = snapshot.requireData;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _Header(catalog: catalog),
                const SizedBox(height: 16),
                _SearchBar(
                  hint: l10n.searchPlacesHint,
                  onTap: () => _openDiscover(),
                ),
                const SizedBox(height: 18),
                AdBanner(
                  onCategory: (iconName) {
                    int? id;
                    for (final c in catalog.categories) {
                      if (c.icon == iconName) id = c.id;
                    }
                    _openDiscover(categoryId: id);
                  },
                ),
                const SizedBox(height: 18),
                _CategoryRow(
                  categories: catalog.categories,
                  onTap: (c) => _openDiscover(categoryId: c.id),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.featuredPlaces,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoal,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openDiscover(),
                      child: Text(
                        l10n.seeAll,
                        style: const TextStyle(
                          color: AppTheme.wine,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _FeaturedRow(catalog: catalog),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Pin logo, "your current location" and the chosen area. Tap = area picker.
class _Header extends StatelessWidget {
  const _Header({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: discoverFilters.areaId,
      builder: (context, _) {
        final areaId = discoverFilters.areaId.value;
        final area = areaId == null ? null : catalog.areaById(areaId);
        final city = l10n.cityDamascus;
        final label = area == null
            ? city
            : '${pickText(context, area.nameAr, area.nameEn)}${isArabic(context) ? '،' : ','} $city';
        return Row(
          children: [
            SvgPicture.asset('assets/branding/dalyria_pin.svg', height: 46),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => showAreaPicker(context, catalog),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.currentLocation,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.softText,
                      ),
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.charcoal,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppTheme.wine,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(color: AppTheme.softText, fontSize: 15),
                ),
              ),
              const Icon(Icons.search, color: AppTheme.teal),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of category tiles (icon in a white box, name below). Scrolls sideways.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.categories, required this.onTap});

  final List<PlaceCategory> categories;
  final ValueChanged<PlaceCategory> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final c = categories[i];
          return SizedBox(
            width: 76,
            child: Column(
              children: [
                Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: const BorderSide(color: AppTheme.line),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => onTap(c),
                    child: SizedBox(
                      width: 76,
                      height: 76,
                      child: Center(
                        child: CategoryGlyph(
                          icon: c.icon,
                          nameEn: c.nameEn,
                          size: 38,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pickText(context, c.nameAr, c.nameEn),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.charcoal,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Horizontal list of featured places (follows the chosen area).
class _FeaturedRow extends StatelessWidget {
  const _FeaturedRow({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: discoverFilters.areaId,
      builder: (context, _) {
        final areaId = discoverFilters.areaId.value;
        final ids = areaId == null ? null : catalog.areaIdsFor(areaId);
        final places = catalog.places
            .where((p) => ids == null || ids.contains(p.areaId))
            .take(8)
            .toList();
        if (places.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                l10n.noPlacesFound,
                style: const TextStyle(color: AppTheme.softText),
              ),
            ),
          );
        }
        return SizedBox(
          height: 236,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: places.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, i) => FeaturedPlaceCard(place: places[i]),
          ),
        );
      },
    );
  }
}
