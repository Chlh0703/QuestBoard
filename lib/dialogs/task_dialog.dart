import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

import '../models/task_model.dart';
import '../services/datetime_service.dart';

void showTaskDialog(
    BuildContext context, {
      required int questClassification,
      DateTime? questDueDate,
      TaskModel? task,
      Function(TaskModel)? onTaskCreated,
      Function(TaskModel)? onTaskEdited,
    }) {
  final titleController = TextEditingController(
    text: task?.title ?? '',
  );

  final currentCountController = TextEditingController(
    text: task?.currentCount?.toString() ?? '',
  );

  final targetCountController = TextEditingController(
    text: task?.targetCount?.toString() ?? '',
  );

  final descriptionController = TextEditingController(
    text: task?.description ?? '',
  );

  DateTime? dueDate = task?.dueDate;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final dialog = shad.AlertDialog(
            title: Text(
              task == null ? 'New Task' : 'Edit Task',
              style: const TextStyle(fontSize: 20),
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: shad.FormField<String>(
                    key: const shad.FormKey<String>('title'),
                    label: const Text('Title'),
                    child: shad.TextField(
                      controller: titleController,
                      autofocus: true,
                      placeholder: const Text('Example: Do pushups'),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (task != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: shad.FormField<String>(
                      key: const shad.FormKey<String>('currentCount'),
                      label: const Text('Current Count'),
                      child: shad.TextField(
                        controller: currentCountController,
                        autofocus: true,
                        placeholder: const Text('Example: 50'),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ],

                SizedBox(
                  width: double.infinity,
                  child: shad.FormField<String>(
                    key: const shad.FormKey<String>('targetCount'),
                    label: const Text('Target Count'),
                    child: shad.TextField(
                      controller: targetCountController,
                      autofocus: true,
                      placeholder: const Text('Example: 20'),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (questClassification != 3) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Due Date',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: shad.DatePicker(
                          value: dueDate,
                          stateBuilder: (day) {
                            final today = DateTimeService.startOfDay(DateTime.now());
                            final lastDay = questDueDate ?? DateTime(today.year + 10);
                            if (day.isBefore(today) || day.isAfter(lastDay)) {
                              return shad.DateState.disabled;
                            }
                            return shad.DateState.enabled;
                          },
                          onChanged: (day) {
                            setState(() {
                              if (day == null) {
                                dueDate = null;
                                return;
                              }
                              final time = dueDate ?? DateTimeService.endOfDay(day);
                              final selected = DateTime(day.year, day.month, day.day, time.hour, time.minute);
                              dueDate = selected;
                              if (questDueDate != null && selected.isAfter(questDueDate)) {
                                dueDate = questDueDate;
                              }
                            });
                          },
                          theme: const shad.DatePickerTheme(mode: shad.PromptMode.popover),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: shad.TimePicker(
                          value: dueDate == null ? null : shad.TimeOfDay.fromDateTime(dueDate!),
                          enabled: dueDate != null,
                          onChanged: (time) {
                            final day = dueDate;
                            if (day == null || time == null) return;
                            setState(() {
                              dueDate = DateTime(day.year, day.month, day.day, time.hour, time.minute);
                            });
                          },
                          theme: const shad.TimePickerTheme(mode: shad.PromptMode.popover),
                        ),
                      ),
                      if (dueDate != null)
                        IconButton(
                          tooltip: 'Remove deadline',
                          icon: const Icon(shad.LucideIcons.x),
                          onPressed: () => setState(() => dueDate = null),
                        ),
                    ],
                  ),

                  if (questDueDate != null) ...[
                    const SizedBox(height: 8),

                    Text(
                      'Quest deadline: '
                          '${DateTimeService.formatDateTime(questDueDate)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                ],

                SizedBox(
                  width: double.infinity,
                  child: shad.FormField<String>(
                    key: const shad.FormKey<String>('description'),
                    label: const Text('Description'),
                    child: shad.TextArea(
                      controller: descriptionController,
                      placeholder: const Text('Write a description...'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),

            actions: [
              shad.TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),

              shad.SubmitButton(
                child: Text(
                  task == null ? 'Create' : 'Save',
                ),
              ),
            ],
          );

          return shad.Form(
            onSubmit: (_, _) {
              final title = titleController.text.trim();

                if (title.isEmpty) {
                  _showTaskError(dialogContext, 'Title cannot be empty.');
                  return;
                }

              int? currentCount =
              int.tryParse(currentCountController.text.trim()) ?? 0;

              int? targetCount =
              int.tryParse(targetCountController.text.trim());

              // Si ambos campos están vacíos, no hay contador.
              if ((currentCountController.text.trim().isEmpty &&
                  targetCountController.text.trim().isEmpty) || targetCount == 1) {
                currentCount = null;
                targetCount = null;
              } else {
                if (targetCount == null) {
                  _showTaskError(dialogContext, 'Enter a valid Target Count.');
                  return;
                }

                if (currentCount < 0) {
                  _showTaskError(dialogContext, 'Current Count cannot be negative.');
                  return;
                }

                if (targetCount <= 0) {
                  _showTaskError(dialogContext, 'Target Count must be greater than 0.');
                  return;
                }

                if (currentCount > targetCount) {
                  _showTaskError(dialogContext, 'Current Count cannot exceed Target Count.');
                  return;
                }
              }

              if (questDueDate != null &&
                  dueDate != null &&
                  dueDate!.isAfter(questDueDate)) {
                _showTaskError(dialogContext, 'Task deadline cannot be later than the quest deadline.');
                return;
              }

              final description = descriptionController.text.trim();

              if (task == null) {
                final newTask = TaskModel(
                  title: title,
                  dueDate: dueDate,
                  currentCount: currentCount,
                  targetCount: targetCount,
                  description: description,
                );

                onTaskCreated?.call(newTask);
              } else {
                task.setTitle(title);
                task.setDueDate(dueDate);
                task.setCurrentCount(currentCount);
                task.setTargetCount(targetCount);
                task.setDescription(description);

                onTaskEdited?.call(task);
              }

              Navigator.pop(dialogContext);
            },
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450, maxHeight: 760),
                  child: dialog,
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

void _showTaskError(BuildContext context, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: shad.AlertDialog(
          title: const Text('Check task details'),
          content: Text(message),
          actions: [
            shad.PrimaryButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    ),
  );
}
