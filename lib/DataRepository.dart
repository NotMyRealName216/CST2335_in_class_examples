import 'package:encrypt_shared_preferences/provider.dart';

/// Simple repository pattern for user profile data.
/// Backed by EncryptedSharedPreferences (already initialized in main()).
class UserRepository {
  // Storage keys
  static const _kFirstName = 'repo_first_name';
  static const _kLastName  = 'repo_last_name';
  static const _kPhone     = 'repo_phone';
  static const _kEmail     = 'repo_email';

  // In-memory state
  String firstName = '';
  String lastName  = '';
  String phone     = '';
  String email     = '';

  Future<void> loadData() async {
    final store = EncryptedSharedPreferences.getInstance();
    firstName = store.getString(_kFirstName) ?? '';
    lastName  = store.getString(_kLastName)  ?? '';
    phone     = store.getString(_kPhone)     ?? '';
    email     = store.getString(_kEmail)     ?? '';
  }

  Future<void> saveData() async {
    final store = EncryptedSharedPreferences.getInstance();
    store.setString(_kFirstName, firstName);
    store.setString(_kLastName,  lastName);
    store.setString(_kPhone,     phone);
    store.setString(_kEmail,     email);
  }
}

// Single shared instance for the app.
final userRepo = UserRepository();
