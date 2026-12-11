import 'package:material_ui/material_ui.dart';
import '../theme/quest_board_palette.dart';
import 'package:quest_board/services/player_service.dart';

import '../controllers/quest_controller.dart';
import '../services/game_service.dart';
import '../dialogs/achievements_dialog.dart';
import '../dialogs/configuration_dialog.dart';
import '../services/player_achievements.dart';
import '../widgets/player_stats.dart';
import '../widgets/quest_list.dart';
import '../dialogs/statistics_dialog.dart';
import '../dialogs/quest_dialog.dart';
import '../dialogs/archived_quests_dialog.dart';
import '../dialogs/game_dialog.dart';
import '../dialogs/game_menu_dialog.dart';

class HomeScreen extends StatelessWidget {
  final QuestController questController;
  final PlayerService playerService;
  final PlayerAchievements playerAchievements;
  final GameService gameService;

  const HomeScreen({
    super.key,
    required this.questController,
    required this.playerService,
    required this.playerAchievements,
    required this.gameService,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: questController.listenable,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: BoardAppearance.maybeOf(context)?.board ?? QuestBoardPalette.brown.board,

          floatingActionButton: FloatingActionButton(
            onPressed: () {
              showQuestDialog(
                context,
                questController: questController,
              );
            },
            child: const Icon(Icons.add),
          ),

          body: Row(
            children: [
              // Player
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: PlayerStats(
                        player: playerService.player,
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          IconButton(
                            tooltip: 'Lights On game',
                            icon: const Icon(Icons.extension_outlined),
                            onPressed: () async {
                              final shouldStart =
                              await showGameMainMenuDialog(context);
                              if (shouldStart != true || !context.mounted) {
                                return;
                              }
                              await showGameDialog(
                                context,
                                gameService: gameService,
                              );
                            },
                            iconSize: 28,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.grey.shade700,
                              fixedSize: const Size(56, 56),
                            ),
                          ),

                          const SizedBox(width: 14),

                          // Statistics
                          IconButton(
                            tooltip: 'Statistics',
                            onPressed: () {
                              showStatisticsDialog(context, playerService: playerService,);
                            },
                            icon: const Icon(Icons.bar_chart),
                            iconSize: 28,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black87,
                              fixedSize: const Size(56, 56),
                            ),
                          ),

                          const SizedBox(width: 14),

                          // Achievements
                          IconButton(
                            tooltip: 'Achievements',
                            onPressed: () {
                              showAchievementsDialog(context, playerAchievements: playerAchievements,);
                            },
                            icon: const Icon(Icons.emoji_events_outlined),
                            iconSize: 28,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.amber.shade800,
                              fixedSize: const Size(56, 56),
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

                          IconButton(
                            tooltip: 'Archived quests',
                            icon: const Icon(Icons.archive_outlined),
                            onPressed: () {
                              showArchivedQuestsDialog(context, questController: questController);
                            },
                          ),

                          const SizedBox(width: 4),

                          IconButton(
                            tooltip: 'Settings',
                            onPressed: () {
                              showConfigurationDialog(context);
                            },
                            icon: const Icon(Icons.settings),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Expanded(
                        child: QuestList(
                          quests: questController.quests,

                          // Pause / resume
                          onTogglePause: (quest) {
                            questController.resumePauseQuest(quest.id);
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
