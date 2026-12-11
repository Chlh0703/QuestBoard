import 'package:material_ui/material_ui.dart';
import 'package:quest_board/models/task_model.dart';
import '../models/quest_model.dart';
import 'overlay_quest_card.dart';

class OverlayQuestList extends StatelessWidget { // Stateless widget: dadas no se guardan aqui esto es escencialmente una "imagen"
  final Function(QuestModel, TaskModel, bool decrease) onTaskTap;

  final List<QuestModel> quests;

  const OverlayQuestList({
    super.key, // La "id" de esta classe
    required this.quests,
    required this.onTaskTap,
  });

  @override
  Widget build(BuildContext context) { // Como se construye la "imagen"
    return SingleChildScrollView(
        child :Column(
          crossAxisAlignment: CrossAxisAlignment.start, // El axis, en este caso pegado a la izquierda
          children:
            quests.where((quest) => !quest.paused).map((quest) => OverlayQuestCard(
            quest: quest,
            onTaskTap: onTaskTap,
            )).toList(),
        ),
    );
  }
}