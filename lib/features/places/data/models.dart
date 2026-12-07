// Plain data classes for what the app reads from Supabase.

import 'hours.dart';

class PlaceCategory {
  const PlaceCategory({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
    required this.sortOrder,
  });

  final int id;
  final String nameAr;
  final String nameEn;

  /// File name part of the category icon, e.g. 'cafes'. Can be null.
  final String? icon;
  final int sortOrder;

  factory PlaceCategory.fromJson(Map<String, dynamic> json) => PlaceCategory(
        id: json['id'] as int,
        nameAr: json['name_ar'] as String,
        nameEn: json['name_en'] as String,
        icon: json['icon'] as String?,
        sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      );
}

/// A row of the view `areas_with_places`: only areas that contain places.
/// [placesCount] of a district includes the places of its neighborhoods.
class Area {
  const Area({
    required this.id,
    required this.parentId,
    required this.nameAr,
    required this.nameEn,
    required this.kind,
    required this.popularRank,
    required this.placesCount,
    required this.searchText,
  });

  final int id;
  final int? parentId;
  final String nameAr;
  final String nameEn;

  /// 'district' or 'neighborhood'.
  final String kind;
  final int? popularRank;
  final int placesCount;
  final String searchText;

  bool get isDistrict => kind == 'district';

  factory Area.fromJson(Map<String, dynamic> json) => Area(
        id: json['id'] as int,
        parentId: json['parent_id'] as int?,
        nameAr: json['name_ar'] as String,
        nameEn: json['name_en'] as String,
        kind: json['kind'] as String,
        popularRank: (json['popular_rank'] as num?)?.toInt(),
        placesCount: (json['places_count'] as num?)?.toInt() ?? 0,
        searchText: (json['search_text'] as String?) ?? '',
      );
}

class Place {
  const Place({
    required this.id,
    required this.categoryId,
    required this.areaId,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.addressAr,
    required this.addressEn,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.priceLevel,
    required this.avgRating,
    required this.ratingsCount,
    required this.searchText,
    required this.categoryNameAr,
    required this.categoryNameEn,
    required this.categoryIcon,
    required this.areaNameAr,
    required this.areaNameEn,
    this.hours = const [],
  });

  final int id;
  final int categoryId;
  final int areaId;
  final String nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? addressAr;
  final String? addressEn;
  final String? phone;
  final double latitude;
  final double longitude;
  final int? priceLevel;
  final double avgRating;
  final int ratingsCount;
  final String searchText;
  final String categoryNameAr;
  final String categoryNameEn;
  final String? categoryIcon;
  final String areaNameAr;
  final String areaNameEn;

  /// Opening periods (empty when the place has none saved).
  final List<DayHours> hours;

  /// Open now or not; null when the place has no hours.
  OpenStatus? get openStatus => openStatusOf(hours);

  factory Place.fromJson(
    Map<String, dynamic> json, {
    List<DayHours> hours = const [],
  }) {
    final category = (json['categories'] as Map?) ?? const {};
    final area = (json['areas'] as Map?) ?? const {};
    return Place(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      areaId: json['area_id'] as int,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String?,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      addressAr: json['address_ar'] as String?,
      addressEn: json['address_en'] as String?,
      phone: json['phone'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      priceLevel: (json['price_level'] as num?)?.toInt(),
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0,
      ratingsCount: (json['ratings_count'] as num?)?.toInt() ?? 0,
      searchText: (json['search_text'] as String?) ?? '',
      categoryNameAr: (category['name_ar'] as String?) ?? '',
      categoryNameEn: (category['name_en'] as String?) ?? '',
      categoryIcon: category['icon'] as String?,
      areaNameAr: (area['name_ar'] as String?) ?? '',
      areaNameEn: (area['name_en'] as String?) ?? '',
      hours: hours,
    );
  }
}
