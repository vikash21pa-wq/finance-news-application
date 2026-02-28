import 'package:flutter/material.dart';

import '../providers/news_provider.dart';

const _icons = <String, IconData>{
  'general': Icons.public,
  'business': Icons.business_center_outlined,
  'technology': Icons.memory_outlined,
  'science': Icons.science_outlined,
  'health': Icons.health_and_safety_outlined,
  'sports': Icons.sports_soccer_outlined,
  'entertainment': Icons.movie_outlined,
};

const _labels = <String, String>{
  'general': 'Top',
  'business': 'Business',
  'technology': 'Tech',
  'science': 'Science',
  'health': 'Health',
  'sports': 'Sports',
  'entertainment': 'Entertainment',
};

class CategoryBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: NewsProvider.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = NewsProvider.categories[index];
          final active = cat == selected;

          return ChoiceChip(
            avatar: Icon(
              _icons[cat] ?? Icons.circle,
              size: 16,
              color: active ? cs.onPrimary : cs.onSurfaceVariant,
            ),
            label: Text(_labels[cat] ?? cat),
            selected: active,
            onSelected: (_) => onSelected(cat),
            selectedColor: cs.primary,
            labelStyle: TextStyle(
              color: active ? cs.onPrimary : cs.onSurface,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              fontSize: 13,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          );
        },
      ),
    );
  }
}
