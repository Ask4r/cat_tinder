import 'package:flutter/material.dart';

/// Native selection for read-only text without invisible Tab stops.
/// Keep interactive controls outside this text-only region.
class AppSelectionArea extends StatelessWidget {
  const AppSelectionArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ExcludeFocusTraversal(child: SelectionArea(child: child));
}
