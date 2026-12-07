import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import 'data/catalog.dart';
import 'data/models.dart';
import 'data/places_repository.dart';

/// Details of one place: name, category, area, rating, address, phone,
/// description and a small map with its pin.
class PlaceDetailScreen extends StatefulWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final int placeId;

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.placeDetails)),
      body: FutureBuilder<Catalog>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return LoadErrorView(onRetry: _retry, details: '${snapshot.error}');
          }
          final place = snapshot.requireData.placeById(widget.placeId);
          if (place == null) {
            return Center(child: Text(l10n.noPlacesFound));
          }
          return _PlaceBody(place: place);
        },
      ),
    );
  }
}

class _PlaceBody extends StatelessWidget {
  const _PlaceBody({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = pickText(context, place.nameAr, place.nameEn);
    final category = pickText(context, place.categoryNameAr, place.categoryNameEn);
    final area = pickText(context, place.areaNameAr, place.areaNameEn);
    final address = pickText(context, place.addressAr ?? '', place.addressEn);
    final description =
        pickText(context, place.descriptionAr ?? '', place.descriptionEn);
    final position = LatLng(place.latitude, place.longitude);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$category · $area',
          style: const TextStyle(fontSize: 15, color: AppTheme.softText),
        ),
        const SizedBox(height: 8),
        if (place.ratingsCount == 0)
          Text(
            l10n.noRatingsYet,
            style: const TextStyle(color: AppTheme.softText),
          )
        else
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppTheme.sandDark),
              const SizedBox(width: 4),
              Text(
                '${place.avgRating.toStringAsFixed(1)} (${place.ratingsCount})',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        const SizedBox(height: 16),
        if (description.isNotEmpty) ...[
          Text(description, style: const TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 16),
        ],
        if (address.isNotEmpty)
          _InfoRow(icon: Icons.place_outlined, label: l10n.addressLabel, value: address),
        if (place.phone != null && place.phone!.trim().isNotEmpty)
          _InfoRow(
            icon: Icons.phone_outlined,
            label: l10n.phoneLabel,
            value: place.phone!,
            ltr: true,
          ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 220,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: position, zoom: 16),
              markers: {
                Marker(markerId: MarkerId('place-${place.id}'), position: position),
              },
              // A still map: scrolling the page must not move it.
              scrollGesturesEnabled: false,
              zoomGesturesEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Phone numbers read left to right even in Arabic.
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.wine),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: AppTheme.softText),
                ),
                Text(
                  value,
                  textDirection: ltr ? TextDirection.ltr : null,
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
