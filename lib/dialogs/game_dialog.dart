import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

import '../controllers/game_controller.dart';
import '../models/game_constants.dart';

Future<void> showGameDialog(
  BuildContext context, {
  required GameController gameController,
}) {
  const binaryColors = [Colors.white, Colors.amber];
  const colorCycle = [Colors.white, Colors.red, Colors.green, Colors.blue,];

  Future<void> continueGame(BuildContext context) async {
    if (!await gameController.advanceToNextLevel() && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> confirmForfeit(BuildContext context) async {
    final targetLevel = gameController.forfeitTargetLevel;
    final levelsBack = gameController.levelNumber - targetLevel;
    final consequence = levelsBack == 0
        ? 'You are already at level 1, so this will restart it.'
        : 'You will go back $levelsBack levels to level $targetLevel.';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: shad.AlertDialog(
            title: const Text('Forfeit level?'),
            content: Text(
              '$consequence Your board and brush will reset.',
            ),
            actions: [
              shad.TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              shad.DestructiveButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Forfeit'),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      await gameController.forfeitLevel();
    }
  }

  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900, maxHeight: 650),
          child: LayoutBuilder(
            builder: (context, bounds) => AnimatedBuilder(
              animation: gameController,
              builder: (context, child) {
                final target = gameController.target;
                final brush = gameController.brush;
                final colors = gameController.stateCount == 2 ? binaryColors : colorCycle;

                return shad.AlertDialog(
                  padding: EdgeInsets.zero,
                  content: SizedBox(
                    width: bounds.maxWidth - 2,
                    height: bounds.maxHeight - 2,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Lights On',
                                      style: Theme.of(context).textTheme.headlineSmall,
                                    ),
                                    Text(
                                      'Series ${gameController.seriesNumber} · '
                                      'Level ${gameController.levelInSeries} / ${GameConstants.levelsPerSeries} · '
                                      'Energy ${gameController.energyRemaining}',
                                    ),
                                    Text(
                                      'Generation clicks: ${gameController.generationClicks} · '
                                      'Clicks used: ${gameController.clicksUsed}',
                                    ),
                                  ],
                                ),
                              ),
                              Tooltip(
                                message: 'Filled squares change when you tap the center cell.',
                                child: Column(
                                  children: [
                                    const Text('Brush pattern'),
                                    Table(
                                      defaultColumnWidth: const FixedColumnWidth(14),
                                      border: TableBorder.all(color: Theme.of(context).dividerColor),
                                      children: [
                                        for (var row = 0; row < GameConstants.brushWidth; row++)
                                          TableRow(children: [
                                            for (var col = 0; col < GameConstants.brushWidth; col++)
                                              Container(
                                                height: 14,
                                                color: brush[row * GameConstants.brushWidth + col] == 1
                                                    ? Theme.of(context).colorScheme.primary
                                                    : Theme.of(context).colorScheme.surface,
                                              ),
                                          ]),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Exit game',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Expanded(
                            child: Row(
                              children: [
                                _BoardPanel(
                                  title: 'Target',
                                  cells: target,
                                  colors: colors,
                                ),
                                const SizedBox(width: 28),
                                _BoardPanel(
                                  title: 'Your board',
                                  cells: gameController.board,
                                  colors: colors,
                                  onTap: gameController.tapCell,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              shad.OutlineButton(
                                onPressed: gameController.restartLevel,
                                leading: const Icon(shad.LucideIcons.rotateCcw),
                                child: const Text('Restart'),
                              ),
                              const SizedBox(width: 8),
                              shad.GhostButton(
                                onPressed: () => confirmForfeit(context),
                                leading: const Icon(shad.LucideIcons.rewind),
                                child: const Text('Forfeit'),
                              ),
                              const Spacer(),
                              if (gameController.isSolved) ...[
                                Text('Level complete!', style: Theme.of(context).textTheme.bodyMedium),
                                const SizedBox(width: 8),
                                shad.PrimaryButton(
                                  onPressed: () => continueGame(context),
                                  leading: Icon(
                                    gameController.isLastLevel ? shad.LucideIcons.check : shad.LucideIcons.arrowRight,
                                  ),
                                  child: Text(
                                    gameController.isLastLevel ? 'Finish' : 'Next level',
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (gameController.stateCount > 2) ...[
                            const SizedBox(height: 8),
                            const Wrap(
                              spacing: 16,
                              children: [
                                _ColorLegend(color: Colors.red, label: 'Red'),
                                _ColorLegend(color: Colors.blue, label: 'Blue'),
                                _ColorLegend(color: Colors.green, label: 'Green'),
                                _ColorLegend(color: Colors.white, label: 'Empty'),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class _BoardPanel extends StatelessWidget {
  final String title;
  final List<int> cells;
  final List<Color> colors;
  final Future<void> Function(int row, int column)? onTap;

  const _BoardPanel({
    required this.title,
    required this.cells,
    required this.colors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: GameConstants.boardCellCount,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: GameConstants.boardWidth,
                    crossAxisSpacing: 5,
                    mainAxisSpacing: 5,
                  ),
                  itemBuilder: (context, index) {
                    final row = index ~/ GameConstants.boardWidth;
                    final column = index % GameConstants.boardWidth;

                    return Material(
                      color: colors[cells[index]],
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: onTap == null
                            ? null
                            : () async => onTap!(row, column),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black54),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ColorLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.black54),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label),
      ],
    );
  }
}
