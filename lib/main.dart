import 'package:drift_flutter/drift_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'src/app/database_error_app.dart';
import 'src/app/tictac_app.dart';
import 'src/core/persistence/app_database.dart';
import 'src/core/platform/attachment_storage.dart';
import 'src/core/platform/clock.dart';
import 'src/core/platform/image_picker_gateway.dart';
import 'src/core/platform/permission_gateway.dart';
import 'src/core/platform/reminder_scheduler.dart';
import 'src/core/platform/url_launcher_gateway.dart';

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
      urlLauncher: const AppUrlLauncher(),
    ),
  );
}
