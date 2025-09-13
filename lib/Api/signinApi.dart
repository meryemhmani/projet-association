import 'package:google_sign_in/google_sign_in.dart';

// Use the singleton instance. Scopes are NOT set here anymore.
final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
bool _isGoogleSignInInitialized = false;

Future<void> _initializeGoogleSignIn() async {
  try {
    // Initialize may require clientId parameters for web or server-side access
    await _googleSignIn.initialize(
      // If you need a server auth code for backend authentication, provide this:
      // serverClientId: 'YOUR_SERVER_CLIENT_ID', // From Google Cloud Console
      // For web, you might need:
      // clientId: 'YOUR_WEB_CLIENT_ID', // From Google Cloud Console
    );
    _isGoogleSignInInitialized = true;
  } catch (e) {
    print('Failed to initialize Google Sign-In: $e');
  }
}

/// Always ensure initialization before performing actions
Future<void> _ensureGoogleSignInInitialized() async {
  if (!_isGoogleSignInInitialized) {
    await _initializeGoogleSignIn();
  }
}

// Example sign-in method
Future<GoogleSignInAccount?> signIn() async {
  await _ensureGoogleSignInInitialized();

  try {
    // Request scopes during authentication using `scopeHint`
    final GoogleSignInAccount? account = await _googleSignIn.authenticate(
      scopeHint: ['email', 'https://www.googleapis.com/auth/youtube.readonly'],
    );
    return account;
  } on GoogleSignInException catch (e) {
    print('Google Sign-In error: ${e.code} - ${e.message}');
    return null;
  } catch (error) {
    print('Unexpected error during sign-in: $error');
    return null;
  }
}

extension on GoogleSignInException {
  get message => null;
}
