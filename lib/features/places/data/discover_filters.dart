import 'package:flutter/foundation.dart';

/// The area and category chosen by the user, shared by Home and Discover.
/// Both are null when "All" is selected.
class DiscoverFilters {
  final ValueNotifier<int?> areaId = ValueNotifier<int?>(null);
  final ValueNotifier<int?> categoryId = ValueNotifier<int?>(null);

  void reset() {
    areaId.value = null;
    categoryId.value = null;
  }
}

final DiscoverFilters discoverFilters = DiscoverFilters();
