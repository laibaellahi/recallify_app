import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

/// Watches Firebase auth state.
/// - Not logged in → LoginScreen
/// - Logged in     → HomeShell
///
/// Per-user Hive box loading no longer happens here — it's handled inside
/// `flashcardProvider` itself (see flashcard_provider.dart), which reads
/// the signed-in uid directly from `authStateProvider`. That removes the
/// need for a nested `ProviderScope` override, which used to break any
/// screen reached via `Navigator.push` (e.g. AddEditScreen).
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const SplashScreen(),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Auth error: $e')),
      ),
      data: (user) => user == null ? const LoginScreen() : const HomeShell(),
    );
  }
}