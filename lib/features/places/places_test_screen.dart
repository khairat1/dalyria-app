import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_theme.dart';

/// TEMPORARY test screen (7 Dec 2026). It only proves that the app can read
/// places from Supabase with the publishable key (RLS + grants + joins).
/// It is replaced by the real Discover screen. Texts are not localized on
/// purpose, because the screen is thrown away.
class PlacesTestScreen extends StatefulWidget {
  const PlacesTestScreen({super.key});

  @override
  State<PlacesTestScreen> createState() => _PlacesTestScreenState();
}

class _PlacesTestScreenState extends State<PlacesTestScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() {
    // One request: each place with its category and area names.
    return Supabase.instance.client
        .from('places')
        .select('name_ar, name_en, latitude, longitude, categories(name_ar), areas(name_ar)')
        .order('id');
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Could not load places',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoal,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${snapshot.error}',
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _reload,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final places = snapshot.data ?? const [];
            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Test: ${places.length} places from Supabase',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.charcoal,
                    ),
                  ),
                ),
                for (final p in places) _PlaceTile(place: p),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({required this.place});

  final Map<String, dynamic> place;

  @override
  Widget build(BuildContext context) {
    final category = (place['categories'] as Map?)?['name_ar'] ?? '';
    final area = (place['areas'] as Map?)?['name_ar'] ?? '';
    final lat = (place['latitude'] as num).toStringAsFixed(5);
    final lng = (place['longitude'] as num).toStringAsFixed(5);
    return ListTile(
      title: Text('${place['name_ar']}'),
      subtitle: Text('$category · $area\n$lat, $lng'),
      isThreeLine: true,
    );
  }
}
