import 'package:drift_flutter/drift_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'src/app/theme.dart';
import 'src/app/tictac_app.dart';
import 'src/core/persistence/app_database.dart';
import 'src/core/platform/attachment_storage.dart';
import 'src/core/platform/clock.dart';
import 'src/core/platform/image_picker_gateway.dart';
import 'src/core/platform/permission_gateway.dart';
import 'src/core/platform/reminder_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppDatabase database;
  try {
    database = AppDatabase(driftDatabase(name: 'tictac'));
    // Force the database open now. If initialization or migration fails,
    // surface the failure instead of ever clearing user data.
    await database.customSelect('SELECT 1').get();
  } catch (error) {
    runApp(DatabaseErrorApp(error: error));
    return;
  }

  runApp(
    TictacApp(
      database: database,
      clock: const SystemClock(),
      reminderScheduler: const NoOpReminderScheduler(),
      permissions: const DeniedPermissionGateway(),
      imagePicker: const UnsupportedImagePickerGateway(),
      attachmentStorage: const UnsupportedAttachmentStorage(),
    ),
  );
}

/// Shown when local storage cannot be opened. Tictac never silently clears
/// user data, so an unrecoverable open failure becomes a clear message.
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
