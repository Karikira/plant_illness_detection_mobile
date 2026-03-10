import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // use singleton instance from new google_sign_in API
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirestoreService _firestoreService = FirestoreService();

  User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _firebaseUser != null;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
    // initialize GoogleSignIn once (required by v7+)
    _googleSignIn.initialize();
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _firebaseUser = user;
    if (user != null) {
      _userModel = await _firestoreService.getUser(user.uid);
    } else {
      _userModel = null;
    }
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Email & Password Sign Up
  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      // create user in Firebase
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(name);
        
        UserModel newUser = UserModel.fromAuth(
          uid: userCredential.user!.uid,
          email: email,
          displayName: name,
        );
        
        await _firestoreService.createUser(newUser);
        _userModel = newUser;

        // also register on our backend – don't fail the whole flow if the
        // network is down, but surface the error so the developer knows.
        try {
          await ApiService().registerUser(
            name: name,
            email: email,
            password: password,
          );
        } catch (e) {
          // backend registration failed; log and show message but continue
          _setError('Registered locally but API registration failed: $e');
        }
        
        _setLoading(false);
        return true;
      }
      
      _setLoading(false);
      return false;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('An unexpected error occurred');
      return false;
    }
  }

  // Email & Password Sign In
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // verify credentials with backend as well; if the server is down
      // or unreachable we don't want to fail the whole login flow – the
      // user is already authenticated by Firebase.  Only treat real errors
      // as fatal.
      try {
        await ApiService().loginUser(email: email, password: password);
      } catch (e) {
        final msg = e.toString();
        // common Dio timeout/network messages that we can ignore
        if (msg.contains('connection timeout') || msg.contains('Network error') ||
            msg.contains('SocketException')) {
          // silently swallow; backend may simply be offline during dev
          if (kDebugMode) debugPrint('API login skipped: $e');
        } else {
          // other errors (bad credentials etc.) should roll back auth state
          await _auth.signOut();
          _setLoading(false);
          _setError('API login failed: $e');
          return false;
        }
      }

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('An unexpected error occurred');
      return false;
    }
  }

  // Google Sign In
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _setError(null);

      // authenticate using new API (interactive flow)
      final GoogleSignInAccount googleUser =
          await _googleSignIn.authenticate();

      final GoogleSignInAuthentication googleAuth =
          googleUser.authentication;

      // attempt to obtain accessToken via authorization client (may be null)
      String? accessToken;
      try {
        final authz =
            await googleUser.authorizationClient.authorizationForScopes([]);
        accessToken = authz?.accessToken;
      } catch (_) {
        accessToken = null;
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        // Check if user exists in Firestore, if not create
        UserModel? existingUser = await _firestoreService.getUser(userCredential.user!.uid);
        
        if (existingUser == null) {
          UserModel newUser = UserModel.fromAuth(
            uid: userCredential.user!.uid,
            email: userCredential.user!.email!,
            displayName: userCredential.user!.displayName ?? 'User',
          );
          await _firestoreService.createUser(newUser);
          _userModel = newUser;
        } else {
          _userModel = existingUser;
        }
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Google sign-in failed');
      return false;
    }
  }

  // Apple Sign In
  Future<bool> signInWithApple() async {
    try {
      _setLoading(true);
      _setError(null);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oAuthProvider = OAuthProvider('apple.com');
      final credential = oAuthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        UserModel? existingUser = await _firestoreService.getUser(userCredential.user!.uid);
        
        if (existingUser == null) {
          String displayName = 'User';
          if (appleCredential.givenName != null && appleCredential.familyName != null) {
            displayName = '${appleCredential.givenName} ${appleCredential.familyName}';
          }
          
          UserModel newUser = UserModel.fromAuth(
            uid: userCredential.user!.uid,
            email: userCredential.user!.email ?? appleCredential.email ?? '',
            displayName: displayName,
          );
          await _firestoreService.createUser(newUser);
          _userModel = newUser;
        } else {
          _userModel = existingUser;
        }
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Apple sign-in failed');
      return false;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    _userModel = null;
    notifyListeners();
  }

  // Password Reset
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _setError(null);
      await _auth.sendPasswordResetEmail(email: email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to send reset email');
      return false;
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'user-disabled':
        return 'This account has been disabled';
      default:
        return 'Authentication failed';
    }
  }
}
