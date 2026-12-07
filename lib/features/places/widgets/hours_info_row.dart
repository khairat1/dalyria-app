import 'package:material_ui/material_ui.dart';

import '../../../core/localized_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/hours.dart';
import '../data/models.dart';

const _openGreen = Color(0xFF2E7D4F);

const _daysAr = [
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
];
const _daysEn = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

/// The "Opening hours" row of the info card: status and today's hours, and
/// a tap opens the whole week.
class HoursInfoRow extends StatefulWidget {
  const HoursInfoRow({super.key, required this.place});

  final Place place;

  @override
  State<HoursInfoRow> createState() => _HoursInfoRowState();
}

class _HoursInfoRowState extends State<HoursInfoRow> {
  bool _expanded = false;

  /// "10:00 AM – 11:00 PM", "Closed", or two periods joined by " / ".
  String _dayText(bool ar, int day) {
    final periods = widget.place.hours.where((h) => h.day == day).toList()
      ..sort((a, b) => (a.opens ?? 0).compareTo(b.opens ?? 0));
    if (periods.isEmpty || periods.every((p) => p.closed)) {
      return ar ? 'مغلق' : 'Closed';
    }
    return periods
        .where((p) => !p.closed && p.opens != null && p.closes != null)
        .map((p) =>
            '${formatMinutes(p.opens!, ar: ar)} – ${formatMinutes(p.closes!, ar: ar)}')
        .join(' / ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ar = isArabic(context);
    final place = widget.place;
    final status = place.openStatus;
    if (status == null) return const SizedBox.shrink();

    final now = damascusNow();
    final today = now.weekday % 7;
    final allSame = {for (var d = 0; d < 7; d++) _dayText(ar, d)}.length == 1;
    final summary = allSame
        ? '${ar ? 'كل الأيام' : 'Every day'} ${_dayText(ar, today)}'
        : '${(ar ? _daysAr : _daysEn)[today]}: ${_dayText(ar, today)}';

    final statusText = status.isOpen
        ? (ar
            ? 'مفتوح الآن · يغلق ${formatMinutes(status.closesAt!, ar: true)}'
            : 'Open now · closes ${formatMinutes(status.closesAt!, ar: false)}')
        : l10n.closedNow;

    return InkWell(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.access_time, size: 22, color: AppTheme.teal),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.hoursLabel,
                    style: const TextStyle(fontSize: 13, color: AppTheme.softText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: status.isOpen ? _openGreen : AppTheme.charcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    summary,
                    style: const TextStyle(fontSize: 13, color: AppTheme.softText),
                  ),
                  if (_expanded) ...[
                    const SizedBox(height: 10),
                    for (var i = 0; i < 7; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 90,
                              child: Text(
                                (ar ? _daysAr : _daysEn)[i],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                      i == today ? FontWeight.w700 : FontWeight.w400,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                _dayText(ar, i),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                      i == today ? FontWeight.w700 : FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              color: AppTheme.softText,
            ),
          ],
        ),
      ),
    );
  }
}
