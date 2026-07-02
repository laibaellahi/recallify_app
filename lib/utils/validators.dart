/// Centralized form validation + friendly error mapping for Auth screens.
/// Keeping this separate from the widgets keeps SignupScreen/LoginScreen
/// clean and makes the rules reusable/testable.
// NOTE (see auth_service.dart): createUserWithEmailAndPassword() fires
// authStateChanges() immediately, before updateDisplayName() finishes.
// If HomeShell reads user.displayName right after signup and your
// auth_provider.dart uses `authStateChanges()`, the name may show blank
// because that stream does NOT re-emit on later profile updates.
// Fix: either call `await credential.user?.reload();` after
// updateDisplayName in AuthService.signUp, or switch the stream your
// auth provider listens to from `authStateChanges()` to `userChanges()`
// (the latter DOES re-emit on displayName/photo/email changes).

class Validators {
  Validators._();

  static final RegExp _emailRegex =
      RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');

  static final RegExp _nameRegex = RegExp(r"^[a-zA-Z\s\.'-]{2,50}$");

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Name is required';
    if (v.length < 2) return 'Name is too short';
    if (!_nameRegex.hasMatch(v)) return 'Enter a valid name';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(v)) {
      return 'Add at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(v)) {
      return 'Add at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add at least one number';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  /// 0-4 strength score, used to drive a small visual strength meter.
  static int passwordStrength(String value) {
    int score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(value)) score++;
    if (RegExp(r'[0-9]').hasMatch(value)) score++;
    if (RegExp(r'[!@#\$&*~%^()_\-+=]').hasMatch(value)) score++;
    return score;
  }

  /// Converts raw Firebase/Auth exception text into a specific, friendly
  /// message instead of a generic "something went wrong" — this alone
  /// often reveals what's actually failing during signup.
  static String friendlyAuthError(Object error) {
    final raw = error.toString().toLowerCase();
    if (raw.contains('email-already-in-use') ||
        raw.contains('already in use')) {
      return 'That email is already registered. Try logging in instead.';
    }
    if (raw.contains('invalid-email')) {
      return 'That email address looks invalid.';
    }
    if (raw.contains('weak-password')) {
      return 'That password is too weak. Try a longer, stronger one.';
    }
    if (raw.contains('user-not-found') ||
        raw.contains('wrong-password') ||
        raw.contains('invalid-credential')) {
      return 'Incorrect email or password.';
    }
    if (raw.contains('too-many-requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (raw.contains('network')) {
      return 'Network error. Check your internet connection and try again.';
    }
    if (raw.contains('permission-denied')) {
      return 'Could not save your profile. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}