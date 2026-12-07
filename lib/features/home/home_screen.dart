import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import '../places/data/catalog.dart';
import '../places/data/discover_filters.dart';
import '../places/data/places_repository.dart';

/// Home tab: a short welcome, the popular areas and the categories.
/// Tapping one opens Discover already filtered.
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
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.currentLocation,
              style: const TextStyle(fontSize: 12, color: AppTheme.softText),
            ),
            Text(
              l10n.cityDamascus,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.wine,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.homeTagline,
              style: const TextStyle(fontSize: 15, color: AppTheme.softText),
            ),
            const SizedBox(height: 16),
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
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (popular.isNotEmpty) ...[
                      _title(l10n.popularAreas),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in popular)
                            ActionChip(
                              label: Text(pickText(context, a.nameAr, a.nameEn)),
                              onPressed: () => _openDiscover(areaId: a.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                    _title(l10n.browseByCategory),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in catalog.categories)
                          ActionChip(
                            label: Text(pickText(context, c.nameAr, c.nameEn)),
                            onPressed: () => _openDiscover(categoryId: c.id),
                          ),
                      ],
                    ),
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
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
      );
}
