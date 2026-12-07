import 'models.dart';

/// Everything the browsing screens need, loaded once. With about 50 places
/// in V1 it is simpler and faster to filter on the phone than to ask the
/// server again for every tap.
class Catalog {
  Catalog({
    required this.categories,
    required this.areas,
    required this.places,
  }) : _areaById = {for (final a in areas) a.id: a};

  final List<PlaceCategory> categories;
  final List<Area> areas;
  final List<Place> places;
  final Map<int, Area> _areaById;

  /// How many popular chips the picker shows at most.
  static const maxPopularChips = 8;

  Area? areaById(int id) => _areaById[id];

  Place? placeById(int id) {
    for (final p in places) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// The selected area plus its children. Choosing a district therefore
  /// shows the places of all its neighborhoods too. An ambiguous
  /// neighborhood has no parent, so it never appears in a district's result.
  Set<int> areaIdsFor(int areaId) => {
        areaId,
        for (final a in areas)
          if (a.parentId == areaId) a.id,
      };

  /// Ranked areas that contain places, best rank first, at most
  /// [maxPopularChips]. Empty areas are not in [areas] at all, so a
  /// higher-ranked empty area is skipped automatically.
  List<Area> get popularAreas {
    final ranked = areas.where((a) => a.popularRank != null).toList()
      ..sort((a, b) {
        final byRank = a.popularRank!.compareTo(b.popularRank!);
        return byRank != 0 ? byRank : a.nameAr.compareTo(b.nameAr);
      });
    return ranked.take(maxPopularChips).toList();
  }

  List<Area> get districts {
    final list = areas.where((a) => a.isDistrict).toList()
      ..sort((a, b) => a.nameAr.compareTo(b.nameAr));
    return list;
  }

  List<Area> childrenOf(int districtId) {
    final list = areas.where((a) => a.parentId == districtId).toList()
      ..sort((a, b) => a.nameAr.compareTo(b.nameAr));
    return list;
  }

  /// Neighborhoods without a (confirmed) district: "Other Areas".
  List<Area> get otherAreas {
    final list =
        areas.where((a) => !a.isDistrict && a.parentId == null).toList()
          ..sort((a, b) => a.nameAr.compareTo(b.nameAr));
    return list;
  }
}
