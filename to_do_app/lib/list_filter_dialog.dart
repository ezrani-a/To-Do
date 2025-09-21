import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'task.dart';

class ListFilterDialog extends StatefulWidget {
  final String selectedListId;
  final List<String> selectedTagIds;
  final Priority? selectedPriority;
  final bool showCompleted;
  final Function(String, List<String>, Priority?, bool) onApply;

  const ListFilterDialog({
    super.key,
    required this.selectedListId,
    required this.selectedTagIds,
    required this.selectedPriority,
    required this.showCompleted,
    required this.onApply,
  });

  @override
  State<ListFilterDialog> createState() => _ListFilterDialogState();
}

class _ListFilterDialogState extends State<ListFilterDialog> {
  late String _selectedListId;
  late List<String> _selectedTagIds;
  late Priority? _selectedPriority;
  late bool _showCompleted;

  final Box<TaskList> _listBox = Hive.box<TaskList>('taskLists');
  final Box<Tag> _tagBox = Hive.box<Tag>('tags');

  @override
  void initState() {
    super.initState();
    _selectedListId = widget.selectedListId;
    _selectedTagIds = List.from(widget.selectedTagIds);
    _selectedPriority = widget.selectedPriority;
    _showCompleted = widget.showCompleted;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Tasks'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedListId.isEmpty ? null : _selectedListId,
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('All Lists'),
                ),
                ..._listBox.values.map((list) {
                  return DropdownMenuItem<String>(
                    value: list.id,
                    child: Row(
                      children: [
                        CircleAvatar(backgroundColor: list.color, radius: 8),
                        const SizedBox(width: 8),
                        Text(list.name),
                      ],
                    ),
                  );
                }).toList(),
              ],
              onChanged:
                  (value) => setState(() => _selectedListId = value ?? ''),
              decoration: const InputDecoration(labelText: 'List'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Priority>(
              value: _selectedPriority,
              items: [
                const DropdownMenuItem<Priority>(
                  value: null,
                  child: Text('All Priorities'),
                ),
                ...Priority.values.map((priority) {
                  return DropdownMenuItem<Priority>(
                    value: priority,
                    child: Text(priority.toString().split('.').last),
                  );
                }).toList(),
              ],
              onChanged: (value) => setState(() => _selectedPriority = value),
              decoration: const InputDecoration(labelText: 'Priority'),
            ),
            const SizedBox(height: 16),
            const Text('Tags'),
            SizedBox(
              height: 200,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _tagBox.length,
                itemBuilder: (context, index) {
                  final tag = _tagBox.getAt(index)!;
                  return CheckboxListTile(
                    title: Text(tag.name),
                    value: _selectedTagIds.contains(tag.id),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedTagIds.add(tag.id);
                        } else {
                          _selectedTagIds.remove(tag.id);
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
            CheckboxListTile(
              title: const Text('Show completed tasks'),
              value: _showCompleted,
              onChanged:
                  (value) => setState(() => _showCompleted = value ?? true),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() {
              _selectedListId = '';
              _selectedTagIds = [];
              _selectedPriority = null;
              _showCompleted = true;
            });
          },
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            widget.onApply(
              _selectedListId,
              _selectedTagIds,
              _selectedPriority,
              _showCompleted,
            );
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
