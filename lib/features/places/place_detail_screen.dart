import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import 'category_icons.dart';
import 'data/catalog.dart';
import 'data/models.dart';
import 'data/places_repository.dart';
import 'widgets/place_card.dart';

/// Details of one place: banner, name, category, area, rating, address,
/// phone, description and a small map with its pin.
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
    final hasPhone = place.phone != null && place.phone!.trim().isNotEmpty;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Banner: big category icon on a warm background.
        Container(
          height: 150,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.sandTint, AppTheme.cream],
            ),
          ),
          child: Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppTheme.wine,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                categoryIcon(place.categoryNameEn),
                size: 44,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Tag(icon: categoryIcon(place.categoryNameEn), text: category),
                  _Tag(icon: Icons.place_outlined, text: area),
                  RatingPill(place: place, emptyText: l10n.noRatingsYet),
                ],
              ),
              const SizedBox(height: 20),
              if (description.isNotEmpty)
                _InfoCard(
                  child: Text(
                    description,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                ),
              if (address.isNotEmpty)
                _InfoCard(
                  child: _InfoRow(
                    icon: Icons.place_outlined,
                    label: l10n.addressLabel,
                    value: address,
                  ),
                ),
              if (hasPhone)
                _InfoCard(
                  child: _InfoRow(
                    icon: Icons.phone_outlined,
                    label: l10n.phoneLabel,
                    value: place.phone!,
                    ltr: true,
                  ),
                ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 240,
                  child: GoogleMap(
                    initialCameraPosition:
                        CameraPosition(target: position, zoom: 16),
                    markers: {
                      Marker(
                        markerId: MarkerId('place-${place.id}'),
                        position: position,
                      ),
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
          ),
        ),
      ],
    );
  }
}

/// A small rounded label with an icon (category, area).
class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppTheme.wine),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(fontSize: 13, color: AppTheme.charcoal),
          ),
        ],
      ),
    );
  }
}

/// White rounded card around one block of information.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.line),
      ),
      child: child,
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppTheme.wine),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppTheme.softText),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                textDirection: ltr ? TextDirection.ltr : null,
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
