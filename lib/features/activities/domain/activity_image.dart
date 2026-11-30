import 'dart:typed_data';

class ActivityImage {
  const ActivityImage({
    required this.id,
    required this.activityId,
    required this.storagePath,
    required this.publicUrl,
    required this.createdAt,
    this.previewBytes,
  });

  final String id;
  final String activityId;
  final String storagePath;
  final String publicUrl;
  final DateTime createdAt;
  final Uint8List? previewBytes;
}
