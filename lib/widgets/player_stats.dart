import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../models/player_model.dart';

class PlayerStats extends StatelessWidget {
  final PlayerModel player;

  const PlayerStats({
    super.key,
    required this.player,
  });

  @override
  Widget build(BuildContext context) {
    final maxExperience =
    player.experienceRequiredForNextLevel();

    final expProgress = maxExperience > 0
        ? (player.experience / maxExperience).clamp(0.0, 1.0)
        : 0.0;

    final healthProgress = player.maxHealth > 0
        ? (player.currentHealth / player.maxHealth).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Colors.black,
            width: 1,
          ),
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.35),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar
            const Avatar(
              initials: 'QB',
              size: 140,
              borderRadius: 70,
            ),

            const SizedBox(height: 20),

            // Level
            Row(
              children: [
                const Text(
                  'LV',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${player.level}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // EXP
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'EXP',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 6),

            SizedBox(
              width: double.infinity,
              height: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Progress(progress: expProgress),
              ),
            ),

            const SizedBox(height: 5),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${player.experience} / $maxExperience',
              ),
            ),

            const SizedBox(height: 25),

            // HP
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'HP',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 6),

            SizedBox(
              width: double.infinity,
              height: 10,
              child:  ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Progress(progress: healthProgress),
              ),
            ),

            const SizedBox(height: 5),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${player.currentHealth} / ${player.maxHealth}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
