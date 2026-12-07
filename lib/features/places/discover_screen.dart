import 'package:material_ui/material_ui.dart';

import '../../core/localized_text.dart';
import '../../core/search/normalize_search.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dalyria_chip.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import 'category_icons.dart';
import 'data/catalog.dart';
import 'data/discover_filters.dart';
import 'data/models.dart';
import 'data/places_repository.dart';
import 'widgets/area_picker_sheet.dart';
import 'widgets/place_card.dart';

/// Discover tab: search, area picker, category chips and the list of places.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late Future<Catalog> _future;
  final _searchController = TextEditingController();
  String _query = '';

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

  /// Applies search text, category and area to the list of places.
  List<Place> _filter(Catalog catalog) {
    final areaId = discoverFilters.areaId.value;
    final categoryId = discoverFilters.categoryId.value;
    final areaIds = areaId == null ? null : catalog.areaIdsFor(areaId);

    return catalog.places.where((p) {
      if (categoryId != null && p.categoryId != categoryId) return false;
      if (areaIds != null && !areaIds.contains(p.areaId)) return false;
      if (_query.isNotEmpty) {
        final area = catalog.areaById(p.areaId);
        final parent = area?.parentId == null ? null : catalog.areaById(area!.parentId!);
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
                final places = _filter(catalog);
                return Column(
                  children: [
                    _SearchField(
                      controller: _searchController,
                      hint: l10n.searchPlacesHint,
                      onChanged: (value) =>
                          setState(() => _query = normalizeSearch(value)),
                    ),
                    _AreaButton(catalog: catalog),
                    _CategoryChips(catalog: catalog),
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
                              itemBuilder: (context, i) =>
                                  PlaceCard(place: places[i]),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.line),
          ),
        ),
      ),
    );
  }
}

/// Shows the chosen area; tapping it opens the area picker.
class _AreaButton extends StatelessWidget {
  const _AreaButton({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final areaId = discoverFilters.areaId.value;
    final area = areaId == null ? null : catalog.areaById(areaId);
    final label =
        area == null ? l10n.allAreas : pickText(context, area.nameAr, area.nameEn);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTheme.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => showAreaPicker(context, catalog),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.place, size: 20, color: AppTheme.wine),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.charcoal,
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, color: AppTheme.softText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "All" plus one chip per category. The row scrolls sideways if needed.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = discoverFilters.categoryId.value;

    return SizedBox(
      height: 58,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: DalyriaChip(
              label: l10n.allCategories,
              selected: selected == null,
              onTap: () => discoverFilters.categoryId.value = null,
            ),
          ),
          for (final c in catalog.categories)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: DalyriaChip(
                icon: categoryIcon(c.nameEn),
                label: pickText(context, c.nameAr, c.nameEn),
                selected: selected == c.id,
                onTap: () => discoverFilters.categoryId.value = c.id,
              ),
            ),
        ],
      ),
    );
  }
}
