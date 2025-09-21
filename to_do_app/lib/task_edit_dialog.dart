import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'task.dart';

class TaskEditDialog extends StatefulWidget {
  final Task? task;
  final String listId;
  final Function(Task) onSave;

  const TaskEditDialog({
    super.key,
    this.task,
    required this.listId,
    required this.onSave,
  });

  @override
  State<TaskEditDialog> createState() => _TaskEditDialogState();
}

class _TaskEditDialogState extends State<TaskEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late DateTime? _dueDate;
  late Priority _priority;
  late Recurrence _recurrence;
  late String _listId;
  late List<String> _tagIds;
  late List<Subtask> _subtasks;

  final Box<TaskList> _listBox = Hive.box<TaskList>('taskLists');
  final Box<Tag> _tagBox = Hive.box<Tag>('tags');

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _subtaskController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.task != null) {
      _title = widget.task!.title;
      _description = widget.task!.description;
      _dueDate = widget.task!.dueDate;
      _priority = widget.task!.priority;
      _recurrence = widget.task!.recurrence;
      _listId = widget.task!.listId;
      _tagIds = List.from(widget.task!.tagIds);
      _subtasks = List.from(widget.task!.subtasks);

      _titleController.text = _title;
      _descriptionController.text = _description;
    } else {
      _title = '';
      _description = '';
      _dueDate = null;
      _priority = Priority.none;
      _recurrence = Recurrence.none;
      _listId = widget.listId;
      _tagIds = [];
      _subtasks = [];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final task =
          widget.task ??
          Task(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: _title,
            createdAt: DateTime.now(),
            listId: _listId,
          );

      task.title = _title;
      task.description = _description;
      task.dueDate = _dueDate;
      task.priority = _priority;
      task.recurrence = _recurrence;
      task.listId = _listId;
      task.tagIds = _tagIds;
      task.subtasks = _subtasks;

      // Handle recurrence
      if (_recurrence != Recurrence.none && task.nextRecurrence == null) {
        task.nextRecurrence = _dueDate ?? DateTime.now();
      } else if (_recurrence == Recurrence.none) {
        task.nextRecurrence = null;
      }

      widget.onSave(task);
      Navigator.pop(context);
    }
  }

  void _addSubtask() {
    if (_subtaskController.text.isEmpty) return;

    setState(() {
      _subtasks.add(
        Subtask(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _subtaskController.text,
        ),
      );
      _subtaskController.clear();
    });
  }

  void _removeSubtask(int index) {
    setState(() {
      _subtasks.removeAt(index);
    });
  }

  void _toggleSubtask(int index) {
    setState(() {
      _subtasks[index].toggleCompleted();
    });
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _dueDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _showTagSelector() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Tags'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _tagBox.length,
              itemBuilder: (context, index) {
                final tag = _tagBox.getAt(index)!;
                return CheckboxListTile(
                  title: Text(tag.name),
                  value: _tagIds.contains(tag.id),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _tagIds.add(tag.id);
                      } else {
                        _tagIds.remove(tag.id);
                      }
                    });
                  },
                  secondary: CircleAvatar(
                    backgroundColor: tag.color,
                    radius: 12,
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
                onSaved: (value) => _title = value!,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                onSaved: (value) => _description = value ?? '',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _listId,
                items:
                    _listBox.values.map((list) {
                      return DropdownMenuItem<String>(
                        value: list.id,
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: list.color,
                              radius: 8,
                            ),
                            const SizedBox(width: 8),
                            Text(list.name),
                          ],
                        ),
                      );
                    }).toList(),
                onChanged: (value) => setState(() => _listId = value!),
                decoration: const InputDecoration(labelText: 'List'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<Priority>(
                      value: _priority,
                      items:
                          Priority.values.map((priority) {
                            return DropdownMenuItem<Priority>(
                              value: priority,
                              child: Text(priority.toString().split('.').last),
                            );
                          }).toList(),
                      onChanged: (value) => setState(() => _priority = value!),
                      decoration: const InputDecoration(labelText: 'Priority'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<Recurrence>(
                      value: _recurrence,
                      items:
                          Recurrence.values.map((recurrence) {
                            return DropdownMenuItem<Recurrence>(
                              value: recurrence,
                              child: Text(
                                recurrence.toString().split('.').last,
                              ),
                            );
                          }).toList(),
                      onChanged:
                          (value) => setState(() => _recurrence = value!),
                      decoration: const InputDecoration(
                        labelText: 'Recurrence',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dueDate == null
                          ? 'No due date'
                          : 'Due: ${DateFormat.yMd().add_jm().format(_dueDate!)}',
                    ),
                  ),
                  TextButton(
                    onPressed: _selectDueDate,
                    child: const Text('Set Due Date'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Tags'),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      children:
                          _tagIds.map((tagId) {
                            final tag = _tagBox.get(tagId);
                            if (tag == null) return const SizedBox.shrink();
                            return Chip(
                              label: Text(tag.name),
                              backgroundColor: tag.color,
                              deleteIcon: const Icon(Icons.close, size: 16),
                              onDeleted: () {
                                setState(() {
                                  _tagIds.remove(tagId);
                                });
                              },
                            );
                          }).toList(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _showTagSelector,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Subtasks'),
              TextField(
                controller: _subtaskController,
                decoration: InputDecoration(
                  labelText: 'Add subtask',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addSubtask,
                  ),
                ),
                onSubmitted: (_) => _addSubtask(),
              ),
              ..._subtasks.asMap().entries.map((entry) {
                final index = entry.key;
                final subtask = entry.value;
                return CheckboxListTile(
                  title: Text(subtask.title),
                  value: subtask.isCompleted,
                  onChanged: (value) => _toggleSubtask(index),
                  secondary: IconButton(
                    icon: const Icon(Icons.delete, size: 20),
                    onPressed: () => _removeSubtask(index),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _saveTask, child: const Text('Save')),
      ],
    );
  }
}
