import 'package:flutter/material.dart';

import '../models/todo.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.todo,
    required this.onChanged,
    super.key,
  });

  final Todo todo;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final muted = const Color(0xFF858BA0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EBF3)),
      ),
      child: CheckboxListTile(
        value: todo.isDone,
        onChanged: (value) => onChanged(value ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: Theme.of(context).colorScheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: todo.isDone ? muted : const Color(0xFF252A3A),
            decoration: todo.isDone ? TextDecoration.lineThrough : null,
            decorationColor: muted,
          ),
        ),
        secondary: Icon(
          todo.isDone ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 18,
          color: todo.isDone
              ? Theme.of(context).colorScheme.primary
              : const Color(0xFFD5D8E5),
        ),
      ),
    );
  }
}
