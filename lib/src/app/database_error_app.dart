import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Shown when local storage cannot be opened. Tictac never silently clears
/// user data, so an unrecoverable open or migration failure becomes a clear
/// message instead.
class DatabaseErrorApp extends StatelessWidget {
  const DatabaseErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tictac',
      theme: buildTictacTheme(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'Tictac couldn’t open your data. Your tasks have not been '
              'deleted — please update the app or contact support.\n\n$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
