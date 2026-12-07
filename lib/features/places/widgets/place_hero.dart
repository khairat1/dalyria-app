import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../category_icons.dart';

/// Warm sand block with a big cream icon. V1 has no photos, so this stands
/// in for the picture, as in the design.
class PlaceHero extends StatelessWidget {
  const PlaceHero({
    super.key,
    required this.height,
    required this.nameEn,
    this.iconSize = 56,
    this.image,
  });

  final double height;
  final String nameEn;
  final double iconSize;

  /// Asset path of a picture. When null (or if it fails to load) the sand
  /// block with the category icon is shown.
  final String? image;

  @override
  Widget build(BuildContext context) {
    final picture = image;
    if (picture != null) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: Image.asset(
          picture,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => _sand(),
        ),
      );
    }
    return _sand();
  }

  Widget _sand() {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.sand, AppTheme.sandDark],
        ),
      ),
      child: Center(
        child: Icon(
          categoryIcon(nameEn),
          size: iconSize,
          color: AppTheme.cream.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}
