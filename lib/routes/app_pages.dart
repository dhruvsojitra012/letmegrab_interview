import 'package:get/get.dart';
import '../modules/todo/bindings/todo_binding.dart';
import '../modules/todo/views/todo_list_view.dart';
import '../modules/todo/views/todo_detail_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.todoList,
      page: () => const TodoListView(),
      binding: TodoBinding(),
    ),
    GetPage(
      name: AppRoutes.todoDetail,
      page: () => const TodoDetailView(),
    ),
  ];
}