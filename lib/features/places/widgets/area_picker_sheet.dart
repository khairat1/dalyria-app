import 'package:material_ui/material_ui.dart';

import '../../../core/localized_text.dart';
import '../../../core/search/normalize_search.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dalyria_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../data/catalog.dart';
import '../data/discover_filters.dart';
import '../data/models.dart';

/// Opens the area picker as a bottom sheet.
Future<void> showAreaPicker(BuildContext context, Catalog catalog) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.cream,
    builder: (context) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: AreaPickerSheet(catalog: catalog),
    ),
  );
}

/// Order: search, All Areas, Popular Areas (chips), districts with their
/// neighborhoods, Other Areas. Only areas that contain places are listed.
/// Picking an area from the chips or from the list sets the same id.
class AreaPickerSheet extends StatefulWidget {
  const AreaPickerSheet({super.key, required this.catalog});

  final Catalog catalog;

  @override
  State<AreaPickerSheet> createState() => _AreaPickerSheetState();
}

class _AreaPickerSheetState extends State<AreaPickerSheet> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int? areaId) {
    discoverFilters.areaId.value = areaId;
    Navigator.of(context).pop();
  }

  String _name(Area a) => pickText(context, a.nameAr, a.nameEn);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = discoverFilters.areaId.value;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            l10n.chooseArea,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.charcoal,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            controller: _controller,
            onChanged: (value) => setState(() => _query = normalizeSearch(value)),
            decoration: InputDecoration(
              hintText: l10n.searchAreaHint,
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.line),
              ),
            ),
          ),
        ),
        Expanded(
          child: _query.isEmpty
              ? _buildBrowse(l10n, selected)
              : _buildSearchResults(l10n, selected),
        ),
      ],
    );
  }

  /// While typing: one flat list of matching areas.
  Widget _buildSearchResults(AppLocalizations l10n, int? selected) {
    final matches = widget.catalog.areas
        .where((a) => a.searchText.contains(_query))
        .toList()
      ..sort((a, b) => a.nameAr.compareTo(b.nameAr));
    if (matches.isEmpty) {
      return Center(
        child: Text(
          l10n.noAreasFound,
          style: const TextStyle(color: AppTheme.softText),
        ),
      );
    }
    return ListView(
      children: [for (final a in matches) _areaTile(a, selected)],
    );
  }

  Widget _buildBrowse(AppLocalizations l10n, int? selected) {
    final catalog = widget.catalog;
    final popular = catalog.popularAreas;
    final others = catalog.otherAreas;

    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.map_outlined, color: AppTheme.wine),
          title: Text(l10n.allAreas),
          trailing: selected == null
              ? const Icon(Icons.check, color: AppTheme.wine)
              : null,
          onTap: () => _select(null),
        ),
        if (popular.isNotEmpty) ...[
          _sectionHeader(l10n.popularAreas),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // Wrap = chips go to the next line, no horizontal scrolling.
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in popular)
                  DalyriaChip(
                    label: _name(a),
                    selected: selected == a.id,
                    onTap: () => _select(a.id),
                  ),
              ],
            ),
          ),
        ],
        for (final d in catalog.districts) _districtTile(d, selected),
        if (others.isNotEmpty) ...[
          _sectionHeader(l10n.otherAreas),
          for (final a in others) _areaTile(a, selected),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _sectionHeader(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppTheme.softText,
          ),
        ),
      );

  Widget _areaTile(Area a, int? selected) => ListTile(
        leading: const Icon(Icons.place_outlined, color: AppTheme.teal),
        title: Text(_name(a)),
        trailing: selected == a.id
            ? const Icon(Icons.check, color: AppTheme.wine)
            : Text('${a.placesCount}'),
        onTap: () => _select(a.id),
      );

  /// A district that has neighborhoods with places expands; the first row
  /// inside selects the whole district.
  Widget _districtTile(Area district, int? selected) {
    final children = widget.catalog.childrenOf(district.id);
    if (children.isEmpty) return _areaTile(district, selected);

    final insideSelected =
        selected == district.id || children.any((c) => c.id == selected);
    return ExpansionTile(
      initiallyExpanded: insideSelected,
      title: Text(_name(district)),
      children: [
        _areaTile(district, selected),
        for (final c in children)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: _areaTile(c, selected),
          ),
      ],
    );
  }
}
