/// Platform permissions Tictac may request in context.
enum AppPermission { notifications, camera }

/// Boundary over runtime permission checks and requests.
abstract interface class PermissionGateway {
  Future<bool> isGranted(AppPermission permission);
  Future<bool> request(AppPermission permission);
}

/// Placeholder used until a feature requests permissions in context.
/// Reports everything as denied rather than prompting unexpectedly.
final class DeniedPermissionGateway implements PermissionGateway {
  const DeniedPermissionGateway();

  @override
  Future<bool> isGranted(AppPermission permission) async => false;

  @override
  Future<bool> request(AppPermission permission) async => false;
}
