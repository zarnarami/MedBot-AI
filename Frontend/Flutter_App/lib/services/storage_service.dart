import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

enum StorageFolder {
  profile('profile'),
  medicalReports('medical_reports'),
  prescriptions('prescriptions');

  const StorageFolder(this.path);
  final String path;
}

/// Reusable Firebase Storage service scoped to users/{uid}/.
class StorageService {
  StorageService({
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

  String get _requireUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('User must be authenticated to access Storage.');
    }
    return uid;
  }

  void validateFile({required String fileName, required int sizeBytes}) {
    final ext = fileName.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      throw ArgumentError(
        'Unsupported file type ".$ext". Allowed: ${allowedExtensions.join(', ')}.',
      );
    }
    if (sizeBytes <= 0 || sizeBytes > maxFileSizeBytes) {
      throw ArgumentError('File size must be between 1 byte and 10 MB.');
    }
  }

  Future<String> uploadBytes({
    required Uint8List bytes,
    required String fileName,
    required StorageFolder folder,
    String? contentType,
  }) async {
    final uid = _requireUid;
    validateFile(fileName: fileName, sizeBytes: bytes.lengthInBytes);

    final safeName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final ref = _storage.ref('users/$uid/${folder.path}/$safeName');
    final metadata = contentType != null
        ? SettableMetadata(contentType: contentType)
        : null;

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  Future<String> getDownloadUrl(String storagePath) async {
    _requireUid;
    return _storage.ref(storagePath).getDownloadURL();
  }

  Future<void> deleteFile(String storagePath) async {
    final uid = _requireUid;
    if (!storagePath.startsWith('users/$uid/')) {
      throw StateError('Cannot delete files outside your own user directory.');
    }
    await _storage.ref(storagePath).delete();
  }
}
