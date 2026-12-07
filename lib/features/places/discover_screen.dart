import 'package:material_ui/material_ui.dart';

import '../../core/localized_text.dart';
import '../../core/search/normalize_search.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import 'data/catalog.dart';
import 'data/discover_filters.dart';
import 'data/models.dart';
import 'data/places_repository.dart';
import 'widgets/area_picker_sheet.dart';
import 'widgets/category_glyph.dart';
import 'widgets/place_card.dart';

/// Discover tab, as in the V4 design: title and area pill, search field,
/// then "What do you want to eat?" with the category cards. Choosing a
/// category (or searching) shows the list of places.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late Future<Catalog> _future;
  final _searchController = TextEditingController();
  String _query = '';

  /// True after tapping "All categories": show every place.
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _future = placesRepository.catalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _retry() {
    placesRepository.refresh();
    setState(() {
      _future = placesRepository.catalog();
    });
  }

  /// Back to the category cards.
  void _backToCategories() {
    _searchController.clear();
    setState(() {
      _query = '';
      _showAll = false;
    });
    discoverFilters.categoryId.value = null;
  }

  /// Places in the chosen area (a district includes its neighborhoods).
  List<Place> _inArea(Catalog catalog) {
    final areaId = discoverFilters.areaId.value;
    if (areaId == null) return catalog.places;
    final ids = catalog.areaIdsFor(areaId);
    return catalog.places.where((p) => ids.contains(p.areaId)).toList();
  }

  /// Applies search text, category and area to the list of places.
  List<Place> _filter(Catalog catalog) {
    final categoryId = discoverFilters.categoryId.value;
    return _inArea(catalog).where((p) {
      if (categoryId != null && p.categoryId != categoryId) return false;
      if (_query.isNotEmpty) {
        final area = catalog.areaById(p.areaId);
        final parent =
            area?.parentId == null ? null : catalog.areaById(area!.parentId!);
        final haystack = [
          p.searchText,
          area?.searchText ?? '',
          parent?.searchText ?? '',
          normalizeSearch(p.categoryNameAr),
          normalizeSearch(p.categoryNameEn),
        ].join(' ');
        if (!haystack.contains(_query)) return false;
      }
      return true;
    }).toList();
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
              return LoadErrorView(
                onRetry: _retry,
                details: '${snapshot.error}',
              );
            }
            final catalog = snapshot.requireData;
            return ListenableBuilder(
              listenable: Listenable.merge([
                discoverFilters.areaId,
                discoverFilters.categoryId,
              ]),
              builder: (context, _) {
                final categoryId = discoverFilters.categoryId.value;
                final showList =
                    categoryId != null || _showAll || _query.isNotEmpty;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TitleRow(catalog: catalog, title: l10n.navDiscover),
                    _SearchField(
                      controller: _searchController,
                      hint: l10n.searchPlacesHint,
                      onChanged: (value) =>
                          setState(() => _query = normalizeSearch(value)),
                    ),
                    Expanded(
                      child: showList
                          ? _PlacesList(
                              catalog: catalog,
                              places: _filter(catalog),
                              categoryId: categoryId,
                              onBack: _backToCategories,
                            )
                          : _CategoryGrid(
                              catalog: catalog,
                              placesInArea: _inArea(catalog),
                              onAll: () => setState(() => _showAll = true),
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// "Discover" title and the area pill. Tapping the pill opens the picker.
class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.catalog, required this.title});

  final Catalog catalog;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final areaId = discoverFilters.areaId.value;
    final area = areaId == null ? null : catalog.areaById(areaId);
    final label = area == null
        ? l10n.allAreas
        : '${l10n.cityDamascus} · ${pickText(context, area.nameAr, area.nameEn)}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppTheme.charcoal,
              ),
            ),
          ),
          Flexible(
            child: Material(
              color: Colors.white,
              shape: const StadiumBorder(
                side: BorderSide(color: AppTheme.line),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => showAreaPicker(context, catalog),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.place_outlined,
                          size: 18, color: AppTheme.wine),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.charcoal,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down,
                          size: 18, color: AppTheme.wine),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          suffixIcon: const Icon(Icons.search, color: AppTheme.teal),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppTheme.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppTheme.wine),
          ),
        ),
      ),
    );
  }
}

/// "What do you want to eat?" and two columns of category cards. The first
/// card, "All categories", is wine coloured.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.catalog,
    required this.placesInArea,
    required this.onAll,
  });

  final Catalog catalog;
  final List<Place> placesInArea;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    int count(int categoryId) =>
        placesInArea.where((p) => p.categoryId == categoryId).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(
          l10n.whatToEat,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _CategoryCard(
              wine: true,
              leading: const Icon(
                Icons.grid_view_rounded,
                color: Colors.white,
                size: 26,
              ),
              title: l10n.allCategoriesTitle,
              count: placesCountText(context, placesInArea.length),
              onTap: onAll,
            ),
            for (final c in catalog.categories)
              _CategoryCard(
                leading: CategoryGlyph(icon: c.icon, nameEn: c.nameEn, size: 38),
                title: pickText(context, c.nameAr, c.nameEn),
                count: placesCountText(context, count(c.id)),
                onTap: () => discoverFilters.categoryId.value = c.id,
              ),
          ],
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.leading,
    required this.title,
    required this.count,
    required this.onTap,
    this.wine = false,
  });

  final Widget leading;
  final String title;
  final String count;
  final VoidCallback onTap;
  final bool wine;

  @override
  Widget build(BuildContext context) {
    final titleColor = wine ? Colors.white : AppTheme.charcoal;
    final countColor = wine ? AppTheme.sandTint : AppTheme.softText;
    return Material(
      color: wine ? AppTheme.wine : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: wine ? AppTheme.wine : AppTheme.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              wine
                  ? Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(child: leading),
                    )
                  : leading,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    count,
                    style: TextStyle(fontSize: 13, color: countColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The result list, with a "back to categories" row on top.
class _PlacesList extends StatelessWidget {
  const _PlacesList({
    required this.catalog,
    required this.places,
    required this.categoryId,
    required this.onBack,
  });

  final Catalog catalog;
  final List<Place> places;
  final int? categoryId;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    PlaceCategory? category;
    for (final c in catalog.categories) {
      if (c.id == categoryId) category = c;
    }
    final title = category == null
        ? l10n.allCategoriesTitle
        : pickText(context, category.nameAr, category.nameEn);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, color: AppTheme.wine),
              ),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
              ),
              Text(
                placesCountText(context, places.length),
                style: const TextStyle(fontSize: 13, color: AppTheme.softText),
              ),
            ],
          ),
        ),
        Expanded(
          child: places.isEmpty
              ? Center(
                  child: Text(
                    l10n.noPlacesFound,
                    style: const TextStyle(color: AppTheme.softText),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: places.length,
                  itemBuilder: (context, i) => PlaceCard(place: places[i]),
                ),
        ),
      ],
    );
  }
}
