import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';
import '../widgets/task_tile.dart';

enum TaskFilter { all, active, completed }

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  static const _storageKey = 'daylist_tasks_v1';
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final List<Todo> _todos = [];
  TaskFilter _filter = TaskFilter.all;
  bool _isLoading = true;

  int get _remaining => _todos.where((todo) => !todo.isDone).length;
  int get _completed => _todos.length - _remaining;

  List<Todo> get _visibleTodos {
    switch (_filter) {
      case TaskFilter.active:
        return _todos.where((todo) => !todo.isDone).toList();
      case TaskFilter.completed:
        return _todos.where((todo) => todo.isDone).toList();
      case TaskFilter.all:
        return List<Todo>.of(_todos);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    if (saved != null) {
      try {
        final decoded = jsonDecode(saved) as List<dynamic>;
        _todos
          ..clear()
          ..addAll(decoded.map(
            (item) => Todo.fromJson(item as Map<String, dynamic>),
          ));
      } on FormatException {
        // Ignore invalid saved data and let the user start with an empty list.
      } on TypeError {
        // Ignore saved data that does not match the expected task format.
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_todos.map((todo) => todo.toJson()).toList()),
    );
  }

  Future<void> _addTask() async {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      _focusNode.requestFocus();
      return;
    }
    setState(() {
      _todos.insert(
        0,
        Todo(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          title: title,
        ),
      );
      _filter = TaskFilter.all;
      _controller.clear();
    });
    await _saveTasks();
    _focusNode.requestFocus();
  }

  Future<void> _toggleTask(Todo todo, bool value) async {
    setState(() => todo.isDone = value);
    await _saveTasks();
  }

  Future<void> _deleteTask(Todo todo) async {
    setState(() => _todos.removeWhere((item) => item.id == todo.id));
    await _saveTasks();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Task deleted'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() => _todos.insert(0, todo));
              _saveTasks();
            },
          ),
        ),
      );
  }

  Future<void> _clearCompleted() async {
    setState(() => _todos.removeWhere((todo) => todo.isDone));
    await _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    final visibleTodos = _visibleTodos;
    final progress = _todos.isEmpty ? 0.0 : _completed / _todos.length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 25),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daylist',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Make today count',
                  style: TextStyle(fontSize: 12, color: Color(0xFF7C8298)),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.bolt_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                    child: _OverviewCard(
                      remaining: _remaining,
                      total: _todos.length,
                      completed: _completed,
                      progress: progress,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Your tasks',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        if (_completed > 0)
                          TextButton(
                            onPressed: _clearCompleted,
                            child: const Text('Clear completed'),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                    child: _FilterBar(
                      selected: _filter,
                      onChanged: (filter) => setState(() => _filter = filter),
                    ),
                  ),
                  Expanded(
                    child: visibleTodos.isEmpty
                        ? _EmptyState(
                            isFiltered: _todos.isNotEmpty,
                            filter: _filter,
                            onAddTap: () => _focusNode.requestFocus(),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                            itemCount: visibleTodos.length,
                            itemBuilder: (context, index) {
                              final todo = visibleTodos[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Dismissible(
                                  key: ValueKey(todo.id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 22),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE8E8),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Color(0xFFD94444),
                                    ),
                                  ),
                                  onDismissed: (_) => _deleteTask(todo),
                                  child: TaskTile(
                                    todo: todo,
                                    onChanged: (value) => _toggleTask(todo, value),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _addTask(),
                            decoration: const InputDecoration(
                              hintText: 'Add a task to your day...',
                              prefixIcon: Icon(Icons.edit_note_rounded),
                              contentPadding: EdgeInsets.symmetric(vertical: 17),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 56,
                          width: 56,
                          child: FilledButton(
                            onPressed: _addTask,
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Icon(Icons.add_rounded, size: 28),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.remaining,
    required this.total,
    required this.completed,
    required this.progress,
  });

  final int remaining;
  final int total;
  final int completed;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5369E8), Color(0xFF7C69E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'A fresh start.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            remaining == 0 && total > 0
                ? 'Everything is complete. Nice work!'
                : '$remaining ${remaining == 1 ? 'task' : 'tasks'} left to focus on',
            style: const TextStyle(color: Color(0xFFE9EAFE), fontSize: 14),
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '$completed of $total completed',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onChanged});

  final TaskFilter selected;
  final ValueChanged<TaskFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _FilterChip(
          label: 'All',
          selected: selected == TaskFilter.all,
          onTap: () => onChanged(TaskFilter.all),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'To do',
          selected: selected == TaskFilter.active,
          onTap: () => onChanged(TaskFilter.active),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Completed',
          selected: selected == TaskFilter.completed,
          onTap: () => onChanged(TaskFilter.completed),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: Material(
        color: selected ? primary : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? primary : const Color(0xFFE7E9F2),
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF737A91),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.isFiltered,
    required this.filter,
    required this.onAddTap,
  });

  final bool isFiltered;
  final TaskFilter filter;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final message = !isFiltered
        ? 'Nothing on your list yet'
        : filter == TaskFilter.active
            ? 'You have no pending tasks'
            : 'No completed tasks yet';
    final subtitle = !isFiltered
        ? 'Add your first task below and make a little progress.'
        : 'Try another filter or add a new task to your list.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFiltered ? Icons.done_all_rounded : Icons.checklist_rounded,
                size: 36,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF7C8298), height: 1.45),
            ),
            if (!isFiltered) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: onAddTap,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create a task'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
