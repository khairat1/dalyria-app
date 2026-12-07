import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/localized_text.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../places/data/catalog.dart';
import '../places/data/discover_filters.dart';
import '../places/data/places_repository.dart';
import '../places/widgets/area_picker_sheet.dart';
import '../reviews/data/reviews_repository.dart';
import '../saved/data/saved_repository.dart';
import '../setup_check/setup_check_screen.dart';
import 'auth_state.dart';
import 'data/auth_service.dart';

/// The Account tab (V4 14 / 15): profile and numbers when signed in, a Google
/// sign-in card when signed out, then Preferences, Support and Sign out.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _auth = AuthService(Supabase.instance.client);
  bool _busy = false;
  Catalog? _catalog;
  int _ratingsCount = 0;

  @override
  void initState() {
    super.initState();
    placesRepository.catalog().then((c) {
      if (mounted) setState(() => _catalog = c);
    }).catchError((Object _) {});
    authState.user.addListener(_loadRatingsCount);
    reviewsRepository.version.addListener(_loadRatingsCount);
    _loadRatingsCount();
  }

  @override
  void dispose() {
    authState.user.removeListener(_loadRatingsCount);
    reviewsRepository.version.removeListener(_loadRatingsCount);
    super.dispose();
  }

  Future<void> _loadRatingsCount() async {
    final user = authState.user.value;
    if (user == null) {
      if (mounted) setState(() => _ratingsCount = 0);
      return;
    }
    try {
      final n = await reviewsRepository.countForUser(user.id);
      if (mounted) setState(() => _ratingsCount = n);
    } catch (_) {}
  }

  Future<void> _signIn() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await _auth.signInWithGoogle();
    } catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${l10n.signInFailed}\n$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    try {
      await _auth.signOut();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickLanguage() async {
    final l10n = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.languageLabel,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
              ),
            ),
            for (final entry in const {'ar': 'العربية', 'en': 'English'}.entries)
              ListTile(
                title: Text(entry.value),
                trailing: current == entry.key
                    ? const Icon(Icons.check, color: AppTheme.wine)
                    : null,
                onTap: () => Navigator.of(context).pop(entry.key),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (chosen != null) appSettings.setLocale(Locale(chosen));
  }

  Future<void> _pickDefaultArea() async {
    final catalog = _catalog;
    if (catalog == null) return;
    await showAreaPicker(context, catalog);
    // The picker sets the area Home and Discover use; keep it as the default.
    appSettings.setDefaultArea(discoverFilters.areaId.value);
  }

  void _showAbout() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.appName),
        content: Text(l10n.aboutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ar = isArabic(context);

    String areaName() {
      final id = appSettings.defaultAreaId.value;
      final area = id == null ? null : _catalog?.areaById(id);
      return area == null
          ? l10n.allAreas
          : pickText(context, area.nameAr, area.nameEn);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text(
              l10n.navProfile,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppTheme.charcoal,
              ),
            ),
            const SizedBox(height: 20),
            ValueListenableBuilder(
              valueListenable: authState.user,
              builder: (context, user, _) {
                if (user == null) {
                  return _SignedOutCard(busy: _busy, onSignIn: _signIn);
                }
                return Column(
                  children: [
                    _ProfileHeader(user: user),
                    const SizedBox(height: 16),
                    _StatsCard(ratingsCount: _ratingsCount),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            _SectionLabel(l10n.preferencesTitle),
            // Rebuilds when the switch or the default area change.
            ListenableBuilder(
              listenable: Listenable.merge([
                appSettings.notifications,
                appSettings.defaultAreaId,
              ]),
              builder: (context, child) => _Group(
                children: [
                  _Row(
                    icon: Icons.language,
                    label: l10n.languageLabel,
                    value: ar ? 'العربية' : 'English',
                    chevron: true,
                    onTap: _pickLanguage,
                  ),
                  _Row(
                    icon: Icons.notifications_none,
                    label: l10n.notificationsLabel,
                    trailing: Switch(
                      value: appSettings.notifications.value,
                      onChanged: appSettings.setNotifications,
                      activeTrackColor: AppTheme.teal,
                      thumbColor: const WidgetStatePropertyAll(Colors.white),
                    ),
                  ),
                  _Row(
                    icon: Icons.place_outlined,
                    label: l10n.defaultAreaLabel,
                    value: areaName(),
                    chevron: true,
                    onTap: _pickDefaultArea,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel(l10n.supportTitle),
            _Group(
              children: [
                _Row(
                  icon: Icons.info_outline,
                  label: l10n.aboutApp,
                  value: '1.0',
                  chevron: true,
                  onTap: _showAbout,
                ),
                _Row(
                  icon: Icons.build_outlined,
                  label: l10n.setupCheck,
                  chevron: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SetupCheckScreen(),
                    ),
                  ),
                ),
              ],
            ),
            ValueListenableBuilder(
              valueListenable: authState.user,
              builder: (context, user, _) {
                if (user == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _Group(
                    children: [
                      _Row(
                        icon: Icons.logout,
                        iconColor: AppTheme.wine,
                        label: l10n.signOut,
                        labelColor: AppTheme.wine,
                        onTap: _busy ? null : _signOut,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedOutCard extends StatelessWidget {
  const _SignedOutCard({required this.busy, required this.onSignIn});

  final bool busy;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const _Avatar(size: 76),
          const SizedBox(height: 16),
          Text(
            l10n.welcomeTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.signInPrompt,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppTheme.softText,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: busy ? null : onSignIn,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.charcoal,
                side: const BorderSide(color: AppTheme.line),
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'G',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.teal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.continueWithGoogle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final name = (meta['full_name'] ?? meta['name'] ?? '').toString().trim();
    final avatarUrl = (meta['avatar_url'] ?? meta['picture'])?.toString();
    final email = user.email ?? '';
    return Row(
      children: [
        _Avatar(size: 76, imageUrl: avatarUrl, initial: name),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? l10n.anonymousUser : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                ),
              ),
              if (email.isNotEmpty)
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 14, color: AppTheme.softText),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.ratingsCount});

  final int ratingsCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: _cardDecoration().copyWith(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: ValueListenableBuilder<List<int>>(
              valueListenable: savedRepository.ids,
              builder: (context, ids, _) =>
                  _Stat(value: '${ids.length}', label: l10n.savedStat),
            ),
          ),
          Container(width: 1, height: 36, color: AppTheme.line),
          Expanded(
            child: _Stat(value: '$ratingsCount', label: l10n.ratingsStat),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppTheme.charcoal,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppTheme.softText),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: AppTheme.line),
    );

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size, this.imageUrl, this.initial = ''});

  final double size;
  final String? imageUrl;
  final String initial;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      child = ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => _fallback(),
        ),
      );
    } else {
      child = _fallback();
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.sand, width: 3),
      ),
      child: child,
    );
  }

  Widget _fallback() {
    final trimmed = initial.trim();
    return Center(
      child: trimmed.isEmpty
          ? Icon(Icons.person_outline, size: size * 0.5, color: AppTheme.wine)
          : Text(
              String.fromCharCode(trimmed.runes.first),
              style: TextStyle(
                fontSize: size * 0.4,
                fontWeight: FontWeight.w700,
                color: AppTheme.wine,
              ),
            ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: AppTheme.softText),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration().copyWith(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppTheme.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.value,
    this.trailing,
    this.chevron = false,
    this.onTap,
    this.iconColor = AppTheme.teal,
    this.labelColor = AppTheme.charcoal,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;
  final Color iconColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: trailing == null ? 16 : 8,
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: labelColor == AppTheme.wine
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: labelColor,
                ),
              ),
            ),
            if (value != null)
              Flexible(
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, color: AppTheme.softText),
                ),
              ),
            ?trailing,
            if (chevron)
              const Icon(Icons.chevron_right, color: AppTheme.softText),
          ],
        ),
      ),
    );
  }
}
