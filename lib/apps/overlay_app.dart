import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;
import 'package:shadcn_flutter_material/shadcn_flutter_material.dart' show MaterialShadcnApp;

import '../screens/quest_overlay.dart';
import '../controllers/overlay_controller.dart';

class OverlayApp extends StatelessWidget {

  final OverlayController overlayController;

  const OverlayApp({
    super.key,
    required this.overlayController,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialShadcnApp(
      debugShowCheckedModeBanner: false,
      theme: const shad.ThemeData.dark(colorScheme: shad.ColorSchemes.darkNeutral),
      home: QuestOverlay(
        overlayController: overlayController,
      ),
    );
  }
}
