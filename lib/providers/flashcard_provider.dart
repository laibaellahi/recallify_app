import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/flashcard.dart';
import 'auth_provider.dart';

// ---------------------------------------------------------------------------
// 1. Per-user box opener
//    Opens (or reuses) a Hive box named after the logged-in user's UID so
//    each account's flashcards stay isolated on a shared device.
// ---------------------------------------------------------------------------

String _boxName(String uid) => 'flashcards_$uid';

final flashcardBoxProvider =
    FutureProvider.family<Box<Flashcard>, String>((ref, uid) async {
  final name = _boxName(uid);
  if (Hive.isBoxOpen(name)) return Hive.box<Flashcard>(name);
  return Hive.openBox<Flashcard>(name);
});

// ---------------------------------------------------------------------------
// 2. Current-user box
//
//    KEY FIX: this now resolves the uid itself, by watching
//    `authStateProvider`, instead of requiring a `ProviderScope` override
//    injected deep inside AuthGate.
//
//    The old override-based approach broke as soon as a screen was reached
//    via `Navigator.push` (e.g. AddEditScreen): pushed routes live as
//    SIBLINGS of AuthGate's subtree at the Navigator/Overlay level, not as
//    descendants of it, so they never saw the override and reading
//    `currentUserBoxProvider` threw `UnimplementedError` there — silently,
//    since it happened inside an async button handler with no visible
//    error UI. That's why "Add Flashcard" looked like it did nothing.
//
//    A provider that derives its own uid works correctly from ANY screen,
//    regardless of where it sits in the navigation stack.
// ---------------------------------------------------------------------------

final currentUserBoxProvider = FutureProvider<Box<Flashcard>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    throw StateError('currentUserBoxProvider read while signed out.');
  }
  return ref.watch(flashcardBoxProvider(user.uid).future);
});

// ---------------------------------------------------------------------------
// 3. Flashcard state — AsyncNotifier so it can await the box being opened
//    instead of requiring a ready-made synchronous Box up front.
// ---------------------------------------------------------------------------

class FlashcardNotifier extends AsyncNotifier<List<Flashcard>> {
  final _uuid = const Uuid();
  Box<Flashcard>? _box;

  @override
  Future<List<Flashcard>> build() async {
    final box = await ref.watch(currentUserBoxProvider.future);
    _box = box;
    return box.values.toList();
  }

  void _refresh() {
    final box = _box;
    if (box == null) return;
    state = AsyncData(box.values.toList());
  }

  Future<void> addFlashcard({
    required String question,
    required String answer,
    String category = 'General',
  }) async {
    final box = _box;
    if (box == null) return; // box not ready yet — nothing to write to
    final card = Flashcard(
      id: _uuid.v4(),
      question: question.trim(),
      answer: answer.trim(),
      category: category.trim().isEmpty ? 'General' : category.trim(),
    );
    await box.put(card.id, card);
    _refresh();
  }

  Future<void> updateFlashcard(
    String id, {
    required String question,
    required String answer,
    required String category,
  }) async {
    final box = _box;
    if (box == null) return;
    final card = box.get(id);
    if (card == null) return;
    card.question = question.trim();
    card.answer = answer.trim();
    card.category = category.trim().isEmpty ? 'General' : category.trim();
    await card.save();
    _refresh();
  }

  Future<void> deleteFlashcard(String id) async {
    final box = _box;
    if (box == null) return;
    await box.delete(id);
    _refresh();
  }
}

final flashcardProvider =
    AsyncNotifierProvider<FlashcardNotifier, List<Flashcard>>(
  FlashcardNotifier.new,
);

// ---------------------------------------------------------------------------
// 4. Study-screen UI state — plain, unscoped StateProviders. No
//    `dependencies:` declaration needed anymore since nothing here relies
//    on a ProviderScope override.
// ---------------------------------------------------------------------------

/// Which card index is currently shown in the study screen.
final currentCardIndexProvider = StateProvider<int>((ref) => 0);

/// Whether the answer side of the current card is visible.
final showAnswerProvider = StateProvider<bool>((ref) => false);