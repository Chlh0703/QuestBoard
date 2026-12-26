import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

import '../controllers/player_controller.dart';
import '../theme/quest_board_palette.dart';
import '../controllers/quest_controller.dart';
import '../controllers/game_controller.dart';
import '../dialogs/achievements_dialog.dart';
import '../dialogs/configuration_dialog.dart';
import '../widgets/player_stats.dart';
import '../widgets/quest_list.dart';
import '../dialogs/statistics_dialog.dart';
import '../dialogs/quest_dialog.dart';
import '../dialogs/archived_quests_dialog.dart';
import '../dialogs/game_dialog.dart';
import '../dialogs/game_menu_dialog.dart';

class HomeScreen extends StatelessWidget {
  final QuestController questController;
  final PlayerController playerController;
  final GameController gameController;

  const HomeScreen({
    super.key,
    required this.questController,
    required this.playerController,
    required this.gameController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: questController.listenable,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: BoardAppearance.maybeOf(context)?.board ?? QuestBoardPalette.brown.board,

          floatingActionButton: Tooltip(
            message: 'New quest',
            child: shad.IconButton.primary(
              icon: const Icon(shad.LucideIcons.plus, size: 42,),
              onPressed: () {
                showQuestDialog(
                  context,
                  questController: questController,
                );
              },
            ),
          ),

          body: Row(
            children: [
              // Player
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: AnimatedBuilder(
                        animation: playerController.playerListenable,
                        builder: (context, child) {
                          return PlayerStats(
                            player: playerController.player,
                          );
                        },
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          shad.Tooltip(
                            tooltip: const shad.TooltipContainer(
                                child: Text('Lights On game'),
                            ).call,
                            child: shad.IconButton.primary(
                              density: shad.ButtonDensity.icon,
                              icon: Icon(
                                shad.LucideIcons.puzzle,
                                color: Colors.grey,
                                size: 34,
                              ),
                              onPressed: () async {
                                final shouldStart =
                                await showGameMainMenuDialog(context);
                                if (shouldStart != true || !context.mounted) {
                                  return;
                                }
                                await showGameDialog(
                                  context,
                                  gameController: gameController,
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 14),

                          shad.Tooltip(
                            tooltip: const shad.TooltipContainer(
                              child: Text('Statistics'),
                            ).call,
                            child: shad.IconButton.primary(
                              density: shad.ButtonDensity.icon,
                              icon: Icon(
                                shad.LucideIcons.chartColumn,
                                color: BoardAppearance.maybeOf(context)?.brightness == Brightness.dark
                                    ? Colors.black
                                    : Colors.white,
                                size: 34,
                              ),
                              onPressed: () {
                                showStatisticsDialog(context, playerController: playerController,);
                              },
                            ),
                          ),

                          const SizedBox(width: 14),

                          shad.Tooltip(
                            tooltip: const shad.TooltipContainer(
                              child: Text('Achievements'),
                            ).call,
                            child: shad.IconButton.primary(
                              density: shad.ButtonDensity.icon,
                              icon: const Icon(
                                shad.LucideIcons.trophy,
                                color: Colors.amber,
                                size: 34,
                              ),
                              onPressed: () {
                                showAchievementsDialog(context, playerController: playerController,);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Quests
              Expanded(
                flex: 8,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Título y botón de misiones archivadas
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'QUESTS',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(width: 12),

                          shad.Tooltip(
                            tooltip: const shad.TooltipContainer(
                              child: Text('Archived Quests'),
                            ).call,
                            child: shad.IconButton.ghost(
                              density: shad.ButtonDensity.icon,
                              icon: const Icon(shad.LucideIcons.archive,),
                              onPressed: () {
                                showArchivedQuestsDialog(context, questController: questController);
                              },
                            ),
                          ),

                          const SizedBox(width: 4),

                          shad.Tooltip(
                            tooltip: const shad.TooltipContainer(
                              child: Text('Settings'),
                            ).call,
                            child: shad.IconButton.ghost(
                              density: shad.ButtonDensity.icon,
                              icon: const Icon(shad.LucideIcons.settings,),
                              onPressed: () {
                                showConfigurationDialog(context, questController: questController);
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Expanded(
                        child: QuestList(
                          quests: questController.quests,

                          // Pin / Unpin
                          onTogglePin: (quest) {
                            questController.toggleQuestPin(quest);
                          },

                          // Edit
                          onQuestEdit: (quest) {
                            showQuestDialog(
                              context,
                              questController: questController,
                              quest: quest,
                            );
                          },

                          // Archive Quest
                          onQuestArchive: (quest) {
                            questController.archiveQuest(quest);
                          },
                          onQuestDelete: (quest) {
                             questController.removeArchivedQuest(quest);
                            },
                          // Change Completion On Task
                          onTaskTap: (quest, task, decrease) {
                            questController.completeTask(quest.id, task.id, decrease: decrease);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
