import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'task.dart';

class TagsScreen extends StatefulWidget {
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  final Box<Tag> _tagBox = Hive.box<Tag>('tags');
  final Box<Task> _taskBox = Hive.box<Task>('tasks');

  void _addTag() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String name = '';
        Color selectedColor = Colors.blue;

        return AlertDialog(
          title: const Text('Add New Tag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Tag Name'),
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
                  final newTag = Tag(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    colorValue: selectedColor.value,
                  );
                  _tagBox.put(newTag.id, newTag);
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

  void _editTag(Tag tag) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String name = tag.name;
        Color selectedColor = tag.color;

        return AlertDialog(
          title: const Text('Edit Tag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Tag Name'),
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
                  final updatedTag = Tag(
                    id: tag.id,
                    name: name,
                    colorValue: selectedColor.value,
                  );
                  _tagBox.put(updatedTag.id, updatedTag);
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

  void _deleteTag(String tagId) {
    // Check if any tasks use this tag
    final tasksUsingTag =
        _taskBox.values.where((task) => task.tagIds.contains(tagId)).isNotEmpty;

    if (tasksUsingTag) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Cannot Delete Tag'),
            content: const Text(
              'This tag is being used by one or more tasks. Please remove the tag from those tasks first.',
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
      _tagBox.delete(tagId);
    }
  }

  int _getTaskCountForTag(String tagId) {
    return _taskBox.values.where((task) => task.tagIds.contains(tagId)).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tags')),
      body: ValueListenableBuilder(
        valueListenable: _tagBox.listenable(),
        builder: (context, Box<Tag> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No tags yet!'));
          }

          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 3,
            ),
            itemCount: box.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final tag = box.getAt(index)!;
              final taskCount = _getTaskCountForTag(tag.id);

              return Card(
                color: tag.color,
                child: ListTile(
                  title: Text(
                    tag.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    '$taskCount tasks',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        onPressed: () => _editTag(tag),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.white),
                        onPressed: () => _deleteTag(tag.id),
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
        onPressed: _addTag,
        child: const Icon(Icons.add),
      ),
    );
  }
}
