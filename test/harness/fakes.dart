import 'package:tictac/src/core/platform/attachment_storage.dart';
import 'package:tictac/src/core/platform/clock.dart';
import 'package:tictac/src/core/platform/image_picker_gateway.dart';
import 'package:tictac/src/core/platform/permission_gateway.dart';
import 'package:tictac/src/core/platform/reminder_scheduler.dart';
import 'package:tictac/src/core/platform/url_launcher_gateway.dart';

/// A [Clock] controlled by the test.
class TestClock implements Clock {
  TestClock([DateTime? initial]) : _now = initial ?? DateTime(2026, 1, 15, 12);

  DateTime _now;

  @override
  DateTime now() => _now;

  void advance(Duration duration) => _now = _now.add(duration);
}

/// Records platform Reminder requests instead of scheduling real
/// notifications.
class FakeReminderScheduler implements ReminderScheduler {
  final Map<int, DateTime> scheduled = {};
  final List<int> cancelled = [];

  @override
  Future<void> scheduleTaskReminder(int taskId, DateTime triggerAt) async {
    scheduled[taskId] = triggerAt;
    cancelled.remove(taskId);
  }

  @override
  Future<void> cancelTaskReminder(int taskId) async {
    scheduled.remove(taskId);
    cancelled.add(taskId);
  }
}

/// A [PermissionGateway] with test-controlled grant state.
class FakePermissionGateway implements PermissionGateway {
  final Map<AppPermission, bool> granted = {};

  @override
  Future<bool> isGranted(AppPermission permission) async =>
      granted[permission] ?? false;

  @override
  Future<bool> request(AppPermission permission) async =>
      granted[permission] = true;
}

/// An [ImagePickerGateway] that returns fixture images chosen by the test.
class FakeImagePickerGateway implements ImagePickerGateway {
  List<PickedImage> nextPick = const [];

  @override
  Future<List<PickedImage>> pickImages() async => nextPick;
}

/// A [UrlLauncherGateway] that records launches instead of opening a real
/// browser.
class FakeUrlLauncher implements UrlLauncherGateway {
  final List<Uri> launched = [];
  bool result = true;

  @override
  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    return result;
  }
}

/// An [AttachmentStorage] that keeps files in memory.
class FakeAttachmentStorage implements AttachmentStorage {
  final Map<String, List<int>> files = {};
  var _nextId = 0;

  @override
  Future<String> store(List<int> bytes) async {
    final ref = 'fake-attachment-${_nextId++}';
    files[ref] = bytes;
    return ref;
  }

  @override
  Future<void> delete(String fileRef) async {
    files.remove(fileRef);
  }
}
