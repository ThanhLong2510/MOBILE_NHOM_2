import 'package:flutter/material.dart';

class TagFilter extends StatelessWidget {
  final String? selectedTag;
  final Function(String?) onTagSelected;
  final List<String> tags;

  const TagFilter({
    Key? key,
    required this.selectedTag,
    required this.onTagSelected,
    required this.tags,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Tất cả'),
              selected: selectedTag == null,
              onSelected: (selected) => onTagSelected(null),
            ),
          ),
          ...tags.map((tag) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(tag),
                  selected: selectedTag == tag,
                  onSelected: (selected) => onTagSelected(selected ? tag : null),
                ),
              )),
        ],
      ),
    );
  }
}