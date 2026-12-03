import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service responsible for Firebase Authentication and Firestore user profile
/// management (including partner invite-code linking) for the Noor app.
class AuthService {
  /// Creates an [AuthService] instance.
  ///
  /// Optional [auth] and [firestore] dependencies can be injected for testing;
  /// otherwise [FirebaseAuth.instance] and [FirebaseFirestore.instance] are used
  /// lazily when a method is invoked.
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _injectedAuth = auth,
        _injectedFirestore = firestore;

  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedFirestore;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  static const String isLoggedInKey = 'isLoggedIn';

  /// Returns whether the user is marked as logged in in [SharedPreferences]
  /// AND has an active Firebase Auth session (when Firebase is initialized).
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final flagged = prefs.getBool(isLoggedInKey) ?? false;
      if (!flagged) return false;
      if (Firebase.apps.isEmpty) return true;
      final user = _auth.currentUser ?? await _auth.authStateChanges().first;
      if (user == null) {
        await prefs.setBool(isLoggedInKey, false);
        return false;
      }
      return true;
    } catch (_) {
      return _auth.currentUser != null;
    }
  }

  /// Persists the login state flag in [SharedPreferences].
  Future<void> setLoggedIn(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(isLoggedInKey, value);
    } catch (_) {
      // Ignore if plugin channel is unavailable before full app restart.
    }
  }

  /// Returns the currently signed-in Firebase [User], or `null` if signed out.
  User? get currentUser => _auth.currentUser;

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Registers a new user with email & password, creates their Firestore profile
  /// in the `users` collection, and links them with a partner if a valid
  /// [partnerInviteCode] is provided.
  Future<UserCredential> signUp({
    required String fullName,
    required String email,
    required String password,
    String? partnerInviteCode,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    final trimmedInviteCode = partnerInviteCode?.trim() ?? '';

    // 1. Create the Firebase Authentication account.
    final credential = await _auth.createUserWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-creation-failed',
        message: 'Unable to create user account. Please try again.',
      );
    }

    try {
      // Keep the Firebase Auth display name in sync with the user's profile.
      await user.updateDisplayName(trimmedName);

      // 2. If a partner invite code was provided, locate the partner's document.
      String? partnerUid;
      if (trimmedInviteCode.isNotEmpty) {
        partnerUid = await _findPartnerUidByInviteCode(
          inviteCode: trimmedInviteCode,
          excludeUid: user.uid,
        );

        if (partnerUid == null) {
          throw FirebaseAuthException(
            code: 'invalid-invite-code',
            message:
                'No partner found with invite code "$trimmedInviteCode". Please check the code and try again.',
          );
        }
      }

      // 3. Save the new user's profile and (optionally) link both partners
      // atomically using a Firestore WriteBatch.
      final usersCollection = _firestore.collection('users');
      final generatedInviteCode = await _generateUniqueInviteCode();

      if (partnerUid != null) {
        final targetPartnerUid = partnerUid;
        await _firestore.runTransaction((tx) async {
          final partnerRef = usersCollection.doc(targetPartnerUid);
          final partnerSnap = await tx.get(partnerRef);
          final partnerData = partnerSnap.data();
          if (partnerData != null && partnerData['partnerUid'] != null) {
            throw FirebaseAuthException(
              code: 'partner-already-paired',
              message: 'This partner is already paired with someone else.',
            );
          }

          tx.set(usersCollection.doc(user.uid), {
            'uid': user.uid,
            'name': trimmedName,
            'email': trimmedEmail,
            'currentLevel': 1,
            'inviteCode': generatedInviteCode,
            'partnerUid': targetPartnerUid,
            'createdAt': FieldValue.serverTimestamp(),
          });
          tx.update(partnerRef, {'partnerUid': user.uid});
        });
      } else {
        await usersCollection.doc(user.uid).set({
          'uid': user.uid,
          'name': trimmedName,
          'email': trimmedEmail,
          'currentLevel': 1,
          'inviteCode': generatedInviteCode,
          'partnerUid': null,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      await setLoggedIn(true);
      return credential;
    } catch (e) {
      // Roll back the Auth user if Firestore persistence or partner lookup fails
      // so the user isn't left with a half-created account on retry.
      try {
        await user.delete();
      } catch (_) {
        // Ignore rollback errors and surface the original failure.
      }
      rethrow;
    }
  }

  /// Signs in an existing user using email and password.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await setLoggedIn(true);
    return credential;
  }

  /// Signs out the currently authenticated user and clears the persisted
  /// login flag in [SharedPreferences].
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } finally {
      await setLoggedIn(false);
    }
  }

  /// Returns the current user's permanent unique invite code from Firestore,
  /// generating and persisting one once if missing.
  Future<String?> getOrCreateMyInviteCode() async {
    if (Firebase.apps.isEmpty) return null;
    final user = _auth.currentUser;
    if (user == null) return null;

    final userRef = _firestore.collection('users').doc(user.uid);
    final snap = await userRef.get();
    final existingCode = snap.data()?['inviteCode'] as String?;
    if (existingCode != null && existingCode.trim().isNotEmpty) {
      return existingCode.trim();
    }

    final newCode = await _generateUniqueInviteCode();
    await userRef.set({
      'uid': user.uid,
      'email': user.email ?? '',
      'name': user.displayName ?? 'Rafiq',
      'inviteCode': newCode,
    }, SetOptions(merge: true));
    return newCode;
  }

  /// Links the currently signed-in user with the partner owning [rawCode]
  /// atomically inside a Firestore transaction.
  Future<String> linkWithPartnerCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      throw FirebaseAuthException(
        code: 'invalid-invite-code',
        message: 'Please enter a valid partner invite code.',
      );
    }

    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'not-signed-in',
        message: 'Please sign in first to link with a partner.',
      );
    }

    final partnerUid = await _findPartnerUidByInviteCode(
      inviteCode: code,
      excludeUid: user.uid,
    );

    if (partnerUid == null) {
      // Check if user entered their own code.
      final mySnap = await _firestore.collection('users').doc(user.uid).get();
      final myCode = (mySnap.data()?['inviteCode'] as String?)?.toUpperCase();
      if (myCode == code || user.uid == rawCode.trim()) {
        throw FirebaseAuthException(
          code: 'self-invite-not-allowed',
          message: 'You cannot pair with your own invite code.',
        );
      }
      throw FirebaseAuthException(
        code: 'invalid-invite-code',
        message: 'No user found with invite code "$code".',
      );
    }

    final usersCollection = _firestore.collection('users');
    String partnerName = 'Partner';

    await _firestore.runTransaction((tx) async {
      final myRef = usersCollection.doc(user.uid);
      final partnerRef = usersCollection.doc(partnerUid);

      final mySnap = await tx.get(myRef);
      final partnerSnap = await tx.get(partnerRef);

      final myPartner = mySnap.data()?['partnerUid'] as String?;
      if (myPartner != null && myPartner.isNotEmpty) {
        if (myPartner == partnerUid) {
          throw FirebaseAuthException(
            code: 'already-paired',
            message: 'You are already paired with this friend.',
          );
        }
        throw FirebaseAuthException(
          code: 'already-paired',
          message: 'You are already paired with a partner.',
        );
      }

      final theirPartner = partnerSnap.data()?['partnerUid'] as String?;
      if (theirPartner != null && theirPartner.isNotEmpty) {
        throw FirebaseAuthException(
          code: 'partner-already-paired',
          message: 'This friend is already paired with someone else.',
        );
      }

      final rawName = partnerSnap.data()?['name'] as String?;
      if (rawName != null && rawName.trim().isNotEmpty) {
        partnerName = rawName.trim();
      }

      tx.set(myRef, {'partnerUid': partnerUid}, SetOptions(merge: true));
      tx.set(partnerRef, {'partnerUid': user.uid}, SetOptions(merge: true));
    });

    return partnerName;
  }

  /// Streams the signed-in user's Firestore profile document.
  Stream<DocumentSnapshot<Map<String, dynamic>>>? watchMyUserDoc() {
    if (Firebase.apps.isEmpty) return null;
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid).snapshots();
  }

  /// Fetches a user's basic profile map by [uid].
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    if (Firebase.apps.isEmpty) return null;
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }

  /// Finds a partner's UID in the `users` collection matching [inviteCode].
  ///
  /// Checks the `inviteCode` field (uppercase & raw) and falls back to matching
  /// the document ID directly.
  Future<String?> _findPartnerUidByInviteCode({
    required String inviteCode,
    required String excludeUid,
  }) async {
    final usersCollection = _firestore.collection('users');
    final normalized = inviteCode.trim().toUpperCase();

    var querySnapshot = await usersCollection
        .where('inviteCode', isEqualTo: normalized)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty && normalized != inviteCode.trim()) {
      querySnapshot = await usersCollection
          .where('inviteCode', isEqualTo: inviteCode.trim())
          .limit(1)
          .get();
    }

    if (querySnapshot.docs.isNotEmpty) {
      final partnerDoc = querySnapshot.docs.first;
      return partnerDoc.id == excludeUid ? null : partnerDoc.id;
    }

    // Fallback: check if the invite code matches a user document ID directly.
    final directDoc = await usersCollection.doc(inviteCode.trim()).get();
    if (directDoc.exists && directDoc.id != excludeUid) {
      return directDoc.id;
    }

    return null;
  }

  /// Generates a permanent, unique 6-character uppercase invite code.
  Future<String> _generateUniqueInviteCode() async {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = math.Random.secure();
    final usersCollection = _firestore.collection('users');

    for (var attempt = 0; attempt < 12; attempt++) {
      final code = List.generate(
        6,
        (_) => chars[random.nextInt(chars.length)],
      ).join();
      final existing = await usersCollection
          .where('inviteCode', isEqualTo: code)
          .limit(1)
          .get();
      if (existing.docs.isEmpty) {
        return code;
      }
    }

    // Fallback with timestamp entropy if collisions occurred.
    final num = 100000 + random.nextInt(900000);
    return num.toString();
  }

  /// Translates Firebase and general exceptions into user-friendly messages
  /// suitable for displaying in a SnackBar.
  static String getErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already in use. Please login or use another email.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Password is too weak. Please use at least 6 characters.';
        case 'user-not-found':
          return 'No account found with that email address.';
        case 'wrong-password':
          return 'Wrong password. Please check your password and try again.';
        case 'invalid-credential':
          return 'Invalid email or password. Please try again.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        case 'operation-not-allowed':
          return 'Email/password authentication is not enabled.';
        case 'invalid-invite-code':
          return error.message ?? 'Invalid partner invite code.';
        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }

    if (error is FirebaseException) {
      return error.message ?? 'A server error occurred. Please try again.';
    }

    return 'Something went wrong. Please try again.';
  }
}
