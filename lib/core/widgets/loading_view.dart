import 'package:flutter/material.dart';

import 'centered_scroll.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const CenteredScroll(child: CircularProgressIndicator());
  }
}
