import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 0)
class TodoModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  int duration;

  @HiveField(4)
  TodoStatus status;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  int elapsedSeconds;

  Timer? timer;

  TodoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    this.status = TodoStatus.todo,
    required this.createdAt,
    this.elapsedSeconds = 0,
  });


  bool get isRunning => timer != null && status == TodoStatus.inProgress;

  String get formattedTime {
    final remaining = duration;
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void startTimer(void Function() onTick) {
    if (isRunning) return;

    status = TodoStatus.inProgress;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds++;
      if (elapsedSeconds >= duration) {
        status = TodoStatus.done;
        timer?.cancel();
        timer = null;
      }
      onTick();
    });
  }

  void pauseTimer() {
    timer?.cancel();
    timer = null;
  }

  void stopTimer() {
    timer?.cancel();
    timer = null;
    elapsedSeconds = 0;
    status = TodoStatus.todo;
  }

  void disposeTimer() {
    timer?.cancel();
  }
}

@HiveType(typeId: 1)
enum TodoStatus {
  @HiveField(0)
  todo,

  @HiveField(1)
  inProgress,

  @HiveField(2)
  done,
}

extension TodoStatusExtension on TodoStatus {
  String get displayName {
    switch (this) {
      case TodoStatus.todo:
        return 'TODO';
      case TodoStatus.inProgress:
        return 'In Progress';
      case TodoStatus.done:
        return 'Done';
    }
  }

  Color get color {
    switch (this) {
      case TodoStatus.todo:
        return Colors.grey;
      case TodoStatus.inProgress:
        return Colors.blue;
      case TodoStatus.done:
        return Colors.green;
    }
  }
}