import 'package:flutter/material.dart';

void main() => runApp(const TodoApp());

class Todo {
  Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.dueDate,
    this.isDone = false,
  });

  final String id;
  String title;
  String note;
  DateTime? dueDate;
  bool isDone;
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  ThemeMode _themeMode = ThemeMode.light;
  int _nextId = 3;
  final List<Todo> _todos = [
    Todo(id: '1', title: 'Learn Flutter basics'),
    Todo(id: '2', title: 'Build my first app', dueDate: DateTime(2026, 12, 20)),
  ];

  Todo? _findTodo(String id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  void _saveTodo({
    Todo? todo,
    required String title,
    required String note,
    required DateTime? dueDate,
  }) {
    setState(() {
      if (todo == null) {
        _todos.add(
          Todo(
            id: (_nextId++).toString(),
            title: title,
            note: note,
            dueDate: dueDate,
          ),
        );
      } else {
        todo.title = title;
        todo.note = note;
        todo.dueDate = dueDate;
      }
    });
  }

  void _toggleTodo(Todo todo, bool? value) {
    setState(() => todo.isDone = value ?? false);
  }

  int _deleteTodo(Todo todo) {
    final index = _todos.indexOf(todo);
    if (index == -1) return -1;
    setState(() => _todos.removeAt(index));
    return index;
  }

  void _restoreTodo(Todo todo, int index) {
    final safeIndex = index < 0
        ? 0
        : index > _todos.length
            ? _todos.length
            : index;
    setState(() => _todos.insert(safeIndex, todo));
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Route<dynamic> _makeRoute(RouteSettings settings) {
    final path = Uri.parse(settings.name ?? '/').pathSegments;

    if (path.isEmpty) {
      return MaterialPageRoute(
        builder: (_) => TodoListScreen(
          todos: _todos,
          isDark: _themeMode == ThemeMode.dark,
          onThemeChanged: _toggleTheme,
          onTodoChanged: _toggleTodo,
          onDelete: _deleteTodo,
          onRestore: _restoreTodo,
        ),
      );
    }

    if (path.length == 2 && path.first == 'todo') {
      if (path[1] == 'new') {
        return MaterialPageRoute(
          builder: (_) => TodoDetailScreen(onSave: _saveTodo),
        );
      }

      final todo = _findTodo(path[1]);
      if (todo == null) {
        return MaterialPageRoute(builder: (_) => const TodoNotFoundScreen());
      }
      return MaterialPageRoute(
        builder: (_) => TodoDetailScreen(
          todo: todo,
          onSave: _saveTodo,
          onDelete: _deleteTodo,
        ),
      );
    }

    return MaterialPageRoute(builder: (_) => const TodoNotFoundScreen());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Tasks',
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      onGenerateRoute: _makeRoute,
    );
  }
}

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({
    super.key,
    required this.todos,
    required this.isDark,
    required this.onThemeChanged,
    required this.onTodoChanged,
    required this.onDelete,
    required this.onRestore,
  });

  final List<Todo> todos;
  final bool isDark;
  final VoidCallback onThemeChanged;
  final void Function(Todo todo, bool? value) onTodoChanged;
  final int Function(Todo todo) onDelete;
  final void Function(Todo todo, int index) onRestore;

  @override
  Widget build(BuildContext context) {
    void showUndo(Todo todo, int index) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${todo.title} deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => onRestore(todo, index),
            ),
          ),
        );
    }

    void deleteTodo(Todo todo) {
      final index = onDelete(todo);
      if (index >= 0) showUndo(todo, index);
    }

    Future<void> openDetail(Todo todo) async {
      final result = await Navigator.pushNamed(context, '/todo/${todo.id}');
      if (context.mounted && result is DeletedTodo) {
        showUndo(result.todo, result.index);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            tooltip: 'Change theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: onThemeChanged,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add todo',
        onPressed: () => Navigator.pushNamed(context, '/todo/new'),
        child: const Icon(Icons.add),
      ),
      body: todos.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_outline, size: 64),
                  const SizedBox(height: 12),
                  const Text('No todos yet.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.pushNamed(context, '/todo/new'),
                    child: const Text('Add your first todo'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];
                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 180 + index * 60),
                  tween: Tween(begin: 0, end: 1),
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - value)),
                      child: child,
                    ),
                  ),
                  child: Card(
                    child: ListTile(
                      onTap: () => openDetail(todo),
                      leading: Checkbox(
                        value: todo.isDone,
                        onChanged: (value) => onTodoChanged(todo, value),
                      ),
                      title: Text(
                        todo.title,
                        style: TextStyle(
                          decoration:
                              todo.isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: todo.dueDate == null
                          ? null
                          : Text('Due ${dateText(todo.dueDate!)}'),
                      trailing: IconButton(
                        tooltip: 'Delete todo',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => deleteTodo(todo),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({
    super.key,
    this.todo,
    required this.onSave,
    this.onDelete,
  });

  final Todo? todo;
  final void Function({
    Todo? todo,
    required String title,
    required String note,
    required DateTime? dueDate,
  }) onSave;
  final int Function(Todo todo)? onDelete;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
    _noteController = TextEditingController(text: widget.todo?.note ?? '');
    _dueDate = widget.todo?.dueDate;
    _titleController.addListener(_titleChanged);
  }

  void _titleChanged() => setState(() {});

  @override
  void dispose() {
    _titleController
      ..removeListener(_titleChanged)
      ..dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 10),
    );
    if (date != null) setState(() => _dueDate = date);
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) return;
    widget.onSave(
      todo: widget.todo,
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
      dueDate: _dueDate,
    );
    Navigator.pop(context);
  }

  void _delete() {
    final todo = widget.todo;
    if (todo == null) return;
    final index = widget.onDelete?.call(todo);
    if (index != null && index >= 0) {
      Navigator.pop(context, DeletedTodo(todo, index));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.todo == null;
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'New Todo' : 'Todo Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _titleController,
            autofocus: isNew,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Title',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Note (optional)',
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today),
            title: Text(
              _dueDate == null ? 'Add due date' : dateText(_dueDate!),
            ),
            trailing: _dueDate == null
                ? null
                : IconButton(
                    tooltip: 'Clear due date',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _dueDate = null),
                  ),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _titleController.text.trim().isEmpty ? null : _save,
            child: const Text('Save'),
          ),
          if (!isNew) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ],
      ),
    );
  }
}

class TodoNotFoundScreen extends StatelessWidget {
  const TodoNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo')),
      body: const Center(child: Text('Todo not found')),
    );
  }
}

class DeletedTodo {
  const DeletedTodo(this.todo, this.index);

  final Todo todo;
  final int index;
}

String dateText(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
