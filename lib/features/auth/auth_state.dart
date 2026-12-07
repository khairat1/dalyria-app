import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Who is signed in, as something screens can listen to.
///
/// [user] is null when nobody is signed in. It changes only when the person
/// signs in or out (not on every token refresh).
class AuthState {
  AuthState._() {
    final auth = Supabase.instance.client.auth;
    user = ValueNotifier<User?>(auth.currentUser);
    auth.onAuthStateChange.listen((change) {
      final next = change.session?.user;
      if (next?.id == user.value?.id) return;
      user.value = next;
    });
  }

  late final ValueNotifier<User?> user;

  bool get isSignedIn => user.value != null;
}

/// The one instance. Created on first use, after Supabase.initialize.
final AuthState authState = AuthState._();
