import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

import '../models/game_constants.dart';

Future<bool?> showGameMainMenuDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => Center(
      child: SizedBox(
        width: 420,
        child: shad.AlertDialog(
          title: const Row(
            children: [
              Icon(shad.LucideIcons.puzzle),
              SizedBox(width: 12),
              Text('Lights On'),
            ],
          ),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  shad.LucideIcons.grid3x3,
                  size: 56,
                  color: Colors.indigo, //TODO: color decided by theme
                ),
                const SizedBox(height: 12),
                Text(
                  'Level Mode',
                  style: Theme.of(dialogContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Match your board (right) to the target (left).\n'
                  'Solve each board to unlock the next level.\n'
                  'The second series starts automatically.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text('${GameConstants.seriesCount} series · ${GameConstants.levelsPerSeries} levels each',),
              ],
            ),
          ),

          actions: [
            shad.GhostButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              leading: const Icon(shad.LucideIcons.undo2),
              child: Transform.translate(
                offset: const Offset(0, 2),
                child: const Text('Back'),
              ),
            ),
            shad.Spacer(),
            shad.PrimaryButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              leading: const Icon(shad.LucideIcons.play),
              child: Transform.translate(
                offset: const Offset(0, 2),
                child: const Text('Start'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
