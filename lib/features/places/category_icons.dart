import 'package:material_ui/material_ui.dart';

/// One icon per category, chosen by the English category name.
IconData categoryIcon(String nameEn) {
  switch (nameEn) {
    case 'Restaurants':
      return Icons.restaurant;
    case 'Cafes':
      return Icons.local_cafe;
    case 'Sweets':
      return Icons.cake;
    case 'Bakeries':
      return Icons.bakery_dining;
    case 'Juices':
      return Icons.local_drink;
    case 'Fast food':
      return Icons.fastfood;
    case 'Grills':
      return Icons.outdoor_grill;
    case 'Breakfast':
      return Icons.free_breakfast;
    default:
      return Icons.restaurant;
  }
}
