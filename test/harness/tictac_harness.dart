import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tictac/src/app/tictac_app.dart';
import 'package:tictac/src/core/persistence/app_database.dart';

import 'fakes.dart';

/// The shared behavior-test context: the real app driven through its
/// composition root with in-memory SQLite and fake platform boundaries.
class TictacHarness {
  TictacHarness()
    : database = AppDatabase(NativeDatabase.memory()),
      clock = TestClock(),
      reminderScheduler = FakeReminderScheduler(),
      permissions = FakePermissionGateway(),
      imagePicker = FakeImagePickerGateway(),
      attachmentStorage = FakeAttachmentStorage(),
      urlLauncher = FakeUrlLauncher();

  final AppDatabase database;
  final TestClock clock;
  final FakeReminderScheduler reminderScheduler;
  final FakePermissionGateway permissions;
  final FakeImagePickerGateway imagePicker;
  final FakeAttachmentStorage attachmentStorage;
  final FakeUrlLauncher urlLauncher;

  TictacApp buildApp({List<Override> overrides = const []}) => TictacApp(
    database: database,
    clock: clock,
    reminderScheduler: reminderScheduler,
    permissions: permissions,
    imagePicker: imagePicker,
    attachmentStorage: attachmentStorage,
    urlLauncher: urlLauncher,
    overrides: overrides,
  );

  /// Closes the in-memory database, releasing drift's stream-query timers.
  Future<void> close() => database.close();
}

extension TictacTester on WidgetTester {
  /// Pumps a fresh app composition root against this harness, simulating an
  /// app (re)start against the same local data.
  Future<void> launchTictac(
    TictacHarness harness, {
    List<Override> overrides = const [],
  }) async {
    await pumpWidget(harness.buildApp(overrides: overrides));
    await pumpAndSettle();
  }

  /// Rebuilds the app composition root against the same database, simulating
  /// an app restart while the local data remains on "disk".
  Future<void> restartTictac(TictacHarness harness) async {
    await pumpWidget(const SizedBox.shrink());
    await pump(Duration.zero);
    await launchTictac(harness);
  }

  /// Unmounts the app and releases the database.
  ///
  /// Drift schedules a zero-duration timer when a stream query's last listener
  /// cancels. We first unmount the tree (which cancels the Riverpod stream
  /// subscription), then flush that timer before closing the database so the
  /// teardown does not deadlock inside `flutter_test`'s fake-async zone.
  Future<void> disposeTictac(TictacHarness harness) async {
    await pumpWidget(const SizedBox.shrink());
    await pump(Duration.zero);
    await harness.close();
  }
}
