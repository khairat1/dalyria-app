import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/localized_text.dart';
import '../../core/search/normalize_search.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dalyria_chip.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import '../places/data/catalog.dart';
import '../places/data/discover_filters.dart';
import '../places/data/models.dart';
import '../places/data/places_repository.dart';
import '../places/widgets/area_picker_sheet.dart';
import '../places/widgets/place_card.dart';

/// Map tab (V4 screen 09): search and filter on top, category chips, pins
/// (wine for the chosen place, teal for the others) and a draggable list of
/// places at the bottom. "Nearest" means nearest to the middle of the map.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _damascus = LatLng(33.5138, 36.2765);

  late Future<Catalog> _future;
  final _searchController = TextEditingController();
  GoogleMapController? _map;
  LatLng _center = _damascus;
  int? _categoryId;
  int? _selectedId;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = placesRepository.catalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _retry() {
    placesRepository.refresh();
    setState(() {
      _future = placesRepository.catalog();
    });
  }

  void _select(Place p) {
    setState(() => _selectedId = p.id);
    _map?.animateCamera(CameraUpdate.newLatLng(LatLng(p.latitude, p.longitude)));
  }

  void _recenter() {
    setState(() => _selectedId = null);
    _map?.animateCamera(
      CameraUpdate.newCameraPosition(
        const CameraPosition(target: _damascus, zoom: 13),
      ),
    );
  }

  List<Place> _filtered(Catalog catalog, int? areaId) {
    final q = normalizeSearch(_query);
    final areaIds = areaId == null ? null : catalog.areaIdsFor(areaId);
    final list = [
      for (final p in catalog.places)
        if ((areaIds == null || areaIds.contains(p.areaId)) &&
            (_categoryId == null || p.categoryId == _categoryId) &&
            (q.isEmpty || p.searchText.contains(q)))
          p,
    ];
    double distance(Place p) {
      final dLat = p.latitude - _center.latitude;
      final dLng = p.longitude - _center.longitude;
      return dLat * dLat + dLng * dLng;
    }

    list.sort((a, b) {
      if (a.id == _selectedId) return -1;
      if (b.id == _selectedId) return 1;
      return distance(a).compareTo(distance(b));
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: FutureBuilder<Catalog>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return SafeArea(
              child: LoadErrorView(onRetry: _retry, details: '${snapshot.error}'),
            );
          }
          final catalog = snapshot.data;
          return ValueListenableBuilder<int?>(
            valueListenable: discoverFilters.areaId,
            builder: (context, areaId, _) {
              final places =
                  catalog == null ? const <Place>[] : _filtered(catalog, areaId);
              final markers = <Marker>{
                for (final p in places)
                  Marker(
                    markerId: MarkerId('place-${p.id}'),
                    position: LatLng(p.latitude, p.longitude),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      p.id == _selectedId
                          ? BitmapDescriptor.hueRose
                          : BitmapDescriptor.hueCyan,
                    ),
                    onTap: () => _select(p),
                  ),
              };
              final height = MediaQuery.of(context).size.height;
              return Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition:
                        const CameraPosition(target: _damascus, zoom: 13),
                    markers: markers,
                    myLocationButtonEnabled: false,
                    mapToolbarEnabled: false,
                    zoomControlsEnabled: false,
                    onMapCreated: (c) => _map = c,
                    onCameraMove: (pos) => _center = pos.target,
                    onCameraIdle: () => setState(() {}),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: _SearchBar(
                            controller: _searchController,
                            hint: l10n.mapSearchHint,
                            filterActive: areaId != null,
                            onChanged: (v) => setState(() => _query = v),
                            onFilter: catalog == null
                                ? null
                                : () => showAreaPicker(context, catalog),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 44,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              DalyriaChip(
                                label: l10n.allCategories,
                                selected: _categoryId == null,
                                onTap: () => setState(() => _categoryId = null),
                              ),
                              for (final c
                                  in catalog?.categories ?? const <PlaceCategory>[]) ...[
                                const SizedBox(width: 8),
                                DalyriaChip(
                                  label: pickText(context, c.nameAr, c.nameEn),
                                  selected: _categoryId == c.id,
                                  onTap: () => setState(() => _categoryId = c.id),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    start: 16,
                    bottom: height * 0.38 + 16,
                    child: Material(
                      color: Colors.white,
                      elevation: 3,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _recenter,
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(Icons.my_location, color: AppTheme.wine),
                        ),
                      ),
                    ),
                  ),
                  DraggableScrollableSheet(
                    initialChildSize: 0.38,
                    minChildSize: 0.14,
                    maxChildSize: 0.85,
                    builder: (context, scrollController) => Container(
                      decoration: const BoxDecoration(
                        color: AppTheme.cream,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(28)),
                        boxShadow: [
                          BoxShadow(color: Color(0x33000000), blurRadius: 16),
                        ],
                      ),
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.only(bottom: 24),
                        children: [
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 10, bottom: 14),
                              width: 44,
                              height: 5,
                              decoration: BoxDecoration(
                                color: AppTheme.sand,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    mapCountText(context, places.length),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.charcoal,
                                    ),
                                  ),
                                ),
                                Text(
                                  l10n.nearestSort,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.wine,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (catalog == null)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (places.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Center(child: Text(l10n.noPlacesFound)),
                            )
                          else
                            for (final p in places)
                              PlaceCard(
                                place: p,
                                selected: p.id == _selectedId,
                                showSave: true,
                                onTap: () {
                                  if (p.id == _selectedId) {
                                    context.push(AppRoutes.placePath(p.id));
                                  } else {
                                    _select(p);
                                  }
                                },
                              ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// "5 places nearby" / "٥ أماكن قريباً".
String mapCountText(BuildContext context, int n) {
  if (isArabic(context)) {
    if (n == 0) return 'لا أماكن';
    if (n == 1) return 'مكان واحد';
    if (n == 2) return 'مكانان';
    if (n <= 10) return '$n أماكن';
    return '$n مكاناً';
  }
  return n == 1 ? '1 place' : '$n places';
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.hint,
    required this.filterActive,
    required this.onChanged,
    required this.onFilter,
  });

  final TextEditingController controller;
  final String hint;
  final bool filterActive;
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilter;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppTheme.teal),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                decoration: InputDecoration(
                  hintText: hint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                ),
              ),
            ),
            Material(
              color: filterActive ? AppTheme.wine : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppTheme.line),
              ),
              child: InkWell(
                customBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onTap: onFilter,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.tune,
                    color: filterActive ? Colors.white : AppTheme.wine,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
