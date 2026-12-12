import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/busy_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_view.dart';
import 'library_entry.dart';
import 'library_model.dart';
import 'progress_rules.dart';
import 'widgets/progress_fields.dart';

/// Edit the shelf, pages, rating and notes of one library book.
class ReadingProgressScreen extends StatefulWidget {
  const ReadingProgressScreen({super.key, required this.entry});

  final LibraryEntry entry;

  @override
  State<ReadingProgressScreen> createState() => _ReadingProgressScreenState();
}

class _ReadingProgressScreenState extends State<ReadingProgressScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _current = TextEditingController(
    text: '${widget.entry.currentPage}',
  );
  late final _total = TextEditingController(
    text: widget.entry.totalPages?.toString() ?? '',
  );
  late final _notes = TextEditingController(text: widget.entry.notes ?? '');
  late ReadingStatus _status = widget.entry.status;
  late int? _rating = widget.entry.rating;
  bool _dirty = false;

  @override
  void dispose() {
    _current.dispose();
    _total.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  void _setStatus(ReadingStatus status) {
    setState(() {
      _status = status;
      _dirty = true;
      // A finished book with a known total has every page read.
      if (status == ReadingStatus.finished && _total.text.trim().isNotEmpty) {
        _current.text = _total.text.trim();
      }
    });
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final updated = ProgressRules.apply(
      widget.entry,
      status: _status,
      currentPage: ProgressRules.parse(_current.text) ?? 0,
      totalPages: ProgressRules.parse(_total.text),
      rating: _rating,
      notes: _notes.text,
      today: DateTime.now(),
    );
    final error = await context.read<LibraryModel>().update(updated);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ErrorView.messageFor(error))));
      return;
    }
    setState(() => _dirty = false);
    Navigator.pop(context, updated);
  }

  Future<void> _confirmLeave() async {
    final leave = await ConfirmDialog.show(
      context,
      title: 'Discard changes?',
      message: 'Your edits to this book are not saved.',
      confirmLabel: 'Discard',
    );
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select<LibraryModel, bool>((m) => m.isSaving);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Reading progress')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _changed,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                widget.entry.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              StatusPicker(status: _status, onChanged: _setStatus),
              const SizedBox(height: 20),
              PageFields(current: _current, total: _total, status: _status),
              const SizedBox(height: 20),
              RatingField(
                key: ValueKey(_status),
                initial: _rating,
                status: _status,
                onChanged: (value) => setState(() {
                  _rating = value;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: 20),
              NotesField(controller: _notes),
              const SizedBox(height: 24),
              BusyButton(label: 'Save', busy: saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
