import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/auth_state.dart';

/// The signed-in person's saved places (table `saved_places`).
///
/// [ids] holds the place ids, newest first. It is empty when signed out and
/// is reloaded whenever the signed-in person changes.
class SavedRepository {
  SavedRepository() {
    authState.user.addListener(_load);
    _load();
  }

  final ValueNotifier<List<int>> ids = ValueNotifier<List<int>>(const []);

  /// True until the first load for the current person has finished.
  final ValueNotifier<bool> loading = ValueNotifier<bool>(false);

  SupabaseClient get _client => Supabase.instance.client;

  bool isSaved(int placeId) => ids.value.contains(placeId);

  Future<void> _load() async {
    final user = authState.user.value;
    if (user == null) {
      ids.value = const [];
      return;
    }
    loading.value = true;
    try {
      List<Map<String, dynamic>> rows;
      try {
        rows = await _client
            .from('saved_places')
            .select('place_id, created_at')
            .eq('user_id', user.id)
            .order('created_at', ascending: false);
      } catch (_) {
        // Same query without the sort, in case the column is named differently.
        rows = await _client
            .from('saved_places')
            .select('place_id')
            .eq('user_id', user.id);
      }
      ids.value = [for (final r in rows) r['place_id'] as int];
    } catch (_) {
      ids.value = const [];
    } finally {
      loading.value = false;
    }
  }

  /// Reload from the server (pull to refresh, or after an error).
  Future<void> reload() => _load();

  /// Saves the place if it is not saved, removes it if it is.
  /// The list changes at once; it is put back if the server says no.
  /// Throws when the server call fails. Call only when signed in.
  Future<void> toggle(int placeId) async {
    final user = authState.user.value;
    if (user == null) return;
    final before = ids.value;
    final wasSaved = before.contains(placeId);
    ids.value = wasSaved
        ? [for (final id in before) if (id != placeId) id]
        : [placeId, ...before];
    try {
      if (wasSaved) {
        await _client
            .from('saved_places')
            .delete()
            .eq('place_id', placeId)
            .eq('user_id', user.id);
      } else {
        await _client
            .from('saved_places')
            .insert({'place_id': placeId, 'user_id': user.id});
      }
    } catch (_) {
      ids.value = before;
      rethrow;
    }
  }
}

/// The one instance the app uses.
final SavedRepository savedRepository = SavedRepository();
