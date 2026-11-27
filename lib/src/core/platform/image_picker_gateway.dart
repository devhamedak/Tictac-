/// Boundary over Android photo picker and camera capture.
///
/// The platform implementation is wired when Image Attachments land; tests
/// substitute fixture images.
abstract interface class ImagePickerGateway {
  Future<List<PickedImage>> pickImages();
}

/// An image chosen by the user from a platform picker.
final class PickedImage {
  const PickedImage({required this.bytes, required this.mimeType});

  final List<int> bytes;
  final String mimeType;
}

/// Placeholder used until Image Attachments land.
final class UnsupportedImagePickerGateway implements ImagePickerGateway {
  const UnsupportedImagePickerGateway();

  @override
  Future<List<PickedImage>> pickImages() =>
      throw UnsupportedError('Image Attachments are not available yet.');
}
