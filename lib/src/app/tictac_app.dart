import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/persistence/app_database.dart';
import '../core/platform/attachment_storage.dart';
import '../core/platform/clock.dart';
import '../core/platform/image_picker_gateway.dart';
import '../core/platform/permission_gateway.dart';
import '../core/platform/reminder_scheduler.dart';
import 'providers.dart';
import 'router.dart';
import 'theme.dart';

/// The app composition root. Production wires Android implementations; the
/// behavior-test harness wires in-memory SQLite and fake platform
/// boundaries through the same constructor.
class TictacApp extends StatelessWidget {
  const TictacApp({
    super.key,
    required this.database,
    required this.clock,
    required this.reminderScheduler,
    required this.permissions,
    required this.imagePicker,
    required this.attachmentStorage,
  });

  final AppDatabase database;
  final Clock clock;
  final ReminderScheduler reminderScheduler;
  final PermissionGateway permissions;
  final ImagePickerGateway imagePicker;
  final AttachmentStorage attachmentStorage;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        clockProvider.overrideWithValue(clock),
        reminderSchedulerProvider.overrideWithValue(reminderScheduler),
        permissionGatewayProvider.overrideWithValue(permissions),
        imagePickerProvider.overrideWithValue(imagePicker),
        attachmentStorageProvider.overrideWithValue(attachmentStorage),
      ],
      child: const _TictacRouterApp(),
    );
  }
}

class _TictacRouterApp extends StatefulWidget {
  const _TictacRouterApp();

  @override
  State<_TictacRouterApp> createState() => _TictacRouterAppState();
}

class _TictacRouterAppState extends State<_TictacRouterApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tictac',
      theme: buildTictacTheme(),
      routerConfig: _router,
    );
  }
}
