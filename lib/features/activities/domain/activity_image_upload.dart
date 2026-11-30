import 'dart:typed_data';

class ActivityImageUpload {
  factory ActivityImageUpload({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) {
    if (bytes.isEmpty || bytes.lengthInBytes > maxFileSizeBytes) {
      throw ArgumentError.value(
        bytes.lengthInBytes,
        'bytes',
        'A imagem deve ter entre 1 byte e 5 MB.',
      );
    }

    if (!supportedContentTypes.contains(contentType)) {
      throw ArgumentError.value(
        contentType,
        'contentType',
        'Use uma imagem JPEG, PNG ou WebP.',
      );
    }

    if (fileName.trim().isEmpty) {
      throw ArgumentError.value(fileName, 'fileName', 'Nome inválido.');
    }

    return ActivityImageUpload._(
      bytes: bytes,
      fileName: fileName,
      contentType: contentType,
    );
  }

  const ActivityImageUpload._({
    required this.bytes,
    required this.fileName,
    required this.contentType,
  });

  static const int maxFileSizeBytes = 5 * 1024 * 1024;
  static const supportedContentTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  final Uint8List bytes;
  final String fileName;
  final String contentType;
}
