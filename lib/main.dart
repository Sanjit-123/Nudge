import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'screens/language_picker_screen.dart';
import 'state/nudge_controller.dart';
import 'theme/nudge_theme.dart';
import 'widgets/opening_splash_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = NudgeController();
  await controller.init();
  runApp(NudgeApp(controller: controller));
}

class NudgeApp extends StatefulWidget {
  const NudgeApp({
    super.key,
    required this.controller,
    this.showOpeningAnimation = true,
  });

  final NudgeController controller;
  final bool showOpeningAnimation;

  @override
  State<NudgeApp> createState() => _NudgeAppState();
}

class _NudgeAppState extends State<NudgeApp> {
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.showOpeningAnimation;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return MaterialApp(
          title: widget.controller.strings.appTitle,
          debugShowCheckedModeBanner: false,
          theme: NudgeTheme.build(false),
          darkTheme: NudgeTheme.build(true),
          themeMode:
              widget.controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: Stack(
            children: [
              widget.controller.hasSelectedLanguage
                  ? HomeShell(controller: widget.controller)
                  : LanguagePickerScreen(controller: widget.controller),
              if (_showSplash)
                Positioned.fill(
                  child: OpeningSplashOverlay(
                    controller: widget.controller,
                    onFinished: () {
                      if (mounted) {
                        setState(() => _showSplash = false);
                      }
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
