import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The app's own chip: white with a thin border, wine when selected.
class DalyriaChip extends StatelessWidget {
  const DalyriaChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : AppTheme.charcoal;
    return Material(
      color: selected ? AppTheme.wine : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppTheme.wine : AppTheme.line),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
