import 'package:flutter/material.dart';

import '../env.dart';

/// A 2:3 book cover. With the real API and a cover id it loads the Open
/// Library image; otherwise (fakes, no cover, load error) it draws a
/// monogram cover, so fake mode makes no network calls.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.title, this.coverId, this.width});

  final String title;
  final int? coverId;
  final double? width;

  static const _palettes = [
    [Color(0xFF8A4B2A), Color(0xFFC7783F)],
    [Color(0xFF2F4858), Color(0xFF5F8A8B)],
    [Color(0xFF5B3A6B), Color(0xFF9A6FB0)],
    [Color(0xFF3D5A2A), Color(0xFF7FA35B)],
    [Color(0xFF7A2E3A), Color(0xFFC0566A)],
    [Color(0xFF34406B), Color(0xFF6E7FC2)],
  ];

  @override
  Widget build(BuildContext context) {
    final id = coverId;
    final drawn = _DrawnCover(title: title, colors: _paletteFor(title));
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: id == null || Env.useFakes
              ? drawn
              : Image.network(
                  'https://covers.openlibrary.org/b/id/$id-M.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => drawn,
                ),
        ),
      ),
    );
  }

  static List<Color> _paletteFor(String title) =>
      _palettes[title.hashCode.abs() % _palettes.length];
}

class _DrawnCover extends StatelessWidget {
  const _DrawnCover({required this.title, required this.colors});

  final String title;
  final List<Color> colors;

  /// "The Hobbit" → "TH": a monogram, not the title again.
  static String _initials(String title) => title
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: Text(
          _initials(title),
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
