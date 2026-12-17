import 'quest_model.dart';
import 'task_model.dart';

QuestModel createTutorialQuest() => QuestModel(
  title: 'Welcome to Quest Board',
  classification: 1,
  experienceReward: 1000,
  tasks: [
    TaskModel(
      title: 'Start here',
      description: 'Tick this step now. Then tick each remaining step after you try it.',
    ),
    TaskModel(
      title: 'Create your first quest',
      description: 'Click +, enter a title and set Experience to 30. Choose Principal for this practice quest.\n'
          'Principal and Secondary help you group quests by priority. Repetitive quests repeat at the interval you choose.\n'
          'Click Add Task and enter a title. For a task like “Read three chapters”, set the target count to 3 and tick it once per chapter. Save the task, then click Create.',
    ),
    TaskModel(
      title: 'Edit a task and plan a reminder',
      description: 'Click the pencil on your practice quest. Choose a due date and reminder. To change a task description or target count, click the pencil beside that task.',
    ),
    TaskModel(
      title: 'Explore repeating quests',
      description: 'Click + and choose Repetitive. Try the Repeat every setting and the dates. Click Create to keep the routine or Cancel to leave it.',
    ),
    TaskModel(
      title: 'Try the overlay',
      description: 'Press Ctrl + S to see your pinned quests. Use the pin button on a quest to remove it from the overlay or add it back.\n'
          'Move the pointer away and the overlay will hide after a few seconds. You can change the shortcut in Settings.',
    ),
    TaskModel(
      title: 'Earn XP and energy',
      description: 'Complete every task in your practice quest. A 30 XP quest gives you 3 energy to spend in Lights On.',
    ),
    TaskModel(
      title: 'Play Lights On',
      description: 'Click the puzzle icon, then Start. Click cells on Your board (right) until it matches Target (left).\n'
          'Each click costs 1 energy and changes the cells shown in the brush pattern.',
    ),
    TaskModel(
      title: 'Review your progress',
      description: 'Click the chart icon beside Lights On to open Statistics and see your progress.',
    ),
    TaskModel(
      title: 'Archive and restore',
      description: 'Click the archive icon on your practice quest. Open Archived Quests and click Restore to bring it back to the board.',
    ),
  ],
);
