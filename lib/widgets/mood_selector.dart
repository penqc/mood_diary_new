import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  final String selectedMood;
  final Function(String) onMoodSelected;

  MoodSelector({required this.selectedMood, required this.onMoodSelected});

  final List<String> moods = ['愤怒', '伤心', '平静', '喜悦'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      children: moods.map((mood) {
        return ChoiceChip(
          label: Text(mood),
          selected: selectedMood == mood,
          onSelected: (selected) {
            onMoodSelected(mood);
          },
        );
      }).toList(),
    );
  }
}