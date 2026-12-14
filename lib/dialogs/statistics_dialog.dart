import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

import '../services/player_service.dart';

void showStatisticsDialog(
    BuildContext context, {
      required PlayerService playerService,
    }) {
  const List<String> questTypeNames = [
    'Principal',
    'Secondary',
    'Repetitive',
  ];

  const List<Color> questTypeColors = [
    Colors.amber,
    Colors.lightGreen,
    Colors.cyan,
  ];

  Widget statRow(String label, int value, {bool indent = false}) {
    return Padding(
      padding: EdgeInsets.only(left: indent ? 16 : 0, bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$value'),
        ],
      ),
    );
  }

  showDialog<void>(
    context: context,
    builder: (dialogContext) => AnimatedBuilder(
      animation: playerService,
      builder: (context, child) {
        final statistics = playerService.statistics;
        final values = statistics.completedQuestsByType;

        final total = values.fold<int>(
          0, (sum, value) => sum + value,
        );

        final dialog = shad.AlertDialog(
          title: const Text('Player Statistics'),

          content: SizedBox(
            width: 400,
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total completed quests: $total'),

                  const SizedBox(height: 24),

                  if (total == 0)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Complete your first quest to see your statistics!',
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 35,
                          sections: List.generate(
                            values.length,
                                (index) {
                              final value = values[index];
                              final percentage = value / total * 100;

                              return PieChartSectionData(
                                value: value.toDouble(),
                                color: questTypeColors[index],
                                title: '${percentage.toStringAsFixed(1)}%',
                                radius: 85,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  ...List.generate(
                    values.length,
                        (index) {
                      final value = values[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: questTypeColors[index],
                                shape: BoxShape.circle,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(questTypeNames[index]),
                            ),

                            Text('$value'),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  const shad.Divider(),

                  const SizedBox(height: 16),

                  statRow('Quests created', statistics.questsCreated),
                  for (var i = 0; i < questTypeNames.length; i++)
                    statRow(questTypeNames[i], statistics.createdQuestsByType[i], indent: true),

                  const SizedBox(height: 8),
                  statRow('Tasks completed', statistics.tasksCompletedMain + statistics.tasksCompletedOverlay),
                  statRow('Main window', statistics.tasksCompletedMain, indent: true),
                  statRow('Overlay', statistics.tasksCompletedOverlay, indent: true),

                  const SizedBox(height: 8),
                  statRow('Experience gained (XP)', statistics.totalExperienceEarned),
                  statRow('Experience lost (XP)', statistics.experienceLost),
                  statRow('Health lost (HP)', statistics.healthLost),
                  statRow('Health recovered (HP)', statistics.healthRecovered),

                  const SizedBox(height: 8),
                  statRow('Energy spent', statistics.energySpent),
                  statRow('Lights On levels solved', statistics.levelsSolved),
                  statRow('Times overlay shown', statistics.overlayShows),
                ],
              ),
            ),
          ),

          actions: [
            shad.PrimaryButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: dialog,
          ),
        );
      },
    ),
  );
}
