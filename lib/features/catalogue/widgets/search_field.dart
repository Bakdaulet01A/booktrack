import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../search_model.dart';

/// The search box. Typing is debounced by [SearchModel]; submit runs at once.
class SearchField extends StatefulWidget {
  const SearchField({super.key});

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// A query started elsewhere (a suggestion, Clear) is shown in the box.
  void _sync(String query) {
    if (query == _lastQuery) return;
    _lastQuery = query;
    if (_controller.text.trim() == query) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.text = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final model = context.read<SearchModel>();
    _sync(context.select<SearchModel, String>((m) => m.query));
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Title or author',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: IconButton(
          tooltip: 'Clear',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => model.search(''),
        ),
      ),
      onChanged: model.onQueryChanged,
      onSubmitted: model.search,
    );
  }
}
