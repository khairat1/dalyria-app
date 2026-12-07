import 'package:supabase_flutter/supabase_flutter.dart';

import 'catalog.dart';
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
          .select('id, name_ar, name_en, sort_order')
          .eq('is_active', true)
          .order('sort_order');
      final areaRows = await _client.from('areas_with_places').select(
          'id, parent_id, name_ar, name_en, kind, popular_rank, places_count, search_text');
      final placeRows = await _client.from('places').select(
          'id, category_id, area_id, name_ar, name_en, description_ar, description_en, '
          'address_ar, address_en, phone, latitude, longitude, price_level, '
          'avg_rating, ratings_count, search_text, '
          'categories(name_ar, name_en), areas(name_ar, name_en)').order('id');

      return Catalog(
        categories: categoryRows.map(PlaceCategory.fromJson).toList(),
        areas: areaRows.map(Area.fromJson).toList(),
        places: placeRows.map(Place.fromJson).toList(),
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
