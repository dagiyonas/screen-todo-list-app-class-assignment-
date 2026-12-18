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

  void _deleteTodo(Todo todo) => setState(() => _todos.remove(todo));

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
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
  });

  final List<Todo> todos;
  final bool isDark;
  final VoidCallback onThemeChanged;
  final void Function(Todo todo, bool? value) onTodoChanged;
  final void Function(Todo todo) onDelete;

  @override
  Widget build(BuildContext context) {
    final completed = todos.where((todo) => todo.isDone).length;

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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
      body: todos.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline, size: 64),
                  SizedBox(height: 12),
                  Text('No tasks yet. Add one!'),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(
                    '$completed of ${todos.length} completed',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];
                      return TweenAnimationBuilder<double>(
                        duration: Duration(milliseconds: 250 + index * 80),
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 16 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: todo.isDone,
                              onChanged: (value) => onTodoChanged(todo, value),
                            ),
                            title: Text(
                              todo.title,
                              style: TextStyle(
                                decoration: todo.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: 'Delete task',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => onDelete(todo),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class AddTodoScreen extends StatefulWidget {
  const AddTodoScreen({super.key, required this.onAdd});

  final void Function(String title) onAdd;

  @override
  State<AddTodoScreen> createState() => _AddTodoScreenState();
}

class _AddTodoScreenState extends State<AddTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;
    widget.onAdd(_controller.text.trim());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a task')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'What needs to be done?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _saveTask(),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Example: Buy groceries',
                  labelText: 'Task name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saveTask,
                icon: const Icon(Icons.check),
                label: const Text('Save task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
