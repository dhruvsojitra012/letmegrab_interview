import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:letmegrab_interview/app/data/models/todo_model.dart' show TodoModel;
import 'package:letmegrab_interview/modules/todo/controllers/todo_controller.dart' show TodoController;

class TodoFormSheet extends StatefulWidget {
  final TodoModel? todo;

  const TodoFormSheet({this.todo, super.key});

  @override
  State<TodoFormSheet> createState() => TodoFormSheetState();
}

class TodoFormSheetState extends State<TodoFormSheet> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final minutesController = TextEditingController(text: '0');
  final secondsController = TextEditingController(text: '30');

  final TodoController controller = Get.find();

  @override
  void initState() {
    super.initState();
    if (widget.todo != null) {
      titleController.text = widget.todo!.title;
      descriptionController.text = widget.todo!.description;
      final minutes = widget.todo!.duration ~/ 60;
      final seconds = widget.todo!.duration % 60;
      minutesController.text = minutes.toString();
      secondsController.text = seconds.toString();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    minutesController.dispose();
    secondsController.dispose();
    super.dispose();
  }

  int calculateTotalSeconds() {
    final minutes = int.tryParse(minutesController.text) ?? 0;
    final seconds = int.tryParse(secondsController.text) ?? 0;
    return (minutes * 60) + seconds;
  }

  bool validateTime() {
    final totalSeconds = calculateTotalSeconds();
    return totalSeconds > 0 && totalSeconds <= 300;
  }

  void saveTodo() {
    if (!formKey.currentState!.validate()) return;
    if (!validateTime()) {
      Get.snackbar(
        'Invalid Time',
        'Time must be between 1 second and 5 minutes',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final totalSeconds = calculateTotalSeconds();

    if (widget.todo != null) {
      controller.updateTodo(
        widget.todo!.id,
        titleController.text.trim(),
        descriptionController.text.trim(),
        totalSeconds,
      );
    } else {
      controller.addTodo(
        titleController.text.trim(),
        descriptionController.text.trim(),
        totalSeconds,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.todo != null ? 'Edit Todo' : 'Add Todo',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: minutesController,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                      suffixText: 'min',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final val = int.tryParse(value ?? '');
                      if (val == null || val < 0 || val > 5) {
                        return '0-5 min';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: secondsController,
                    decoration: const InputDecoration(
                      labelText: 'Seconds',
                      border: OutlineInputBorder(),
                      suffixText: 'sec',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final val = int.tryParse(value ?? '');
                      if (val == null || val < 0 || val > 59) {
                        return '0-59 sec';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: Get.back,
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveTodo,
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}