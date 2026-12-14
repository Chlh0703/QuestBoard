import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:quest_board/controllers/quest_controller.dart';

import '../models/quest_model.dart';
import '../models/task_model.dart';
import '../services/datetime_service.dart';

import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;
import 'task_dialog.dart';

void showQuestDialog(
    BuildContext context, {
      required QuestController questController,
      QuestModel? quest,
    }) {
  final titleController = TextEditingController(
    text: quest?.title ?? '',
  );

  final experienceController = TextEditingController(
    text: quest?.experienceReward.toString() ?? '',
  );

  final repeatIntervalController = TextEditingController(
    text: quest != null &&
        quest.startDate != null &&
        quest.dueDate != null
        ? quest.dueDate!
        .difference(quest.startDate!)
        .inDays
        .toString()
        : '',
  );

  int classification = quest?.classification ?? 1;
  int reminderMinutesBefore = quest?.reminderMinutesBefore ?? 120;

  DateTime? startDate =
      quest?.startDate ?? DateTimeService.startOfDay(DateTime.now());

  DateTime? dueDate = quest?.dueDate;

  DateTime? repeatEnd = quest?.repeatEnd;

  final List<TaskModel> tasks = quest?.tasks
      .map(
        (task) => TaskModel(
      id: task.id,
      title: task.title,
      completed: task.completed,
      dueDate: task.dueDate,
      currentCount: task.currentCount,
      targetCount: task.targetCount,
      description: task.description,
    ),
  )
      .toList() ??
      [];

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          const reminders = {
            QuestModel.noReminder: 'No reminder',
            0: 'At the deadline',
            15: '15 minutes before',
            30: '30 minutes before',
            60: '1 hour before',
            120: '2 hours before',
            1440: '1 day before',
          };

          final dialog = shad.AlertDialog(
            title: Text(quest == null ? 'New Quest' : 'Edit Quest',
                style: const TextStyle(fontSize: 20)),
            content: SizedBox(
              width: 720,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: shad.FormField<String>(
                                key: const shad.FormKey<String>('title'),
                                label: const Text('Title'),
                                child: shad.TextField(controller: titleController, autofocus: true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: shad.FormField<String>(
                                key: const shad.FormKey<String>('experience'),
                                label: const Text('Experience'),
                                child: shad.TextField(
                                  controller: experienceController,
                                  placeholder: const Text('1 - 1000'),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 40,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 4,
                            children: [
                              for (final (value, label) in const [(1, 'Principal'), (2, 'Secondary'), (3, 'Repetitive')])
                                Expanded(
                                  child: shad.Toggle(
                                    value: classification == value,
                                    style: const shad.ButtonStyle.outline(density: shad.ButtonDensity.compact),
                                    onChanged: (selected) {
                                      if (!selected) return;
                                      setState(() {
                                        classification = value;
                                        if (classification == 3) {
                                          dueDate = null;
                                          for (final task in tasks) {
                                            task.setDueDate(null);
                                          }
                                        }
                                      });
                                    },
                                    child: Center(child: Text(label)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text('Reminder before task deadlines'),
                        const SizedBox(height: 4),
                        shad.Select<int>(
                          value: reminderMinutesBefore,
                          itemBuilder: (_, value) => Text(reminders[value] ?? '$value minutes before'),
                          popup: (_) => shad.SelectPopup(
                            items: shad.SelectItemList(children: [
                              for (final option in reminders.entries)
                                shad.SelectItemButton(value: option.key, child: Text(option.value)),
                            ]),
                          ),
                          onChanged: (value) {
                            if (value != null) setState(() => reminderMinutesBefore = value);
                          },
                        ),
                        const SizedBox(height: 12),
                        if (classification == 3) ...[
                          Row(
                            children: [
                              const Text('Repeat every:'),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 68,
                                child: shad.TextField(
                                  controller: repeatIntervalController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  onChanged: (value) {
                                    setState(() {
                                      final days = int.tryParse(value);
                                      if (days != null && days > 0) {
                                        dueDate = startDate.add(Duration(days: days));
                                      }
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('Days'),
                            ],
                          ),
                          if (repeatIntervalController.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(children: [
                              const Text('Until:'),
                              const SizedBox(width: 8),
                              Expanded(child: shad.DatePicker(
                                mode: shad.PromptMode.popover,
                                value: repeatEnd,
                                stateBuilder: (day) => day.isBefore(DateTimeService.startOfDay(startDate)) ||
                                        day.isAfter(DateTime(2100))
                                    ? shad.DateState.disabled : shad.DateState.enabled,
                                onChanged: (day) => setState(() => repeatEnd = day),
                              )),
                            ]),
                          ],
                        ] else ...[
                          const Text('Due Date'),
                          const SizedBox(height: 4),
                          Row(children: [
                            Expanded(
                              flex: 3,
                              child: shad.DatePicker(
                                value: dueDate,
                                mode: shad.PromptMode.popover,
                                stateBuilder: (day) {
                                  final today = DateTimeService.startOfDay(DateTime.now());
                                  return day.isBefore(today) || day.isAfter(DateTime(today.year + 10))
                                      ? shad.DateState.disabled : shad.DateState.enabled;
                                },
                                onChanged: (day) {
                                  setState(() {
                                    final time = dueDate;
                                    dueDate = day == null ? null : time == null
                                        ? DateTimeService.endOfDay(day)
                                        : DateTime(day.year, day.month, day.day, time.hour, time.minute);
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: shad.TimePicker(
                                value: dueDate == null ? null : shad.TimeOfDay.fromDateTime(dueDate!),
                                mode: shad.PromptMode.popover,
                                placeholder: const Text('Time'),
                                enabled: dueDate != null,
                                onChanged: (time) {
                                  final day = dueDate;
                                  if (day == null || time == null) return;
                                  setState(() => dueDate = DateTime(day.year, day.month, day.day, time.hour, time.minute));
                                },
                              ),
                            ),
                            if (dueDate != null)
                              IconButton(
                                tooltip: 'Remove deadline',
                                icon: const Icon(shad.LucideIcons.x),
                                onPressed: () => setState(() => dueDate = null),
                              ),
                          ]),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Tasks'),
                        const SizedBox(height: 8),
                        if (tasks.isNotEmpty)
                          ConstrainedBox(
                            constraints: BoxConstraints(maxHeight:
                                (MediaQuery.sizeOf(context).height - 240).clamp(64.0, 290.0)),
                            child: Material(
                              type: MaterialType.transparency,
                              child: ListView.builder(
                                // Keep short lists compact; longer lists use the bounded viewport.
                                shrinkWrap: tasks.length <= 3,
                                itemCount: tasks.length,
                                itemBuilder: (context, index) {
                                  final task = tasks[index];
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(task.title),
                                    subtitle: task.dueDate == null ? null
                                        : Text(DateTimeService.formatDateTime(task.dueDate!)),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Edit task',
                                          icon: const Icon(shad.LucideIcons.pencil),
                                          onPressed: () => showTaskDialog(
                                            context,
                                            questClassification: classification,
                                            questDueDate: dueDate,
                                            task: task,
                                            onTaskEdited: (_) => setState(() {}),
                                          ),
                                        ),
                                        Tooltip(
                                          message: 'Delete task',
                                          child: shad.IconButton.destructive(
                                            icon: const Icon(shad.LucideIcons.trash2),
                                            onPressed: () => setState(() => tasks.remove(task)),
                                          ),
                                        ),

                                        const shad.SizedBox(width: 12,)
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        shad.OutlineButton(
                          leading: const Icon(shad.LucideIcons.plus),
                          onPressed: () => showTaskDialog(
                            context,
                            questClassification: classification,
                            questDueDate: dueDate,
                            onTaskCreated: (task) => setState(() => tasks.add(task)),
                          ),
                          child: const Text('Add Task'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              shad.TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              shad.SubmitButton(child: Text(quest == null ? 'Create' : 'Save')),
            ],
          );

          return shad.Form(
            onSubmit: (_, _) {
              final experience =
                  int.tryParse(experienceController.text) ?? 0;

              if (experience < 1 || experience > 1000) {
                _showQuestError(dialogContext, 'Experience must be between 1 and 1000.',);
                return;
              }

              if (titleController.text.trim().isEmpty) {
                _showQuestError(dialogContext, 'Title cannot be empty.');
                return;
              }

              if (classification == 3 && dueDate == null){
                _showQuestError(dialogContext, 'Repetitive Quests must have a repeat Interval');
                return;
              }

              // Create quest
              if (quest == null) {
                questController.addQuest(
                  QuestModel(
                    title: titleController.text.trim(),
                    experienceReward: experience,
                    classification: classification,
                    tasks: tasks,
                    dueDate: dueDate,
                    startDate: startDate,
                    repeatEnd: repeatEnd,
                    reminderMinutesBefore: reminderMinutesBefore,
                  ),
                );
              } else {
                // Edit quest
                questController.updateQuest(
                  quest.id,
                  newTitle: titleController.text.trim(),
                  newExpReward: experience,
                  newClassification: classification,
                  newTasks: tasks,
                  newDueDate: dueDate,
                  newRepeatEnd: repeatEnd,
                  newReminderMinutesBefore: reminderMinutesBefore,
                );
              }

              Navigator.pop(dialogContext);
            },
            child: Center(
              child: Padding(padding: const EdgeInsets.all(16), child: dialog),
            ),
          );
        },
      );
    },
  );
}

void _showQuestError(BuildContext context, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: shad.AlertDialog(
          title: const Text('Check quest details'),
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
