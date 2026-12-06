import 'dart:async';

import 'package:flutter/material.dart';
import '../theme/quest_board_palette.dart';
import 'package:quest_board/services/datetime_service.dart';
import 'package:quest_board/widgets/task_list.dart';

import '../models/quest_model.dart';
import '../models/task_model.dart';

class QuestCard extends StatefulWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onArchive;
  final VoidCallback onTogglePause;
  final Function(TaskModel) onTaskTap;

  final QuestModel quest;

  const QuestCard({
    super.key,
    required this.quest,
    required this.onEdit,
    required this.onDelete,
    required this.onArchive,
    required this.onTogglePause,
    required this.onTaskTap,
  });

  QuestCard.preview({Key? key})
      : this(
          key: key,
          quest: _sample,
          onEdit: _noop,
          onDelete: _noop,
          onArchive: _noop,
          onTogglePause: _noop,
          onTaskTap: (_) {},
        );

  static final _sample = QuestModel(
    title: 'Prepare for the expedition',
    experienceReward: 50,
    paused: false,
    tasks: [
      TaskModel(title: 'Pack supplies', completed: true),
      TaskModel(title: 'Choose a route'),
    ],
  );

  static void _noop() {}

  @override
  State<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<QuestCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Actualizamos el contador cada segundo.
    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) {
        if (widget.quest.dueDate != null && mounted) {
          setState(() {});
        }
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final palette = BoardAppearance.maybeOf(context) ?? QuestBoardPalette.brown;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(10),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // =====================
            // QUEST HEADER
            // =====================

            // Quest title
            Text(
              widget.quest.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: widget.quest.completed
                    ? palette.completed
                    : palette.text,
                decoration: widget.quest.completed
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            Row(
              children: [
                // Play / Pause
                IconButton(
                  onPressed: widget.onTogglePause,
                  icon: Icon(
                    widget.quest.paused
                        ? Icons.play_arrow
                        : Icons.pause,
                  ),
                  color: widget.quest.paused
                      ? palette.completed
                      : palette.pause,
                  tooltip: widget.quest.paused
                      ? 'Resume'
                      : 'Pause',
                ),

                // Edit
                IconButton(
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit),
                ),

                // Archive Quest
                if(!widget.quest.completed)
                  IconButton(
                    tooltip: 'Archive Quest',
                    icon: const Icon(Icons.archive_outlined),
                    onPressed: widget.onArchive,
                  ),
              ],
            ),

            // =====================
            // DEADLINE
            // =====================

            if (widget.quest.dueDate != null)
              Text(
                DateTimeService.formatRemainingTime(widget.quest.dueDate),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: widget.quest.completed
                      ? palette.completed
                      : palette.text,
                ),
              ),

            const SizedBox(height: 8),

            // =====================
            // TASKS
            // =====================

            TaskList(
              tasks: widget.quest.tasks,
              onTaskTap: widget.onTaskTap,
            ),

            const SizedBox(height: 10),

            // =====================
            // REWARD
            // =====================

            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${widget.quest.experienceReward} EXP',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: widget.quest.completed
                        ? palette.completed
                        : palette.text,
                    decoration: widget.quest.completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
            ),

            // =====================
            // ARCHIVE
            // =====================

            if (widget.quest.completed) ...[
              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: widget.onArchive,
                child: const Text('Archive'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}