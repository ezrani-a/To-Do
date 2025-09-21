import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'task.dart';
import 'task_edit_dialog.dart';
import 'list_filter_dialog.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final Box<Task> _taskBox = Hive.box<Task>('tasks');
  final Box<TaskList> _listBox = Hive.box<TaskList>('taskLists');
  final Box<Tag> _tagBox = Hive.box<Tag>('tags');

  String _selectedListId = '';
  List<String> _selectedTagIds = [];
  Priority? _selectedPriority;
  bool _showCompleted = true;

  @override
  void initState() {
    super.initState();
    // Set default selected list to the first one
    if (_listBox.isNotEmpty) {
      _selectedListId = _listBox.values.first.id;
    }
  }

  List<Task> get _filteredTasks {
    return _taskBox.values.where((task) {
      // Filter by list
      if (_selectedListId.isNotEmpty && task.listId != _selectedListId) {
        return false;
      }

      // Filter by tags
      if (_selectedTagIds.isNotEmpty &&
          !_selectedTagIds.every((tagId) => task.tagIds.contains(tagId))) {
        return false;
      }

      // Filter by priority
      if (_selectedPriority != null && task.priority != _selectedPriority) {
        return false;
      }

      // Filter completed tasks
      if (!_showCompleted && task.isCompleted) {
        return false;
      }

      return true;
    }).toList();
  }

  void showAddTaskDialog() {
    addTask();
  }

  void addTask() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TaskEditDialog(
          listId: _selectedListId,
          onSave: (Task newTask) {
            _taskBox.put(newTask.id, newTask);
          },
        );
      },
    );
  }

  void _editTask(Task task) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TaskEditDialog(
          task: task,
          listId: _selectedListId,
          onSave: (Task updatedTask) {
            _taskBox.put(updatedTask.id, updatedTask);
          },
        );
      },
    );
  }

  void _deleteTask(String taskId) {
    _taskBox.delete(taskId);
  }

  void _toggleTaskCompletion(Task task) {
    final updatedTask = task..toggleCompleted();
    _taskBox.put(updatedTask.id, updatedTask);
  }

  void showFilterDialog() {
    showFilterDialogInternal();
  }

  void showFilterDialogInternal() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ListFilterDialog(
          selectedListId: _selectedListId,
          selectedTagIds: _selectedTagIds,
          selectedPriority: _selectedPriority,
          showCompleted: _showCompleted,
          onApply: (listId, tagIds, priority, showCompleted) {
            setState(() {
              _selectedListId = listId;
              _selectedTagIds = tagIds;
              _selectedPriority = priority;
              _showCompleted = showCompleted;
            });
          },
        );
      },
    );
  }

  Widget _buildPriorityIcon(Priority priority) {
    switch (priority) {
      case Priority.high:
        return const Icon(Icons.keyboard_arrow_up, color: Colors.red);
      case Priority.medium:
        return const Icon(Icons.remove, color: Colors.orange);
      case Priority.low:
        return const Icon(Icons.keyboard_arrow_down, color: Colors.green);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTaskTile(Task task) {
    final taskList = _listBox.get(task.listId);
    final tags =
        _tagBox.values.where((tag) => task.tagIds.contains(tag.id)).toList();

    return Dismissible(
      key: Key(task.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => _deleteTask(task.id),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Confirm"),
              content: const Text("Are you sure you want to delete this task?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text("Delete"),
                ),
              ],
            );
          },
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ListTile(
          leading: Checkbox(
            value: task.isCompleted,
            onChanged: (value) => _toggleTaskCompletion(task),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              decoration:
                  task.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
              color: task.isCompleted ? Colors.grey : Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.description.isNotEmpty)
                Text(
                  task.description,
                  style: TextStyle(
                    decoration:
                        task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                    color: task.isCompleted ? Colors.grey : Colors.black54,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (task.dueDate != null)
                Text(
                  'Due: ${DateFormat.yMd().add_jm().format(task.dueDate!)}',
                  style: TextStyle(
                    color:
                        task.dueDate!.isBefore(DateTime.now()) &&
                                !task.isCompleted
                            ? Colors.red
                            : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              if (tags.isNotEmpty)
                Wrap(
                  spacing: 4,
                  children:
                      tags
                          .map(
                            (tag) => Chip(
                              label: Text(
                                tag.name,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                              backgroundColor: tag.color,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          )
                          .toList(),
                ),
              if (task.subtasks.isNotEmpty)
                LinearProgressIndicator(
                  value: task.completionProgress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    task.isCompleted ? Colors.green : Colors.blue,
                  ),
                ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPriorityIcon(task.priority),
              const SizedBox(width: 8),
              if (taskList != null)
                CircleAvatar(
                  backgroundColor: taskList.color,
                  radius: 10,
                  child: Text(
                    taskList.name[0].toUpperCase(),
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
            ],
          ),
          onTap: () => _editTask(task),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: showFilterDialog,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _taskBox.listenable(),
        builder: (context, Box<Task> box, _) {
          final tasks = _filteredTasks;

          if (tasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.task, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No tasks found',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedListId.isNotEmpty ||
                            _selectedTagIds.isNotEmpty ||
                            _selectedPriority != null
                        ? 'Try changing your filters'
                        : 'Add a new task to get started',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return _buildTaskTile(task);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
