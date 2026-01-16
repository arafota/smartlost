import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Get current user ID
  String? get currentUserId => currentUser?.id;

  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;

  // Stream of auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Register new user
  Future<UserModel?> register({
    required String email,
    required String password,
    required String nom,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'nom': nom},
      );

      if (response.user != null) {
        return UserModel(
          id: response.user!.id,
          email: response.user!.email!,
          nom: nom,
        );
      }
      return null;
    } catch (e) {
      throw Exception('Erreur lors de l\'inscription: $e');
    }
  }

  // Login
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return UserModel(
          id: response.user!.id,
          email: response.user!.email!,
          nom: response.user!.userMetadata?['nom'] as String?,
        );
      }
      return null;
    } catch (e) {
      throw Exception('Erreur lors de la connexion: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Erreur lors de la déconnexion: $e');
    }
  }

  // Update user profile
  Future<void> updateProfile({
    required String nom,
  }) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(
          data: {'nom': nom},
        ),
      );
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil: $e');
    }
  }

  // Reset password
  Future<void> resetPassword({required String email}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Erreur lors de la réinitialisation du mot de passe: $e');
    }
  }

  // Get user model from current user
  UserModel? getUserModel() {
    if (currentUser == null) return null;

    return UserModel(
      id: currentUser!.id,
      email: currentUser!.email!,
      nom: currentUser!.userMetadata?['nom'] as String?,
      createdAt: DateTime.parse(currentUser!.createdAt),
    );
  }
}
