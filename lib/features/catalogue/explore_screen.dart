import 'package:flutter/material.dart';

import 'widgets/book_results.dart';
import 'widgets/search_field.dart';

/// Search the Open Library catalogue (fake until the real API step).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: const Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchField(),
          ),
          Expanded(child: BookResults()),
        ],
      ),
    );
  }
}
