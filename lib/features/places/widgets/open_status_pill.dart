import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/models.dart';

const _openGreen = Color(0xFF2E7D4F);

/// Small pill: green "Open now" or grey "Closed". Shows nothing when the
/// place has no opening hours.
class OpenStatusPill extends StatelessWidget {
  const OpenStatusPill({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final status = place.openStatus;
    if (status == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final color = status.isOpen ? _openGreen : AppTheme.softText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: status.isOpen ? const Color(0xFFEEF6F1) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: status.isOpen ? const Color(0xFFCFE5D8) : AppTheme.line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.isOpen ? l10n.openNow : l10n.closedNow,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
