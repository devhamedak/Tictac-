/// Boundary over app-private Image Attachment file storage.
///
/// The file-based implementation is wired when Image Attachments land;
/// tests use an in-memory fake.
abstract interface class AttachmentStorage {
  /// Stores [bytes] in app-private storage and returns a durable reference.
  Future<String> store(List<int> bytes);

  Future<void> delete(String fileRef);
}

/// Placeholder used until Image Attachments land.
final class UnsupportedAttachmentStorage implements AttachmentStorage {
  const UnsupportedAttachmentStorage();

  @override
  Future<String> store(List<int> bytes) =>
      throw UnsupportedError('Image Attachments are not available yet.');

  @override
  Future<void> delete(String fileRef) =>
      throw UnsupportedError('Image Attachments are not available yet.');
}
