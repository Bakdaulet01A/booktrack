import 'dart:math' as math;

import 'package:booktrack/core/app/app_theme.dart';
import 'package:booktrack/core/widgets/offline_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2 contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('$name theme: banner text and Retry are readable (≥ 4.5:1)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: OfflineBanner(message: 'No connection.', onRetry: () {}),
          ),
        ),
      );
      final background = theme.colorScheme.tertiaryContainer;
      for (final label in ['No connection.', 'Retry']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        final color = paragraph.text.style?.color;
        expect(color, isNotNull, reason: label);
        expect(
          contrast(color!, background),
          greaterThanOrEqualTo(4.5),
          reason: '$label on the banner in the $name theme',
        );
      }
    });
  }
}
