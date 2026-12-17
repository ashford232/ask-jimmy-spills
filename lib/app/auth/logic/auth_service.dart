import 'package:ask_jimmy/app/auth/logic/google_auth.dart';
import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleAuth _google;

  AuthService({
    required this._auth,
    required this._firestore,
    required this._google,
  });

  Future<AuthState> signinWithGoogle() async {
    final OAuthCredential? oAuthCredential = await _google.signInWithGoogle();
    if (oAuthCredential == null) {
      return AuthState.unknownError;
    }

    final userCred = await _auth.signInWithCredential(oAuthCredential);
    if (userCred.user == null) {
      return .userNotFoundError;
    }
    final userExist = await doesUserExist(userCred.user!.uid);
    if (userExist == false) {
      await createUser(
        UserModel(
          uid: userCred.user!.uid,
          name: userCred.user!.displayName ?? "",
          email: userCred.user!.email ?? "",
          avatar: "",
          phone: userCred.user?.phoneNumber ?? "",
          createdAt: Timestamp.now().toDate(),
          updatedAt: Timestamp.now().toDate(),
          bio: '',
          status: AccountStatus.active,
          verificationStatus: .unverified,
          gender: null,
        ),
      );

      return .ok;
    }

    return .ok;
  }

  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  Future<bool?> doesUserExist(String uid) async {
    try {
      final doc = await _firestore.collection("users").doc(uid).get();
      return doc.exists;
    } catch (err) {
      debugPrint(err.toString());
      return null;
    }
  }

  Future<AuthState> createUser(UserModel user) async {
    try {
      final ref = _firestore.collection('users').doc(user.uid);
      final doc = await ref.get();
      if (!doc.exists) {
        await ref.set(user.toMap());
        return .ok;
      }
      return .userAlreadyExist;
    } catch (err) {
      debugPrint(err.toString());
      return .unknownError;
    }
  }

  Future<AuthState> updateUser(UserModel user) async {
    try {
      final ref = _firestore.collection("user").doc(user.uid);
      final doc = await ref.get();
      if (doc.exists) {
        ref.set(user.toMap(), SetOptions(merge: true));
        return .ok;
      }
      return .userNotFoundError;
    } catch (err) {
      debugPrint(err.toString());
      return .unknownError;
    }
  }

  Future<UserModel?> getUser({String? uid}) async {
    try {
      uid ??= _auth.currentUser?.uid;
      if (uid == null) {
        return null;
      }
      final doc = await _firestore.collection("users").doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (err) {
      debugPrint(err.toString());
      return null;
    }
  }

  Stream<UserModel?> watchUser({required String uid}) {
    return _firestore
        .collection("users")
        .doc(uid)
        .snapshots()
        .where((snapshot) => snapshot.exists && snapshot.data() != null)
        .map((snapshot) => UserModel.fromMap(snapshot.data()!));
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

enum AuthState { ok, userNotFoundError, userAlreadyExist, unknownError }
