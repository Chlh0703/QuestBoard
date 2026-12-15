import 'dart:io';

import 'package:flutter/foundation.dart';

class WindowsLog {
  static File? _file;

  static void initialize({required bool overlay}) {
    if (!Platform.isWindows) return;
    final window = overlay ? 'overlay' : 'main';
    try {
      final directory = Directory('${Directory.systemTemp.path}/QuestBoard');
      directory.createSync(recursive: true);
      final file = File('${directory.path}/$window.log');
      if (file.existsSync() && file.lengthSync() > 1024 * 1024) {
        file.renameSync('${file.path}.previous');
      }
      _file = file;
    } on FileSystemException {
      return;
    }
    write('Started $window');
    final previousFlutterError = FlutterError.onError;
    FlutterError.onError = (details) {
      write('Flutter: ${details.exceptionAsString()}\n${details.stack}');
      previousFlutterError?.call(details);
    };
    final dispatcher = PlatformDispatcher.instance;
    final previousError = dispatcher.onError;
    dispatcher.onError = (error, stack) {
      write('Dart: $error\n$stack');
      return previousError?.call(error, stack) ?? false;
    };
  }

  static void write(String message) {
    try {
      _file?.writeAsStringSync(
        '${DateTime.now().toUtc().toIso8601String()} pid=$pid $message\n',
        mode: FileMode.append,
      );
    } on FileSystemException {
      // A diagnostic failure must not interrupt the app.
    }
  }
}
