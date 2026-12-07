import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/load_error_view.dart';
import '../../l10n/app_localizations.dart';
import '../reviews/reviews_section.dart';
import '../saved/widgets/save_button.dart';
import 'data/catalog.dart';
import 'data/models.dart';
import 'data/places_repository.dart';
import 'place_images.dart';
import 'widgets/hours_info_row.dart';
import 'widgets/open_status_pill.dart';
import 'widgets/place_card.dart';
import 'widgets/place_hero.dart';

/// Place details, as in the V4 design: sand hero with the back button, a
/// rounded sheet with name, rating and info, and the Directions / Call bar.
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
    return FutureBuilder<Catalog>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.placeDetails)),
            body: LoadErrorView(onRetry: _retry, details: '${snapshot.error}'),
          );
        }
        final place = snapshot.requireData.placeById(widget.placeId);
        if (place == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.placeDetails)),
            body: Center(child: Text(l10n.noPlacesFound)),
          );
        }
        return _PlaceView(place: place);
      },
    );
  }
}

class _PlaceView extends StatefulWidget {
  const _PlaceView({required this.place});

  final Place place;

  @override
  State<_PlaceView> createState() => _PlaceViewState();
}

class _PlaceViewState extends State<_PlaceView> {
  Place get place => widget.place;

  // Fresh rating numbers from the reviews block (null until it has loaded).
  double? _avg;
  int? _count;

  void _onStats(double avg, int count) {
    if (!mounted || (_avg == avg && _count == count)) return;
    setState(() {
      _avg = avg;
      _count = count;
    });
  }

  Future<void> _openDirections() {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${place.latitude},${place.longitude}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _call() {
    return launchUrl(Uri(scheme: 'tel', path: place.phone!.trim()));
  }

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
    final comma = isArabic(context) ? '،' : ',';
    final locationText =
        address.isNotEmpty ? address : '$area$comma ${l10n.cityDamascus}';

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Hero with the back button, and a rounded cream cap at the bottom
          // that the sheet continues from.
          SizedBox(
            height: 280,
            child: Stack(
              children: [
                Positioned.fill(
                  child: PlaceHero(
                    height: 280,
                    nameEn: place.categoryNameEn,
                    iconSize: 96,
                    image: placeImageFor(place),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 28,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppTheme.cream,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).maybePop(),
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(Icons.arrow_back, color: AppTheme.charcoal),
                            ),
                          ),
                        ),
                        const Spacer(),
                        SaveButton(placeId: place.id),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$category · $area',
                  style: const TextStyle(fontSize: 16, color: AppTheme.softText),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RatingLine(
                      place: place,
                      emptyText: l10n.noRatingsYet,
                      average: _avg,
                      count: _count,
                    ),
                    OpenStatusPill(place: place),
                    if (place.priceLevel != null)
                      _Pill(text: List.filled(place.priceLevel!, r'$').join()),
                  ],
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SectionTitle(l10n.aboutPlace),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                ],
                const SizedBox(height: 24),
                _SectionTitle(l10n.placeInfo),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.line),
                  ),
                  child: Column(
                    children: [
                      if (place.hours.isNotEmpty) ...[
                        HoursInfoRow(place: place),
                        const Divider(height: 1, color: AppTheme.line),
                      ],
                      _InfoRow(
                        icon: Icons.place_outlined,
                        label: l10n.locationLabel,
                        value: locationText,
                      ),
                      if (hasPhone) ...[
                        const Divider(height: 1, color: AppTheme.line),
                        _InfoRow(
                          icon: Icons.phone_outlined,
                          label: l10n.phoneLabel,
                          value: place.phone!,
                          ltr: true,
                        ),
                      ],
                      if (place.priceLevel != null) ...[
                        const Divider(height: 1, color: AppTheme.line),
                        _InfoRow(
                          icon: Icons.attach_money,
                          label: l10n.priceLevelLabel,
                          value: List.filled(place.priceLevel!, r'$').join(),
                          ltr: true,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 220,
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
                const SizedBox(height: 28),
                ReviewsSection(placeId: place.id, onStats: _onStats),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.line)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    onPressed: _openDirections,
                    icon: const Icon(Icons.directions),
                    label: Text(
                      l10n.directions,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                  ),
                ),
                if (hasPhone) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: _call,
                      icon: const Icon(Icons.phone_outlined),
                      label: Text(
                        l10n.callAction,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.wine,
                        side: const BorderSide(color: AppTheme.wine, width: 1.5),
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppTheme.charcoal,
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.line),
      ),
      child: Text(
        text,
        textDirection: TextDirection.ltr,
        style: const TextStyle(fontSize: 14, color: AppTheme.charcoal),
      ),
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

  /// Phone numbers and prices read left to right even in Arabic.
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppTheme.teal),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 13, color: AppTheme.softText),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  textDirection: ltr ? TextDirection.ltr : null,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
