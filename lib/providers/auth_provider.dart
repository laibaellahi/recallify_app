import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Emits the current Firebase user, or null when signed out.
///
/// Uses `userChanges()` rather than `authStateChanges()`: the latter only
/// fires on sign-in/sign-out, so a displayName set right after signup
/// (via updateDisplayName) would never reach listeners like HomeShell.
/// `userChanges()` re-emits on profile updates too (name, photo, email,
/// verification status), so the UI always reflects the latest user data.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).userChanges;
});

