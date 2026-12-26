import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

import '../controllers/player_controller.dart';
import '../models/achievement_model.dart';

void showAchievementsDialog(
    BuildContext context, {
      required PlayerController playerController,
    }) {
  showDialog(
    context: context,
    builder: (dialogContext) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: AnimatedBuilder(
          animation: playerController.achievementsListenable,
          builder: (context, child) {
            final achievements = playerController.achievements;

            return shad.AlertDialog(
              title: const Row(
                children: [
                  Icon(shad.LucideIcons.trophy),
                  SizedBox(width: 12),
                  Text('Achievements'),
                ],
              ),

              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Progreso global.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Unlocked achievements'),

                        Text(
                          '${playerController.unlockedCount}'
                          ' / ${playerController.totalAchievements}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 10,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: shad.Progress(
                          progress: playerController.completionPercentage,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Lista de achievements.
                    if (achievements.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No achievements available yet.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: achievements.length,
                          separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final achievement = achievements[index];

                            return _buildAchievementTile(achievement);
                          },
                        ),
                      ),
                  ],
                ),
              ),

              actions: [
                shad.Button.ghost(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

Widget _buildAchievementTile(AchievementModel achievement) {
  final unlocked = achievement.unlocked;
  final unlockedAt = achievement.unlockedAt;

  return shad.Basic(
    theme: const shad.BasicTheme(
      padding: EdgeInsets.symmetric(vertical: 12),
    ),

    leading: CircleAvatar(
      backgroundColor: unlocked
          ? Colors.amber.withValues(alpha: 0.2)
          : Colors.grey.withValues(alpha: 0.15),
      child: Icon(
        unlocked
            ? shad.LucideIcons.trophy
            : shad.LucideIcons.lockKeyhole,
        color: unlocked ? Colors.amber.shade800 : Colors.grey,
      ),
    ),

    title: Text(
      achievement.title,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: unlocked ? null : Colors.grey,
      ),
    ),

    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),

        Text(achievement.description),

        if (unlocked && unlockedAt != null) ...[
          const SizedBox(height: 4),

          Text(
            'Unlocked: ${_formatDate(unlockedAt)}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.green,
            ),
          ),
        ],
      ],
    ),

    trailing: unlocked
        ? const Icon(
      shad.LucideIcons.circleCheckBig,
      color: Colors.green,
    )
        : const Icon(
      shad.LucideIcons.lockKeyhole,
      color: Colors.grey,
    ),
  );
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');

  return '$day/$month/${date.year}';
}
