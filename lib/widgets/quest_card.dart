import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;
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
  final Function(TaskModel, bool decrease) onTaskTap;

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
          onTaskTap: (_, _) {},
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
      child: shad.Card(
        padding: const EdgeInsets.all(14),
        fillColor: palette.card,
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
                shad.Tooltip(
                  tooltip: shad.TooltipContainer(
                    child: Text(widget.quest.paused ? 'Resume' : 'Pause'),
                  ).call,
                  child: shad.IconButton.ghost(
                    onPressed: widget.onTogglePause,
                    icon: Icon(
                      widget.quest.paused ? shad.LucideIcons.play : shad.LucideIcons.pause,
                      color: widget.quest.paused ? palette.completed : palette.pause,
                    ),
                  ),
                ),

                // Edit
                shad.Tooltip(
                  tooltip: const shad.TooltipContainer(child: Text('Edit Quest')).call,
                  child: shad.IconButton.ghost(
                    onPressed: widget.onEdit,
                    icon: const Icon(shad.LucideIcons.pencil),
                  ),
                ),


                // Archive Quest
                if(!widget.quest.completed)
                  shad.Tooltip(
                    tooltip: const shad.TooltipContainer(child: Text('Archive Quest')).call,
                    child: shad.IconButton.ghost(
                      icon: const Icon(shad.LucideIcons.archive),
                      onPressed: widget.onArchive,
                    ),
                  )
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
              child: shad.SecondaryBadge(child: Text('${widget.quest.experienceReward} EXP')),
            ),

            // =====================
            // ARCHIVE
            // =====================

            if (widget.quest.completed) ...[
              const SizedBox(height: 10),

              shad.Button.primary(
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
