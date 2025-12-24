import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:letmegrab_interview/app/data/models/todo_model.dart';
import 'package:letmegrab_interview/modules/todo/controllers/todo_controller.dart';
import 'package:letmegrab_interview/modules/todo/views/todo_form_sheet.dart';

class TodoDetailView extends StatefulWidget {
  const TodoDetailView({super.key});

  @override
  State<TodoDetailView> createState() => _TodoDetailViewState();
}

class _TodoDetailViewState extends State<TodoDetailView> {
  final TodoController controller = Get.find<TodoController>();
  late TodoModel todo;

  @override
  void initState() {
    todo = Get.arguments;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Get.bottomSheet(TodoFormSheet(todo: todo)),
          ),
        ],
      ),
      body: GetBuilder<TodoController>(
        builder: (controller) {
          final updatedTodo = controller.todos.firstWhereOrNull((t) => t.id == todo.id) ?? todo;
          todo = updatedTodo;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: todo.status.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: todo.status.color),
                  ),
                  child: Text(
                    todo.status.displayName,
                    style: TextStyle(
                      color: todo.status.color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Description:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  todo.description,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 32),
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Time Remaining',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        todo.formattedTime,
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: todo.status != TodoStatus.done
                          ? () {
                        controller.startTimer(todo);
                        controller.update();
                      }
                          : null,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: controller.isTimerActive(todo)
                          ? () {
                        controller.pauseTimer(todo);
                        controller.update();
                      }
                          : null,
                      icon: const Icon(Icons.pause),
                      label: const Text('Pause'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: todo.status == TodoStatus.inProgress || controller.isTimerActive(todo)
                          ? () {
                        controller.stopTimer(todo);
                        controller.update();
                      }
                          : null,
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}