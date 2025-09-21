import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'task.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  final Box<TaskList> _listBox = Hive.box<TaskList>('taskLists');
  final Box<Task> _taskBox = Hive.box<Task>('tasks');

  void _addList() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String name = '';
        Color selectedColor = Colors.blue;

        return AlertDialog(
          title: const Text('Add New List'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'List Name'),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: 16),
              const Text('Select Color'),
              const SizedBox(height: 8),
              BlockPicker(
                pickerColor: selectedColor,
                onColorChanged: (color) => selectedColor = color,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (name.isNotEmpty) {
                  final newList = TaskList(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    colorValue: selectedColor.value,
                    createdAt: DateTime.now(),
                  );
                  _listBox.put(newList.id, newList);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _editList(TaskList list) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String name = list.name;
        Color selectedColor = list.color;

        return AlertDialog(
          title: const Text('Edit List'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'List Name'),
                controller: TextEditingController(text: name),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: 16),
              const Text('Select Color'),
              const SizedBox(height: 8),
              BlockPicker(
                pickerColor: selectedColor,
                onColorChanged: (color) => selectedColor = color,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (name.isNotEmpty) {
                  final updatedList = TaskList(
                    id: list.id,
                    name: name,
                    colorValue: selectedColor.value,
                    createdAt: list.createdAt,
                  );
                  _listBox.put(updatedList.id, updatedList);
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteList(String listId) {
    // Check if any tasks use this list
    final tasksUsingList =
        _taskBox.values.where((task) => task.listId == listId).isNotEmpty;

    if (tasksUsingList) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Cannot Delete List'),
            content: const Text(
              'This list is being used by one or more tasks. Please move or delete those tasks first.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    } else {
      _listBox.delete(listId);
    }
  }

  int _getTaskCountForList(String listId) {
    return _taskBox.values.where((task) => task.listId == listId).length;
  }

  int _getCompletedTaskCountForList(String listId) {
    return _taskBox.values
        .where((task) => task.listId == listId && task.isCompleted)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lists')),
      body: ValueListenableBuilder(
        valueListenable: _listBox.listenable(),
        builder: (context, Box<TaskList> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No lists yet!'));
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final list = box.getAt(index)!;
              final taskCount = _getTaskCountForList(list.id);
              final completedCount = _getCompletedTaskCountForList(list.id);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: list.color,
                    child: Text(
                      list.name[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(list.name),
                  subtitle: Text(
                    '$completedCount of $taskCount tasks completed',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _editList(list),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteList(list.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addList,
        child: const Icon(Icons.add),
      ),
    );
  }
}
