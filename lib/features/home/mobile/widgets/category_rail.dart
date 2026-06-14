import 'package:flutter/material.dart';

import '../../../../models/category.dart';

class CategoryRail extends StatelessWidget {
  const CategoryRail({
    required this.categories,
    required this.onCategoryTap,
    super.key,
  });

  final List<Category> categories;
  final void Function(Category) onCategoryTap;

  static const _iconMap = {
    'sports': Icons.sports_soccer,
    'sport': Icons.sports_soccer,
    'news': Icons.article_outlined,
    'entertainment': Icons.theaters,
    'movies': Icons.movie_outlined,
    'movie': Icons.movie_outlined,
    'kids': Icons.child_care,
    'children': Icons.child_care,
    'music': Icons.music_note,
    'islamic': Icons.mosque,
    'religious': Icons.mosque,
    'documentary': Icons.library_books_outlined,
    'general': Icons.tv_outlined,
    'local': Icons.location_on_outlined,
    'animation': Icons.auto_awesome,
    'classic': Icons.history_edu,
    'family': Icons.family_restroom,
    'comedy': Icons.sentiment_very_satisfied,
    'drama': Icons.theater_comedy,
    'action': Icons.bolt,
    'horror': Icons.dark_mode,
    'science': Icons.science,
    'technology': Icons.devices,
    'cooking': Icons.restaurant,
    'travel': Icons.flight,
    'lifestyle': Icons.spa,
    'fitness': Icons.fitness_center,
    'business': Icons.business_center,
    'finance': Icons.attach_money,
    'weather': Icons.wb_sunny_outlined,
  };

  IconData _iconFor(String name) {
    final lower = name.toLowerCase();
    for (final e in _iconMap.entries) {
      if (lower.contains(e.key)) return e.value;
    }
    return Icons.live_tv;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final cat = categories[i];
          return _CategoryPill(
            category: cat,
            icon: _iconFor(cat.name),
            onTap: () => onCategoryTap(cat),
          );
        },
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.icon,
    required this.onTap,
  });

  final Category category;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A3A6B), Color(0xFF2E7DD1)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A3A6B).withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: Colors.white),
                const SizedBox(width: 7),
                Text(
                  category.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
