import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/category_model.dart';
import '../../../providers/category_provider.dart';

class CategoryFilterChips extends StatelessWidget {
  final String? selectedId;
  final Function(String?) onSelected;
  const CategoryFilterChips({super.key, this.selectedId, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (_, catProvider, __) {
        if (catProvider.isLoading) return const SizedBox(height: 40);
        final cats = catProvider.categories;
        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: cats.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return ChoiceChip(
                  label: const Text('Semua'),
                  selected: selectedId == null,
                  onSelected: (_) => onSelected(null),
                );
              }
              final CategoryModel cat = cats[index - 1];
              return ChoiceChip(
                label: Text(cat.name),
                selected: selectedId == cat.id,
                onSelected: (_) => onSelected(selectedId == cat.id ? null : cat.id),
              );
            },
          ),
        );
      },
    );
  }
}
