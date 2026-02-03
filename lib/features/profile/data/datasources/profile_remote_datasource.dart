import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/auth/data/models/user_model.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';
import 'package:sales_bets/features/profile/data/models/profile_model.dart';

/// Low-level data source for profile operations.
///
/// Communicates with Cloud Firestore for document updates and
/// Firebase Storage for avatar uploads.
class ProfileRemoteDataSource {
  ProfileRemoteDataSource({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  // ── Watch profile ──────────────────────────────────────────────────────

  /// Watches the user document and emits [AppUser] on every change.
  Stream<AppUser> watchProfile(String userId) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .snapshots()
        .where((snap) => snap.exists)
        .map((snap) => UserModel.fromFirestore(snap).toEntity());
  }

  // ── Update profile ─────────────────────────────────────────────────────

  /// Performs a partial update on the user document.
  ///
  /// Only the fields provided (non-null) are written.
  Future<void> updateProfile(
    String userId, {
    String? displayName,
    String? photoUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (displayName != null) {
      updates['displayName'] = displayName;
    }
    if (photoUrl != null) {
      updates['photoUrl'] = photoUrl;
    }
    if (updates.isEmpty) return;

    await _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .update(updates);
  }

  // ── Upload avatar ──────────────────────────────────────────────────────

  /// Uploads a local file to Firebase Storage and returns the download URL.
  ///
  /// Path: `avatars/{userId}/profile.jpg`
  /// Content type is set to `image/jpeg`.
  Future<String> uploadAvatar(String userId, String filePath) async {
    final file = File(filePath);
    final ref = _storage.ref().child('avatars/$userId/profile.jpg');

    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
      customMetadata: {'uploadedBy': userId},
    );

    final uploadTask = await ref.putFile(file, metadata);
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    return downloadUrl;
  }

  // ── Update preferences ─────────────────────────────────────────────────

  /// Updates nested preference fields using Firestore dot-notation
  /// so only the specified fields are changed without overwriting
  /// the entire preferences object.
  Future<void> updatePreferences(
    String userId, {
    bool? darkMode,
    bool? notificationsEnabled,
  }) async {
    final updates = ProfileUpdateData.preferences(
      darkMode: darkMode,
      notificationsEnabled: notificationsEnabled,
    );

    if (updates.isEmpty) return;

    await _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .update(updates);
  }
}
