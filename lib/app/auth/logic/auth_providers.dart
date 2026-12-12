import 'package:ask_jimmy/app/auth/logic/auth_service.dart';
import 'package:ask_jimmy/app/auth/logic/google_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final firebaseFirestoreProvider = Provider((_) => FirebaseFirestore.instance);
final firebaseAuthProvider = Provider((_) => FirebaseAuth.instance);
final googleSignInProvider = Provider((_) => GoogleSignIn.instance);
final googleAuthProvider = Provider(
  (ref) => GoogleAuth(googleSignIn: ref.watch(googleSignInProvider)),
);
final authServiceProvider = Provider(
  (ref) => AuthService(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firebaseFirestoreProvider),
    google: ref.watch(googleAuthProvider),
  ),
);


