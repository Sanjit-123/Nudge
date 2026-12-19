import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'screens/language_picker_screen.dart';
import 'state/nudge_controller.dart';
import 'theme/nudge_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = NudgeController();
  await controller.init();
  runApp(NudgeApp(controller: controller));
}

class NudgeApp extends StatelessWidget {
  const NudgeApp({super.key, required this.controller});

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: controller.strings.appTitle,
          debugShowCheckedModeBanner: false,
          theme: NudgeTheme.build(false),
          darkTheme: NudgeTheme.build(true),
          themeMode:
              controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: controller.hasSelectedLanguage
              ? HomeShell(controller: controller)
              : LanguagePickerScreen(controller: controller),
        );
      },
    );
  }
}
