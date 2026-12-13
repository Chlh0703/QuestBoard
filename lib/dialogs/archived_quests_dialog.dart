import 'package:material_ui/material_ui.dart';
import 'package:quest_board/controllers/quest_controller.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

void showArchivedQuestsDialog(
  BuildContext context, {
  required QuestController questController,
}) {
  const pageSize = 7;
  var page = 1;

  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: StatefulBuilder(
            builder: (context, setState) => AnimatedBuilder(
              animation: questController.listenable,
              builder: (context, child) {
                final archivedQuests = questController.archivedQuests;

                final totalPages =
                    (archivedQuests.length + pageSize - 1) ~/ pageSize;
                page = totalPages == 0 ? 1 : page.clamp(1, totalPages);
                final visibleQuests = archivedQuests
                    .skip((page - 1) * pageSize)
                    .take(pageSize)
                    .toList();

                return shad.AlertDialog(
                  title: const Text('Archived Quests'),

                  content: SizedBox(
                    width: 400,
                    child: archivedQuests.isEmpty
                      ? const Text(
                        'No archived quests.',
                        textAlign: TextAlign.center,
                      )
                      : ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight:
                              (MediaQuery.sizeOf(context).height - 180)
                                  .clamp(72.0, 320.0),
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: visibleQuests.length,
                            itemBuilder: (context, index) {
                              final quest = visibleQuests[index];

                              return shad.Basic(
                                theme: const shad.BasicTheme(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                ),
                                leading: const Icon(
                                  shad.LucideIcons.archive,
                                ),

                                title: Text(quest.title),

                                subtitle: Text(
                                  switch (quest.classification) {
                                    1 => 'Principal',
                                    2 => 'Secondary',
                                    3 => 'Repetitive',
                                    _ => 'Unknown',
                                  },
                                ),

                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    shad.Tooltip(
                                      tooltip: const shad.TooltipContainer(
                                        child: Text('Restore Quest'),
                                      ).call,
                                      child: shad.IconButton.ghost(
                                        icon: const Icon(
                                          shad.LucideIcons.archiveRestore,
                                          color: Colors.green,
                                        ),
                                        onPressed: () async {
                                          await questController
                                              .restoreQuest(quest);
                                        },
                                      ),
                                    ),

                                    shad.Tooltip(
                                      tooltip: const shad.TooltipContainer(
                                        child: Text('Delete permanently'),
                                      ).call,
                                      child: shad.IconButton.destructive(
                                        icon: const Icon(
                                          shad.LucideIcons.trash2,
                                          color: Colors.red,
                                        ),
                                        onPressed: () async {
                                          await questController
                                              .removeArchivedQuest(quest);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ),

                  actions: [
                    shad.Pagination(
                      page: page,
                      totalPages: totalPages,
                      onPageChanged: (value) => setState(() => page = value),
                    ),
                    shad.GhostButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('Close'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    },
  );
}
