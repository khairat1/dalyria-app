import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// One rating with its optional text, as shown on the place detail.
class Review {
  const Review({
    required this.userId,
    required this.stars,
    required this.text,
    required this.createdAt,
    required this.displayName,
  });

  final String userId;
  final int stars;
  final String? text;
  final DateTime? createdAt;
  final String? displayName;
}

/// Reads and writes the `ratings` table. The database keeps the place's
/// average and count up to date by itself (trigger).
class ReviewsRepository {
  /// Goes up after every save or delete, so other screens can reload.
  final ValueNotifier<int> version = ValueNotifier<int>(0);

  SupabaseClient get _client => Supabase.instance.client;

  Future<List<Review>> forPlace(int placeId) async {
    List<Map<String, dynamic>> rows;
    try {
      rows = await _client
          .from('ratings')
          .select('user_id, stars, review_text, created_at')
          .eq('place_id', placeId)
          .order('created_at', ascending: false);
    } catch (_) {
      rows = await _client
          .from('ratings')
          .select('user_id, stars, review_text')
          .eq('place_id', placeId);
    }

    // Names come from `profiles` (public columns only).
    final names = <String, String>{};
    final userIds = {for (final r in rows) r['user_id'] as String}.toList();
    if (userIds.isNotEmpty) {
      try {
        final profiles = await _client
            .from('profiles')
            .select('id, display_name')
            .inFilter('id', userIds);
        for (final p in profiles) {
          final name = (p['display_name'] as String?)?.trim();
          if (name != null && name.isNotEmpty) names[p['id'] as String] = name;
        }
      } catch (_) {
        // Reviews still show, without names.
      }
    }

    return [
      for (final r in rows)
        Review(
          userId: r['user_id'] as String,
          stars: (r['stars'] as num).toInt(),
          text: (r['review_text'] as String?)?.trim(),
          createdAt: DateTime.tryParse('${r['created_at'] ?? ''}'),
          displayName: names[r['user_id'] as String],
        ),
    ];
  }

  /// Creates the person's rating, or changes it if they already rated.
  Future<void> save({
    required int placeId,
    required String userId,
    required int stars,
    required String? text,
  }) async {
    final cleaned = (text == null || text.trim().isEmpty) ? null : text.trim();
    final existing = await _client
        .from('ratings')
        .select('stars')
        .eq('place_id', placeId)
        .eq('user_id', userId)
        .maybeSingle();
    if (existing == null) {
      await _client.from('ratings').insert({
        'place_id': placeId,
        'user_id': userId,
        'stars': stars,
        'review_text': cleaned,
      });
      version.value++;
    } else {
      await _client
          .from('ratings')
          .update({'stars': stars, 'review_text': cleaned})
          .eq('place_id', placeId)
          .eq('user_id', userId);
      version.value++;
    }
  }

  Future<void> delete({required int placeId, required String userId}) async {
    await _client
        .from('ratings')
        .delete()
        .eq('place_id', placeId)
        .eq('user_id', userId);
    version.value++;
  }

  /// How many places this person has rated.
  Future<int> countForUser(String userId) async {
    final rows =
        await _client.from('ratings').select('place_id').eq('user_id', userId);
    return rows.length;
  }
}

final ReviewsRepository reviewsRepository = ReviewsRepository();
