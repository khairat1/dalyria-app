import 'package:material_ui/material_ui.dart';

import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dalyria_chip.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_state.dart';
import '../places/data/catalog.dart';
import '../places/data/models.dart';
import '../places/data/places_repository.dart';
import '../places/widgets/place_card.dart';
import 'data/saved_repository.dart';

/// The Saved tab: the signed-in person's saved places, newest first, with a
/// category filter. Signed out and empty states follow the V4 designs.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late Future<Catalog> _future;
  int? _categoryId;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n.navSaved,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: authState.user,
                  builder: (context, user, _) {
                    if (user == null) {
                      return _Message(
                        icon: Icons.bookmark_border,
                        title: l10n.savedSignInTitle,
                        body: l10n.signInPrompt,
                      );
                    }
                    return FutureBuilder<Catalog>(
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
                        return _SavedList(
                          catalog: snapshot.requireData,
                          categoryId: _categoryId,
                          onCategory: (id) => setState(() => _categoryId = id),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedList extends StatelessWidget {
  const _SavedList({
    required this.catalog,
    required this.categoryId,
    required this.onCategory,
  });

  final Catalog catalog;
  final int? categoryId;
  final ValueChanged<int?> onCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<List<int>>(
      valueListenable: savedRepository.ids,
      builder: (context, ids, _) {
        final saved = <Place>[
          for (final id in ids)
            if (catalog.placeById(id) != null) catalog.placeById(id)!,
        ];
        if (saved.isEmpty) {
          return ValueListenableBuilder<bool>(
            valueListenable: savedRepository.loading,
            builder: (context, loading, _) {
              if (loading) {
                return const Center(child: CircularProgressIndicator());
              }
              return _Message(
                icon: Icons.bookmark_border,
                title: l10n.savedEmptyTitle,
                body: l10n.savedEmptyBody,
              );
            },
          );
        }

        // Only categories that have a saved place get a chip.
        final usedCategoryIds = {for (final p in saved) p.categoryId};
        final categories = [
          for (final c in catalog.categories)
            if (usedCategoryIds.contains(c.id)) c,
        ];
        final selected = usedCategoryIds.contains(categoryId) ? categoryId : null;
        final shown = [
          for (final p in saved)
            if (selected == null || p.categoryId == selected) p,
        ];

        return RefreshIndicator(
          onRefresh: savedRepository.reload,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    DalyriaChip(
                      label: l10n.allCategories,
                      selected: selected == null,
                      onTap: () => onCategory(null),
                    ),
                    for (final c in categories) ...[
                      const SizedBox(width: 8),
                      DalyriaChip(
                        label: pickText(context, c.nameAr, c.nameEn),
                        selected: selected == c.id,
                        onTap: () => onCategory(c.id),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                child: Text(
                  savedCountText(context, shown.length),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.softText,
                  ),
                ),
              ),
              for (final p in shown) PlaceCard(place: p, showSave: true),
            ],
          ),
        );
      },
    );
  }
}

/// "5 saved places" / "٥ أماكن محفوظة".
String savedCountText(BuildContext context, int n) {
  if (isArabic(context)) {
    if (n == 1) return 'مكان واحد محفوظ';
    if (n == 2) return 'مكانان محفوظان';
    if (n <= 10) return '$n أماكن محفوظة';
    return '$n مكاناً محفوظاً';
  }
  return n == 1 ? '1 saved place' : '$n saved places';
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppTheme.sandTint,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.sand, width: 2),
              ),
              child: Icon(icon, size: 38, color: AppTheme.wine),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppTheme.softText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
