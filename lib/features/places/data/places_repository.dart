import 'package:supabase_flutter/supabase_flutter.dart';

import 'catalog.dart';
import 'hours.dart';
import 'models.dart';

/// Reads places, areas and categories from Supabase (public read only).
class PlacesRepository {
  PlacesRepository(this._client);

  final SupabaseClient _client;
  Future<Catalog>? _catalog;

  /// The loaded catalog. Loaded once, then reused by every screen.
  Future<Catalog> catalog() => _catalog ??= _load();

  /// Forget the loaded data (used by "Try again").
  void refresh() => _catalog = null;

  Future<Catalog> _load() async {
    try {
      final categoryRows = await _client
          .from('categories')
          .select('id, name_ar, name_en, icon, sort_order')
          .eq('is_active', true)
          .order('sort_order');
      final areaRows = await _client.from('areas_with_places').select(
          'id, parent_id, name_ar, name_en, kind, popular_rank, places_count, search_text');
      final placeRows = await _client.from('places').select(
          'id, category_id, area_id, name_ar, name_en, description_ar, description_en, '
          'address_ar, address_en, phone, latitude, longitude, price_level, '
          'avg_rating, ratings_count, search_text, '
          'categories(name_ar, name_en, icon), areas(name_ar, name_en)').order('id');

      // Opening hours are a bonus: if they fail to load, places still show.
      final hoursByPlace = <int, List<DayHours>>{};
      try {
        final hourRows = await _client
            .from('opening_hours')
            .select('place_id, day_of_week, opens_at, closes_at, is_closed');
        for (final r in hourRows) {
          hoursByPlace
              .putIfAbsent(r['place_id'] as int, () => [])
              .add(DayHours.fromJson(r));
        }
      } catch (_) {}

      return Catalog(
        categories: categoryRows.map(PlaceCategory.fromJson).toList(),
        areas: areaRows.map(Area.fromJson).toList(),
        places: [
          for (final r in placeRows)
            Place.fromJson(r, hours: hoursByPlace[r['id'] as int] ?? const []),
        ],
      );
    } catch (_) {
      // Do not keep a failed attempt: the next call tries again.
      _catalog = null;
      rethrow;
    }
  }
}

/// The one repository the app uses. Created on first use, after
/// Supabase.initialize in main().
final PlacesRepository placesRepository =
    PlacesRepository(Supabase.instance.client);
