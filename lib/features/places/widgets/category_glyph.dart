import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../category_icons.dart';

/// The two-tone category icon from the design (V3). Falls back to a plain
/// Material icon if the category has no known icon file.
class CategoryGlyph extends StatelessWidget {
  const CategoryGlyph({
    super.key,
    required this.icon,
    required this.nameEn,
    this.size = 36,
    this.selected = false,
  });

  /// `categories.icon` from the database, e.g. 'cafes'.
  final String? icon;
  final String nameEn;
  final double size;
  final bool selected;

  static const _known = {
    'restaurants',
    'cafes',
    'sweets',
    'bakeries',
    'juices',
    'fast_food',
    'grills',
    'breakfast',
  };

  @override
  Widget build(BuildContext context) {
    final name = icon;
    if (name == null || !_known.contains(name)) {
      return Icon(categoryIcon(nameEn), size: size, color: AppTheme.teal);
    }
    final file = selected ? '${name}_selected' : name;
    return SvgPicture.asset(
      'assets/icons/categories/$file.svg',
      width: size,
      height: size,
    );
  }
}
