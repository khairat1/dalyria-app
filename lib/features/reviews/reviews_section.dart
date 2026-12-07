import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/localized_text.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_state.dart';
import '../places/data/places_repository.dart';
import 'data/reviews_repository.dart';

const _gold = Color(0xFFB8862B);

/// "Ratings and reviews" block of the place detail (V4 screen 11):
/// average and bars, a Write/Edit button, and the list of reviews.
class ReviewsSection extends StatefulWidget {
  const ReviewsSection({super.key, required this.placeId, this.onStats});

  final int placeId;

  /// Called after every load with the average and number of ratings.
  final void Function(double average, int count)? onStats;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  List<Review>? _reviews;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
    authState.user.addListener(_onUserChanged);
  }

  @override
  void dispose() {
    authState.user.removeListener(_onUserChanged);
    super.dispose();
  }

  void _onUserChanged() => setState(() {});

  Future<void> _load() async {
    try {
      final list = await reviewsRepository.forPlace(widget.placeId);
      if (!mounted) return;
      setState(() {
        _reviews = list;
        _failed = false;
      });
      final total = list.length;
      widget.onStats?.call(
        total == 0 ? 0 : list.fold<int>(0, (s, r) => s + r.stars) / total,
        total,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  Review? get _mine {
    final id = authState.user.value?.id;
    if (id == null) return null;
    for (final r in _reviews ?? const <Review>[]) {
      if (r.userId == id) return r;
    }
    return null;
  }

  Future<void> _write() async {
    final l10n = AppLocalizations.of(context);
    final user = authState.user.value;
    if (user == null) {
      final router = GoRouter.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.signInToReview),
            action: SnackBarAction(
              label: l10n.signIn,
              onPressed: () => router.go(AppRoutes.account),
            ),
          ),
        );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final result = await showModalBottomSheet<_SheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ReviewSheet(
        placeId: widget.placeId,
        userId: user.id,
        existing: _mine,
      ),
    );
    if (result == null) return;
    // The place's average changed on the server: load it again next time.
    placesRepository.refresh();
    await _load();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result == _SheetResult.deleted ? l10n.reviewDeleted : l10n.reviewSaved,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reviews = _reviews;

    Widget body;
    if (_failed) {
      body = Center(
        child: TextButton(onPressed: _load, child: Text(l10n.retry)),
      );
    } else if (reviews == null) {
      body = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Summary(
            reviews: reviews,
            hasMine: _mine != null,
            onWrite: _write,
          ),
          if (reviews.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                l10n.noReviewsYet,
                style: const TextStyle(fontSize: 15, color: AppTheme.softText),
              ),
            ),
          for (final r in reviews) _ReviewCard(review: r),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            l10n.reviewsTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.charcoal,
            ),
          ),
        ),
        body,
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.reviews,
    required this.hasMine,
    required this.onWrite,
  });

  final List<Review> reviews;
  final bool hasMine;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = reviews.length;
    final average =
        total == 0 ? 0.0 : reviews.fold<int>(0, (s, r) => s + r.stars) / total;
    final counts = {
      for (var s = 1; s <= 5; s++) s: reviews.where((r) => r.stars == s).length,
    };
    final biggest = counts.values.fold<int>(0, (m, c) => c > m ? c : m);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    total == 0 ? '–' : average.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  _Stars(value: average.round(), size: 18),
                  const SizedBox(height: 4),
                  Text(
                    ratingsCountText(context, total),
                    style: const TextStyle(fontSize: 13, color: AppTheme.softText),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    for (var s = 5; s >= 1; s--)
                      _Bar(
                        label: '$s',
                        fraction: biggest == 0 ? 0 : counts[s]! / biggest,
                        count: counts[s]!,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onWrite,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.wine,
                side: const BorderSide(color: AppTheme.wine, width: 1.5),
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                hasMine ? l10n.editReview : l10n.writeReview,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.fraction, required this.count});

  final String label;
  final double fraction;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppTheme.softText),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 8,
              alignment: AlignmentDirectional.centerStart,
              decoration: BoxDecoration(
                color: const Color(0xFFEDE5DB),
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                widthFactor: fraction.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: _gold,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 18,
            child: Text(
              '$count',
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, color: AppTheme.softText),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value, this.size = 16});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: _gold,
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = (review.displayName == null || review.displayName!.isEmpty)
        ? l10n.anonymousUser
        : review.displayName!;
    final text = review.text;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFEDE5DB),
                child: Text(
                  String.fromCharCode(name.runes.first),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.wine,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    if (review.createdAt != null)
                      Text(
                        timeAgoText(context, review.createdAt!),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.softText,
                        ),
                      ),
                  ],
                ),
              ),
              _Stars(value: review.stars),
            ],
          ),
          if (text != null && text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(text, style: const TextStyle(fontSize: 15, height: 1.5)),
          ],
        ],
      ),
    );
  }
}

