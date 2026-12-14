import 'quest_model.dart';
import 'task_model.dart';

QuestModel createTutorialQuest() => QuestModel(
  title: 'Welcome to Quest Board',
  classification: 1,
  experienceReward: 1000,
  tasks: [
    TaskModel(
      title: 'Start here',
      description: 'Tick each step after completing it. Just like this one after finishing reading.',
    ),
    TaskModel(
      title: 'Create your first quest',
      description: 'Click + and start creating your first quest.\n'
          'Every quest must have at least one task.\n'
          'Every task have a count in case .... TODO \n'
          'There are 3 types of quest, Principal, Secondary and Repetitive\n'
          'Principal and Secondary are just some separations so it helps to separate the priority\n'
          'Repetitive quest will reset every X days (as you selected) at 00:00.\n',
    ),
    TaskModel(
      title: 'Edit a task and plan a reminder',
      description: 'Use the pencil on your recently created quest.\n'
          'Explore the deadline and reminder options. Edit a task to add a description or a target count.',
    ),
    TaskModel(
      title: 'Explore repeating quests',
      description: 'Open + and choose R, which stands for Repetitive.\n'
          'Look at the dates to save a real routine. Or you can actually just close it',
    ),
    TaskModel(
      title: 'Try the overlay',
      description: 'As you can see every Quest has a Play Bottom.\n'
          'A quest is shown in the overlay only if it\'s not paused\n'
          'Open overlay simply by clicking control + S, this is the default hotkey setting, you can change it later',
    ),
    TaskModel(
      title: 'Earn XP and energy',
      description: 'Finish every task in your practice quest.\n'
          'You should get EXP and a new value: Energy!',
    ),
    TaskModel(
      title: 'Play Lights On',
      description: 'Find the puzzle bottom, click on it, then Start, this is Lights On, a small puzzle game.\n'
          'With the energy you just gained from completing a quest, you can play the game\n'
          'Lights On is a game that the goal is to light your table to be the same with the target table.'
          'Every click uses one energy, there\'s 15 levels per series, once your in the second series the game will get more interesting'
    ),
    TaskModel(
      title: 'Review your progress',
      description: 'You can review your progress clicking on TODO: ....',
    ),
    TaskModel(
      title: 'Archive and restore',
      description: 'Quests can be archived, in case you wanna use them later or you can just delete them after archiving them',
    ),
  ],
);
