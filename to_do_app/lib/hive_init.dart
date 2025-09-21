import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'task.dart';
import 'user.dart';

class HiveInit {
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(PriorityAdapter());
    Hive.registerAdapter(RecurrenceAdapter());
    Hive.registerAdapter(TagAdapter());
    Hive.registerAdapter(SubtaskAdapter());
    Hive.registerAdapter(TaskListAdapter());
    Hive.registerAdapter(UserAdapter());

    await Hive.openBox<Task>('tasks');
    await Hive.openBox<TaskList>('taskLists');
    await Hive.openBox<Tag>('tags');
    await Hive.openBox<User>('users');

    // Create a default list if none exists
    final taskListsBox = Hive.box<TaskList>('taskLists');
    if (taskListsBox.isEmpty) {
      final defaultList = TaskList(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Personal',
        colorValue: Colors.blue.value,
        createdAt: DateTime.now(),
      );
      taskListsBox.put(defaultList.id, defaultList);
    }
  }
}
