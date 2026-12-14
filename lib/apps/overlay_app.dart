import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;
import 'package:shadcn_flutter_material/shadcn_flutter_material.dart' show MaterialShadcnApp;

import '../screens/quest_overlay.dart';
import '../controllers/overlay_controller.dart';
import '../services/overlay_quest_service.dart';

class OverlayApp extends StatelessWidget {

  final OverlayQuestService overlayQuestService;
  final OverlayController overlayController;

  const OverlayApp({
    super.key,
    required this.overlayQuestService,
    required this.overlayController,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialShadcnApp(
      debugShowCheckedModeBanner: false,
      theme: const shad.ThemeData.dark(colorScheme: shad.ColorSchemes.darkNeutral),
      home: QuestOverlay(
        overlayQuestService: overlayQuestService,
        overlayController: overlayController,
      ),
    );
  }
}
