import 'dart:async';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:letmegrab_interview/app/data/models/todo_model.dart';

class TodoController extends GetxController {
  final Box<TodoModel> todoBox = Hive.box<TodoModel>('todos');
  final todos = <TodoModel>[].obs;
  final isLoading = false.obs;
  final activeTimers = <String, Timer>{};
  Timer? updateTimer;

  @override
  void onInit() {
    loadTodos();
    startUpdateTimer();
    super.onInit();
  }

  @override
  void onClose() {
    updateTimer?.cancel();
    for (final timer in activeTimers.values) {
      timer.cancel();
    }
    super.onClose();
  }

  void startUpdateTimer() {
    updateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      update();
    });
  }

  void loadTodos() {
    isLoading.value = true;
    todos.value = todoBox.values.toList();
    todos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    for (final todo in todos) {
      if (todo.isRunning) {
        todo.status = TodoStatus.todo;
        todo.save();
      }
    }
    isLoading.value = false;
  }

  void addTodo(String title, String description, int duration) {
    final newTodo = TodoModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      duration: duration,
      createdAt: DateTime.now(),
    );

    todoBox.add(newTodo);
    todos.insert(0, newTodo);
    Get.back();
  }

  void updateTodo(String id, String title, String description, int duration) {
    final index = todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      final todo = todos[index];
      todo.title = title;
      todo.description = description;
      todo.duration = duration;
      todo.save();
      todos.refresh();
      todo.status = TodoStatus.todo;
    }
    Get.back();
  }

  void removeTodo(String id) {
    final todo = todos.firstWhereOrNull((t) => t.id == id);
    if (todo != null) {
      if (activeTimers.containsKey(todo.id)) {
        activeTimers[todo.id]?.cancel();
        activeTimers.remove(todo.id);
      }
      todo.disposeTimer();
      todo.delete();
      todos.remove(todo);
    }
  }

  void startTimer(TodoModel todo) {
    if (todo.status == TodoStatus.done) return;
    if (activeTimers.containsKey(todo.id)) {
      activeTimers[todo.id]?.cancel();
      activeTimers.remove(todo.id);
    }

    todo.status = TodoStatus.inProgress;
    todo.save();

    activeTimers[todo.id] = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Check if timer should stop
      if (todo.duration <= 0) {
        todo.status = TodoStatus.done;
        todo.duration = 0;
        timer.cancel();
        activeTimers.remove(todo.id);
        todo.save();
        todos.refresh();
        return;  // Important: return early to stop execution
      }

      // Decrement duration
      todo.duration--;

      // Check if reached 0 after decrementing
      if (todo.duration <= 0) {
        todo.status = TodoStatus.done;
        todo.duration = 0;
        timer.cancel();
        activeTimers.remove(todo.id);
      }

      todo.save();
      todos.refresh();
    });

    todos.refresh();
  }

  void pauseTimer(TodoModel todo) {
    if (activeTimers.containsKey(todo.id)) {
      activeTimers[todo.id]?.cancel();
      activeTimers.remove(todo.id);
      todo.save();
      todos.refresh();
    }
  }

  void stopTimer(TodoModel todo) {
    if (activeTimers.containsKey(todo.id)) {
      activeTimers[todo.id]?.cancel();
      activeTimers.remove(todo.id);
    }
    todo.duration = todo.duration;
    todo.status = TodoStatus.todo;
    todo.save();
    todos.refresh();
  }

  bool isTimerActive(TodoModel todo) {
    return activeTimers.containsKey(todo.id);
  }
}