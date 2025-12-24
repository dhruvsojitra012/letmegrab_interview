import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:letmegrab_interview/app/data/models/todo_model.dart' show TodoModel, TodoModelAdapter, TodoStatusAdapter;
import 'package:letmegrab_interview/routes/app_pages.dart' show AppPages;
import 'package:letmegrab_interview/routes/app_routes.dart' show AppRoutes;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoModelAdapter());
  Hive.registerAdapter(TodoStatusAdapter());
  await Hive.openBox<TodoModel>('todos');
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.todoList,
      getPages: AppPages.pages,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
    );
  }
}