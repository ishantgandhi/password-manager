// ignore_for_file: file_names
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:the_apple_sign_in/the_apple_sign_in.dart';

/// Both return the signed-in person, null if cancelled, and throw on failure.
Future<Map<String, String>?> googleSignIn() async {
  final account = await GoogleSignIn().signIn();
  if (account == null) return null;
  final auth = await account.authentication;
  final result = await FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(
          idToken: auth.idToken, accessToken: auth.accessToken));
  final user = result.user!;
  final name = (user.displayName ?? '').split(' ');
  return {
    'providerId': 'google:${user.uid}',
    'firstName': name.first,
    'lastName': name.skip(1).join(' '),
    'email': (user.email ?? '').toLowerCase(),
  };
}

Future<Map<String, String>?> appleSignIn() async {
  final result = await TheAppleSignIn.performRequests([
    const AppleIdRequest(requestedScopes: [Scope.email, Scope.fullName])
  ]);
  if (result.status == AuthorizationStatus.cancelled) return null;
  if (result.status != AuthorizationStatus.authorized) {
    throw Exception(result.error);
  }
  final c = result.credential!;
  return {
    'providerId': 'apple:${c.user}',
    'firstName': c.fullName?.givenName ?? '',
    'lastName': c.fullName?.familyName ?? '',
    'email': (c.email ?? '').toLowerCase(),
  };
}
