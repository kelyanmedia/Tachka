import 'package:flutter/material.dart';

import '../../../categories/presentation/pages/categories_screen.dart';

/// Main catalog tab — category grid.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoriesScreen(showBackButton: false);
  }
}
