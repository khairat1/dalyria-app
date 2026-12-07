import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/localized_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../category_icons.dart';
import '../data/models.dart';

/// One place in a list: category icon, name, category and area, rating.
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place, this.horizontalPadding = 16});

  final Place place;

  /// Space at the left and right of the card.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = pickText(context, place.nameAr, place.nameEn);
    final category = pickText(context, place.categoryNameAr, place.categoryNameEn);
    final area = pickText(context, place.areaNameAr, place.areaNameEn);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 6),
      child: Material(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push(AppRoutes.placePath(place.id)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.sandTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    categoryIcon(place.categoryNameEn),
                    size: 28,
                    color: AppTheme.wine,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoal,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 15,
                            color: AppTheme.softText,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '$category · $area',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.softText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      RatingPill(place: place, emptyText: l10n.noRatingsYet),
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

/// Stars and count in a small pill, or a grey text when there are no ratings.
class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.place, required this.emptyText});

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.sandTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 16, color: AppTheme.wine),
          const SizedBox(width: 3),
          Text(
            '${place.avgRating.toStringAsFixed(1)} (${place.ratingsCount})',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}
