import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/localized_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/models.dart';

/// One place in a list: name, category and area, rating.
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = pickText(context, place.nameAr, place.nameEn);
    final category = pickText(context, place.categoryNameAr, place.categoryNameEn);
    final area = pickText(context, place.areaNameAr, place.areaNameEn);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppTheme.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => context.push(AppRoutes.placePath(place.id)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.sandTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.restaurant, color: AppTheme.wine),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$category · $area',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.softText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _RatingLine(place: place, emptyText: l10n.noRatingsYet),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.place, required this.emptyText});

  final Place place;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (place.ratingsCount == 0) {
      return Text(
        emptyText,
        style: const TextStyle(fontSize: 12, color: AppTheme.softText),
      );
    }
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 16, color: AppTheme.sandDark),
        const SizedBox(width: 2),
        Text(
          '${place.avgRating.toStringAsFixed(1)} (${place.ratingsCount})',
          style: const TextStyle(fontSize: 12, color: AppTheme.softText),
        ),
      ],
    );
  }
}
