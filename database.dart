// STAGE 2: a temporary "database" that keeps everything in memory.
// It has the SAME method names as the SQLite version we write later (Stage 4),
// so the screens never have to change. Data is lost when the app closes.
import 'dart:typed_data';
import 'models.dart';

/// The one database object used by every screen (set in main()).
late final AppDatabase db;

class AppDatabase {
  AppDatabase._();

  /// [path] is ignored here. It is only used by the SQLite version.
  static Future<AppDatabase> open([String? path]) async => AppDatabase._();

  final List<User> _users = [];
  final Map<String, String> _passwords = {}; // email -> password
  final List<Outfit> _outfits = [];
  int _nextOutfitId = 1;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> close() async {}

  // -------------------------------------------------------------------------
  // users
  // -------------------------------------------------------------------------

  Future<User> register(String email, String password) async {
    email = email.trim().toLowerCase();
    if (!_emailRe.hasMatch(email)) {
      throw AuthException('Please enter a valid email.');
    }
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    if (_users.any((u) => u.email == email)) {
      throw AuthException('That email is already registered.');
    }

    final user = User(_users.length + 1, email, null);
    _users.add(user);
    _passwords[email] = password;
    return user;
  }

  Future<User> login(String email, String password) async {
    email = email.trim().toLowerCase();
    final found = _users.where((u) => u.email == email);
    if (found.isEmpty || _passwords[email] != password) {
      throw AuthException('Wrong email or password.');
    }
    return found.first;
  }

  Future<void> setAesthetic(int userId, String aestheticId) async {
    if (aestheticById(aestheticId) == null) {
      throw ArgumentError('Unknown aesthetic $aestheticId');
    }
    final i = _users.indexWhere((u) => u.id == userId);
    _users[i] = User(userId, _users[i].email, aestheticId);
  }

  // -------------------------------------------------------------------------
  // outfits
  // -------------------------------------------------------------------------

  Future<int> addOutfit({
    required int userId,
    required String category,
    required String title,
    String notes = '',
    required Uint8List image,
  }) async {
    final id = _nextOutfitId++;
    _outfits.add(
      Outfit(
        id: id,
        userId: userId,
        category: category,
        title: title.trim().isEmpty ? 'Untitled fit' : title.trim(),
        notes: notes.trim(),
        image: image,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    return id;
  }

  /// Outfits of one user, newest first. [category] null = all categories.
  Future<List<Outfit>> outfits(int userId, {String? category}) async {
    return _outfits
        .where(
          (o) =>
      o.userId == userId &&
          (category == null || o.category == category),
    )
        .toList()
        .reversed
        .toList();
  }

  /// Deletes an outfit only if it belongs to [userId].
  Future<void> deleteOutfit(int userId, int outfitId) async {
    _outfits.removeWhere((o) => o.id == outfitId && o.userId == userId);
  }
}