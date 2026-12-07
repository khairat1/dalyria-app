import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/localized_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../place_images.dart';
import '../../saved/widgets/save_button.dart';
import 'category_glyph.dart';
import 'open_status_pill.dart';
import 'place_hero.dart';

/// One place in a list: category icon, name, category and area, rating.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    this.horizontalPadding = 16,
    this.selected = false,
    this.showSave = false,
    this.onTap,
  });

  final Place place;

  /// Wine border (the chosen card on the Map tab).
  final bool selected;

  /// Bookmark button at the end of the card (Saved and Map lists).
  final bool showSave;

  /// What a tap does. Opens the place when null.
  final VoidCallback? onTap;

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
          borderRadius: BorderRadius.circular(20),
          side: selected
              ? const BorderSide(color: AppTheme.wine, width: 2)
              : const BorderSide(color: AppTheme.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap ?? () => context.push(AppRoutes.placePath(place.id)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: AppTheme.cream,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: CategoryGlyph(
                      icon: place.categoryIcon,
                      nameEn: place.categoryNameEn,
                      size: 36,
                    ),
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
                      Text(
                        '$category · $area',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.softText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          RatingLine(place: place, emptyText: l10n.noRatingsYet),
                          OpenStatusPill(place: place),
                        ],
                      ),
                    ],
                  ),
                ),
                if (showSave) SaveButton(placeId: place.id, plain: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide card for the horizontal "featured" row on Home: sand block with a big
/// icon on top, then name, category and area, rating.
class FeaturedPlaceCard extends StatelessWidget {
  const FeaturedPlaceCard({super.key, required this.place, this.width = 250});

  final Place place;
  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = pickText(context, place.nameAr, place.nameEn);
    final category = pickText(context, place.categoryNameAr, place.categoryNameEn);
    final area = pickText(context, place.areaNameAr, place.areaNameEn);

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppTheme.line),
        ),
        child: InkWell(
          onTap: () => context.push(AppRoutes.placePath(place.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlaceHero(
                height: 120,
                nameEn: place.categoryNameEn,
                image: placeImageFor(place),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$category · $area',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.softText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RatingLine(place: place, emptyText: l10n.noRatingsYet),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Star, average and count, or a grey text when there are no ratings.
class RatingLine extends StatelessWidget {
  const RatingLine({
    super.key,
    required this.place,
    required this.emptyText,
    this.average,
    this.count,
  });

  final Place place;
  final String emptyText;

  /// Fresher numbers than the place's own (after a new review). Optional.
  final double? average;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final ratingsCount = count ?? place.ratingsCount;
    final avg = average ?? place.avgRating;
    if (ratingsCount == 0) {
      return Text(
        emptyText,
        style: const TextStyle(fontSize: 12, color: AppTheme.softText),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: Color(0xFFB8862B)),
        const SizedBox(width: 3),
        Text(
          avg.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '($ratingsCount)',
          style: const TextStyle(fontSize: 12, color: AppTheme.softText),
        ),
      ],
    );
  }
}
