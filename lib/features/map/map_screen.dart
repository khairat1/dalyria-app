import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/localized_text.dart';
import '../../core/widgets/load_error_view.dart';
import '../places/data/catalog.dart';
import '../places/data/places_repository.dart';

/// Map tab: a pin for every place. Tap a pin, then its name, to open the
/// place.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _damascus = LatLng(33.5138, 36.2765);

  late Future<Catalog> _future;

  @override
  void initState() {
    super.initState();
    _future = placesRepository.catalog();
  }

  void _retry() {
    placesRepository.refresh();
    setState(() {
      _future = placesRepository.catalog();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Catalog>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return SafeArea(
              child: LoadErrorView(onRetry: _retry, details: '${snapshot.error}'),
            );
          }
          final places = snapshot.data?.places ?? const [];
          final markers = <Marker>{
            for (final p in places)
              Marker(
                markerId: MarkerId('place-${p.id}'),
                position: LatLng(p.latitude, p.longitude),
                infoWindow: InfoWindow(
                  title: pickText(context, p.nameAr, p.nameEn),
                  snippet: pickText(context, p.categoryNameAr, p.categoryNameEn),
                  onTap: () => context.push(AppRoutes.placePath(p.id)),
                ),
              ),
          };
          return GoogleMap(
            initialCameraPosition: const CameraPosition(target: _damascus, zoom: 13),
            markers: markers,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
          );
        },
      ),
    );
  }
}
