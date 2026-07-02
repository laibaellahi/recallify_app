import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  final Flashcard? existingCard;
  const AddEditScreen({super.key, this.existingCard});

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionCtrl;
  late final TextEditingController _answerCtrl;
  late final TextEditingController _categoryCtrl;

  bool get _isEditing => widget.existingCard != null;

  @override
  void initState() {
    super.initState();
    _questionCtrl =
        TextEditingController(text: widget.existingCard?.question ?? '');
    _answerCtrl =
        TextEditingController(text: widget.existingCard?.answer ?? '');
    _categoryCtrl =
        TextEditingController(text: widget.existingCard?.category ?? '');
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _answerCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(flashcardProvider.notifier);
    if (_isEditing) {
      await notifier.updateFlashcard(
        widget.existingCard!.id,
        question: _questionCtrl.text,
        answer: _answerCtrl.text,
        category: _categoryCtrl.text,
      );
    } else {
      await notifier.addFlashcard(
        question: _questionCtrl.text,
        answer: _answerCtrl.text,
        category: _categoryCtrl.text,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete flashcard?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await ref
          .read(flashcardProvider.notifier)
          .deleteFlashcard(widget.existingCard!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Flashcard' : 'New Flashcard'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _questionCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Question',
                hintText: 'e.g. What is a widget in Flutter?',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Question is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _answerCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Answer',
                hintText: 'e.g. A building block of the UI',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Answer is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'Category (optional)',
                hintText: 'e.g. Flutter Basics',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Text(_isEditing ? 'Save Changes' : 'Add Flashcard'),
            ),
          ],
        ),
      ),
    );
  }
}
