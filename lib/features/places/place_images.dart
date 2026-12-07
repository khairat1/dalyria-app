import 'data/models.dart';

/// Test pictures for some places, by English name. V1 has no photo column
/// yet, so these are bundled with the app. A place without a picture shows
/// the sand block with its category icon.
const _imagesByName = {
  'Abu Rateb': 'abu_rateb',
  'Crazy Cart': 'crazy_cart',
  'Daoud Brothers Sweets': 'daoud_brothers',
  'Fajr Breakfast': 'fajr_breakfast',
  'Foul & Hummus House': 'foul_hummus',
  'Golden Bakery': 'golden_bakery',
  'Haretna': 'haretna',
  'Narjes Restaurant': 'narjes',
  'Nawfara Cafe': 'nawfara_cafe',
  'Set Al Sham': 'set_al_sham',
};

/// Asset path of the place's picture, or null.
String? placeImageFor(Place place) {
  final file = _imagesByName[place.nameEn?.trim()];
  return file == null ? null : 'assets/images/places/$file.jpg';
}
