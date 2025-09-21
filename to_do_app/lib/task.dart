import 'package:hive/hive.dart';
import 'package:flutter/material.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
enum Priority {
  @HiveField(0)
  none,
  @HiveField(1)
  low,
  @HiveField(2)
  medium,
  @HiveField(3)
  high,
}

@HiveType(typeId: 1)
enum Recurrence {
  @HiveField(0)
  none,
  @HiveField(1)
  daily,
  @HiveField(2)
  weekly,
  @HiveField(3)
  monthly,
  @HiveField(4)
  yearly,
}

@HiveType(typeId: 2)
class Tag {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int colorValue;

  Tag({required this.id, required this.name, required this.colorValue});

  Color get color => Color(colorValue);
}

@HiveType(typeId: 3)
class Subtask {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isCompleted;

  Subtask({required this.id, required this.title, this.isCompleted = false});

  void toggleCompleted() {
    isCompleted = !isCompleted;
  }
}

@HiveType(typeId: 4)
class TaskList {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  final int colorValue;

  @HiveField(3)
  final DateTime createdAt;

  TaskList({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
  });

  Color get color => Color(colorValue);
}

@HiveType(typeId: 5)
class Task {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  bool isCompleted;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  DateTime? updatedAt;

  @HiveField(6)
  DateTime? dueDate;

  @HiveField(7)
  Priority priority;

  @HiveField(8)
  Recurrence recurrence;

  @HiveField(9)
  DateTime? nextRecurrence;

  @HiveField(10)
  String listId;

  @HiveField(11)
  List<String> tagIds;

  @HiveField(12)
  List<Subtask> subtasks;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.createdAt,
    this.updatedAt,
    this.dueDate,
    this.priority = Priority.none,
    this.recurrence = Recurrence.none,
    this.nextRecurrence,
    required this.listId,
    this.tagIds = const [],
    this.subtasks = const [],
  });

  void toggleCompleted() {
    isCompleted = !isCompleted;
    updatedAt = DateTime.now();
  }

  void updateTitle(String newTitle) {
    title = newTitle;
    updatedAt = DateTime.now();
  }

  void updateRecurrence() {
    if (recurrence == Recurrence.none || nextRecurrence == null) return;

    final now = DateTime.now();
    if (now.isAfter(nextRecurrence!)) {
      switch (recurrence) {
        case Recurrence.daily:
          nextRecurrence = nextRecurrence!.add(const Duration(days: 1));
          break;
        case Recurrence.weekly:
          nextRecurrence = nextRecurrence!.add(const Duration(days: 7));
          break;
        case Recurrence.monthly:
          nextRecurrence = DateTime(
            nextRecurrence!.year,
            nextRecurrence!.month + 1,
            nextRecurrence!.day,
          );
          break;
        case Recurrence.yearly:
          nextRecurrence = DateTime(
            nextRecurrence!.year + 1,
            nextRecurrence!.month,
            nextRecurrence!.day,
          );
          break;
        case Recurrence.none:
          break;
      }
      isCompleted = false;
    }
  }

  double get completionProgress {
    if (subtasks.isEmpty) return isCompleted ? 1.0 : 0.0;
    final completed = subtasks.where((subtask) => subtask.isCompleted).length;
    return completed / subtasks.length;
  }
}
