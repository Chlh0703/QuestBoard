import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;
import '../theme/quest_board_palette.dart';
import 'package:quest_board/services/datetime_service.dart';

import '../models/task_model.dart';

class TaskCard extends StatefulWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onDecrease;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDecrease,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = BoardAppearance.maybeOf(context);
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHovered = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: isHovered
                ? Colors.black.withValues(alpha: 0.25)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child:Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  shad.Icon(
                    widget.task.completed
                        ? shad.LucideIcons.squareCheck
                        : shad.LucideIcons.square,
                    color: widget.task.completed
                        ? (palette?.completed ?? Colors.green)
                        : (palette?.text ?? Colors.white),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: shad.Text(
                      widget.task.title,
                      style: TextStyle(
                        color: widget.task.completed
                            ? (palette?.text ?? Colors.white54)
                            : (palette?.text ?? Colors.white),
                        decoration: widget.task.completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                  if (widget.task.targetCount != null && (widget.task.currentCount ?? 0) > 0) ...[
                    IconButton.outlined(
                      tooltip: 'Decrease count by 1',
                      onPressed: widget.onDecrease,
                      icon: const Icon(shad.LucideIcons.minus),
                      style: IconButton.styleFrom(
                        foregroundColor: palette?.text ?? Colors.white,
                        side: BorderSide(color: (palette?.text ?? Colors.white).withValues(alpha: 0.6)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        fixedSize: const Size.square(28),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (widget.task.currentCount != null && widget.task.targetCount != null)
                    shad.Text(
                      '${widget.task.currentCount} / ${widget.task.targetCount}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: widget.task.completed
                            ? (palette?.completed ?? Colors.green)
                            : (palette?.text ?? Colors.white),
                      ),
                    ),

                  const SizedBox(width: 12),

                  if (widget.task.dueDate != null)
                    shad.Text(
                      DateTimeService.formatRemainingTime(widget.task.dueDate),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: widget.task.completed
                            ? (palette?.completed ?? Colors.green)
                            : (palette?.text ?? Colors.white),
                      ),
                    ),

                  const SizedBox(height: 6),
                ],
              ),
              const SizedBox(height: 6),
              if (widget.task.description != null)
                shad.Text(widget.task.description!,
                  style: TextStyle(
                  fontSize: 12,
                  color: palette?.text ?? Colors.grey,
                ),
                ),
            ]
          ),
        ),
      ),
    );
  }
}
