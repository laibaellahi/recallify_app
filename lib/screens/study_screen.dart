import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';
import '../widgets/flip_card_widget.dart';
import 'add_edit_screen.dart';

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(flashcardProvider);

    return cardsAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Study')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Study')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load flashcards: $e'),
          ),
        ),
      ),
      data: (cards) => _StudyScaffold(cards: cards),
    );
  }
}

class _StudyScaffold extends ConsumerWidget {
  final List<Flashcard> cards;
  const _StudyScaffold({required this.cards});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Study')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.style_outlined,
                    size: 64, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 16),
                Text('No flashcards yet',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Go to the Manage tab to add your first flashcard.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final index = ref.watch(currentCardIndexProvider);
    final showAnswer = ref.watch(showAnswerProvider);

    // Keep index in bounds if cards were deleted while studying
    final safeIndex = index.clamp(0, cards.length - 1);
    if (safeIndex != index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(currentCardIndexProvider.notifier).state = safeIndex;
      });
    }

    final card = cards[safeIndex];

    void goTo(int i) {
      ref.read(currentCardIndexProvider.notifier).state = i;
      ref.read(showAnswerProvider.notifier).state = false;
    }

    void toggleAnswer() =>
        ref.read(showAnswerProvider.notifier).state = !showAnswer;

    return Scaffold(
      appBar: AppBar(
        title: Text('Card ${safeIndex + 1} of ${cards.length}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AddEditScreen(existingCard: card)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (safeIndex + 1) / cards.length,
                minHeight: 6,
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                card.category,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 16),

            // Flip card — tap to flip
            Expanded(
              child: GestureDetector(
                onTap: toggleAnswer,
                child: FlipCard(
                  showBack: showAnswer,
                  front: _CardFace(
                    label: 'QUESTION',
                    text: card.question,
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  back: _CardFace(
                    label: 'ANSWER',
                    text: card.answer,
                    color: Theme.of(context).colorScheme.secondaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Show/hide answer button
            FilledButton.icon(
              onPressed: toggleAnswer,
              icon: Icon(showAnswer
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined),
              label: Text(showAnswer ? 'Hide Answer' : 'Show Answer'),
            ),
            const SizedBox(height: 20),

            // Previous / Next navigation
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        safeIndex > 0 ? () => goTo(safeIndex - 1) : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: safeIndex < cards.length - 1
                        ? () => goTo(safeIndex + 1)
                        : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  final String label;
  final String text;
  final Color color;

  const _CardFace({
    required this.label,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}