enum _SheetResult { saved, deleted }

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({
    required this.placeId,
    required this.userId,
    required this.existing,
  });

  final int placeId;
  final String userId;
  final Review? existing;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late int _stars = widget.existing?.stars ?? 0;
  late final TextEditingController _text =
      TextEditingController(text: widget.existing?.text ?? '');
  bool _busy = false;
  bool _error = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      await reviewsRepository.save(
        placeId: widget.placeId,
        userId: widget.userId,
        stars: _stars,
        text: _text.text,
      );
      if (mounted) Navigator.of(context).pop(_SheetResult.saved);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = true;
        });
      }
    }
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      await reviewsRepository.delete(
        placeId: widget.placeId,
        userId: widget.userId,
      );
      if (mounted) Navigator.of(context).pop(_SheetResult.deleted);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? l10n.writeReview : l10n.editReview,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.charcoal,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.yourRating,
              style: const TextStyle(fontSize: 14, color: AppTheme.softText),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    onPressed: _busy ? null : () => setState(() => _stars = i),
                    iconSize: 36,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
                    icon: Icon(
                      i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: _gold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _text,
              enabled: !_busy,
              maxLength: 500,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.reviewHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (_error)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.genericError,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_busy || _stars == 0) ? null : _submit,
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 50)),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(
                        l10n.submitReview,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            if (widget.existing != null)
              Center(
                child: TextButton(
                  onPressed: _busy ? null : _delete,
                  child: Text(
                    l10n.deleteReview,
                    style: const TextStyle(color: AppTheme.wine),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "47 ratings" / "٤٧ تقييم".
String ratingsCountText(BuildContext context, int n) {
  if (isArabic(context)) {
    if (n == 0) return 'لا تقييمات';
    if (n == 1) return 'تقييم واحد';
    if (n == 2) return 'تقييمان';
    if (n <= 10) return '$n تقييمات';
    return '$n تقييماً';
  }
  return n == 1 ? '1 rating' : '$n ratings';
}

/// "3 days ago" / "قبل ٣ أيام".
String timeAgoText(BuildContext context, DateTime time) {
  final days = DateTime.now().difference(time).inDays;
  final ar = isArabic(context);
  if (days < 1) return ar ? 'اليوم' : 'Today';
  if (days < 7) {
    return ar
        ? 'قبل ${_arUnit(days, 'يوم', 'يومين', 'أيام', 'يوماً')}'
        : (days == 1 ? '1 day ago' : '$days days ago');
  }
  if (days < 30) {
    final w = days ~/ 7;
    return ar
        ? 'قبل ${_arUnit(w, 'أسبوع', 'أسبوعين', 'أسابيع', 'أسبوعاً')}'
        : (w == 1 ? '1 week ago' : '$w weeks ago');
  }
  if (days < 365) {
    final m = days ~/ 30;
    return ar
        ? 'قبل ${_arUnit(m, 'شهر', 'شهرين', 'أشهر', 'شهراً')}'
        : (m == 1 ? '1 month ago' : '$m months ago');
  }
  final y = days ~/ 365;
  return ar
      ? 'قبل ${_arUnit(y, 'سنة', 'سنتين', 'سنوات', 'سنة')}'
      : (y == 1 ? '1 year ago' : '$y years ago');
}

String _arUnit(int n, String one, String two, String few, String many) {
  if (n == 1) return one;
  if (n == 2) return two;
  if (n <= 10) return '$n $few';
  return '$n $many';
}
