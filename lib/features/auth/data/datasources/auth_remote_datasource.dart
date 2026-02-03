import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/auth/data/models/user_model.dart';
import 'package:sales_bets/features/auth/domain/entities/app_user.dart';

/// Low-level data source that communicates directly with Firebase Auth
/// and Cloud Firestore for all authentication and user-profile
/// operations.
class AuthRemoteDataSource {
  AuthRemoteDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _auth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  GoogleSignIn get _googleSignIn => GoogleSignIn.instance;

  // â”€â”€ Sign In with Email â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Authenticates with email/password and returns the Firestore user
  /// profile as an [AppUser].
  Future<AppUser> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    return _fetchUserDoc(uid);
  }

  // â”€â”€ Sign In with Google â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Performs the Google Sign-In flow.
  ///
  /// If no Firestore user document exists yet (first sign-in), one is
  /// created alongside a wallet with initial credits.
  Future<AppUser> signInWithGoogle() async {
    final GoogleSignInAccount googleUser;
    try {
      googleUser = await _googleSignIn.authenticate();
    } catch (_) {
      throw AppFirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: 'Google sign-in was cancelled by the user.',
      );
    }

    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final firebaseUser = userCredential.user!;
    final uid = firebaseUser.uid;

    // Check if user doc already exists.
    final docRef = _firestore.collection(FirestorePaths.users).doc(uid);
    final docSnap = await docRef.get();

    if (!docSnap.exists) {
      // First-time Google user â€“ provision profile + wallet.
      final now = DateTime.now();
      final userModel = UserModel(
        uid: uid,
        email: firebaseUser.email ?? '',
        displayName: firebaseUser.displayName ?? 'User',
        photoUrl: firebaseUser.photoURL,
        authProvider: AppAuthProvider.google,
        createdAt: now,
        onboardingCompleted: false,
        preferences: const UserPreferences(),
        stats: const UserStats(),
      );

      await _createUserWithWallet(userModel);
      return userModel.toEntity();
    }

    return UserModel.fromFirestore(docSnap).toEntity();
  }

  // â”€â”€ Sign Up with Email â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Creates a new Firebase Auth account, provisions a Firestore user
  /// document and a wallet with [AppConstants.initialCredits].
  Future<AppUser> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user!.uid;

    // Update the Firebase Auth display name.
    await credential.user!.updateDisplayName(displayName.trim());

    final now = DateTime.now();
    final userModel = UserModel(
      uid: uid,
      email: email.trim(),
      displayName: displayName.trim(),
      authProvider: AppAuthProvider.email,
      createdAt: now,
      onboardingCompleted: false,
      preferences: const UserPreferences(),
      stats: const UserStats(),
    );

    await _createUserWithWallet(userModel);
    return userModel.toEntity();
  }

  // â”€â”€ Sign Out â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Signs out from Firebase Auth and Google (if applicable).
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // â”€â”€ Reset Password â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Sends a password reset email through Firebase Auth.
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // â”€â”€ Get Current User â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Returns the currently authenticated [AppUser] by fetching the latest
  /// Firestore profile, or `null` if not signed in.
  Future<AppUser?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return _fetchUserDoc(firebaseUser.uid);
  }

  // â”€â”€ Auth State Changes â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Maps the Firebase Auth state stream through Firestore user-document
  /// lookups so listeners receive complete [AppUser] objects.
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        return await _fetchUserDoc(firebaseUser.uid);
      } catch (_) {
        // If the Firestore doc doesn't exist yet (race condition during
        // sign-up), return null and let the next event resolve it.
        return null;
      }
    });
  }

  // â”€â”€ Watch User â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Realtime Firestore snapshot stream for a single user document.
  Stream<AppUser?> watchUser(String uid) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .snapshots()
        .map((snap) {
      if (!snap.exists) return null;
      return UserModel.fromFirestore(snap).toEntity();
    });
  }

  // â”€â”€ Private helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Reads a user document from Firestore and converts it to an [AppUser].
  Future<AppUser> _fetchUserDoc(String uid) async {
    final snap = await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .get();

    if (!snap.exists) {
      throw AppFirebaseAuthException(
        code: 'user-doc-not-found',
        message: 'No Firestore user document found for uid: $uid',
      );
    }

    return UserModel.fromFirestore(snap).toEntity();
  }

  /// Creates the Firestore user document, a wallet document with initial
  /// credits, and an initial "welcome bonus" transaction â€“ all in a
  /// single batched write for atomicity.
  Future<void> _createUserWithWallet(UserModel userModel) async {
    final batch = _firestore.batch();
    final uid = userModel.uid;

    // User document.
    final userRef = _firestore.collection(FirestorePaths.users).doc(uid);
    batch.set(userRef, userModel.toJson());

    // Wallet document.
    final walletRef = _firestore.collection(FirestorePaths.wallets).doc(uid);
    batch.set(walletRef, {
      'uid': uid,
      'balance': AppConstants.initialCredits,
      'lifetimeEarnings': AppConstants.initialCredits,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Initial credit transaction.
    final txnRef = walletRef.collection(FirestorePaths.transactions).doc();
    batch.set(txnRef, {
      'id': txnRef.id,
      'uid': uid,
      'type': 'credit',
      'amount': AppConstants.initialCredits,
      'balanceAfter': AppConstants.initialCredits,
      'description': 'Welcome bonus',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}

/// Custom exception for auth-layer Firebase errors that don't fit
/// neatly into [FirebaseAuthException].
class AppFirebaseAuthException implements Exception {
  const AppFirebaseAuthException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  @override
  String toString() => 'AppFirebaseAuthException(code: $code, message: $message)';
}
