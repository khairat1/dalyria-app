import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../data/saved_repository.dart';

/// Round white bookmark button. Filled wine when the place is saved.
/// When nobody is signed in it offers to go to the Account tab.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.placeId, this.plain = false});

  final int placeId;

  /// Just the icon, without the round white button (inside list cards).
  final bool plain;

  Future<void> _onTap(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    if (!authState.isSignedIn) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.signInToSave),
            action: SnackBarAction(
              label: l10n.signIn,
              onPressed: () => router.go(AppRoutes.account),
            ),
          ),
        );
      return;
    }
    try {
      await savedRepository.toggle(placeId);
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<int>>(
      valueListenable: savedRepository.ids,
      builder: (context, ids, _) {
        final saved = ids.contains(placeId);
        if (plain) {
          return IconButton(
            onPressed: () => _onTap(context),
            icon: Icon(
              saved ? Icons.bookmark : Icons.bookmark_border,
              color: AppTheme.wine,
            ),
          );
        }
        return Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _onTap(context),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                color: saved ? AppTheme.wine : AppTheme.charcoal,
              ),
            ),
          ),
        );
      },
    );
  }
}
