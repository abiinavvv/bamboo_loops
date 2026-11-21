import 'package:flutter/material.dart';

import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BambooApp());
}

class BambooApp extends StatefulWidget {
  const BambooApp({super.key});

  @override
  State<BambooApp> createState() => _BambooAppState();
}

class _BambooAppState extends State<BambooApp> {
  final AppState _state = AppState();
  late ThemeMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = _state.themeMode;
    _state.addListener(_onState);
  }

  void _onState() {
    if (_state.themeMode != _mode && mounted) {
      setState(() => _mode = _state.themeMode);
    }
  }

  @override
  void dispose() {
    _state.removeListener(_onState);
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Bamboo Loops',
        debugShowCheckedModeBanner: false,
        theme: buildBambooTheme(BambooColors.light, Brightness.light),
        darkTheme: buildBambooTheme(BambooColors.night, Brightness.dark),
        themeMode: _mode,
        builder: (context, child) {
          final colors = Theme.of(context).extension<BambooColors>() ?? BambooColors.light;
          return ColoredBox(
            color: colors.bg,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ClipRect(child: child ?? const SizedBox.shrink()),
              ),
            ),
          );
        },
        home: const Root(),
      ),
    );
  }
}
