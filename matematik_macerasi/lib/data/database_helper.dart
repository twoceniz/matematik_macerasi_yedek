import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Çocuk profili modeli (sqflite `profiles` tablosu ile birebir).
class UserProfile {
  const UserProfile({
    this.id,
    required this.nickname,
    required this.avatar,
    required this.grade,
    required this.stars,
  });

  final int? id;
  final String nickname;

  /// 'fox' | 'panda' | 'rabbit' | 'bear'
  final String avatar;

  /// 1 veya 2 (1. ve 2. sınıf içerikleri ayrı tutulur)
  final int grade;
  final int stars;

  UserProfile copyWith({
    int? id,
    String? nickname,
    String? avatar,
    int? grade,
    int? stars,
  }) {
    return UserProfile(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      avatar: avatar ?? this.avatar,
      grade: grade ?? this.grade,
      stars: stars ?? this.stars,
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nickname': nickname,
        'avatar': avatar,
        'grade': grade,
        'stars': stars,
      };

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
        id: map['id'] as int,
        nickname: map['nickname'] as String,
        avatar: map['avatar'] as String,
        grade: map['grade'] as int,
        stars: (map['stars'] as int?) ?? 0,
      );
}

/// Uygulamanın sqflite veritabanı yöneticisi.
/// Tüm tablolar ilk kurulumda oluşturulur ki sonraki adımlarda uygulamayı
/// emülatörden silip yeniden kurmak gerekmesin.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'matematik_macerasi.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, _dbName),
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    // 1) Çocuk profili
    batch.execute('''
      CREATE TABLE profiles (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        nickname TEXT    NOT NULL,
        avatar   TEXT    NOT NULL,
        grade    INTEGER NOT NULL CHECK (grade IN (1, 2)),
        stars    INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 2) Oynanan oyun oturumları (sonraki adımlarda kullanılacak)
    batch.execute('''
      CREATE TABLE game_sessions (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        game_id    TEXT    NOT NULL,
        grade      INTEGER NOT NULL,
        correct    INTEGER NOT NULL,
        total      INTEGER NOT NULL,
        stars      INTEGER NOT NULL,
        played_at  INTEGER NOT NULL
      )
    ''');

    // 3) Kazanım bazlı takip (İlerlemem ve Veli ekranları için)
    batch.execute('''
      CREATE TABLE skill_progress (
        profile_id INTEGER NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        skill_key  TEXT    NOT NULL,
        correct    INTEGER NOT NULL DEFAULT 0,
        total      INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (profile_id, skill_key)
      )
    ''');

    // 4) Ayarlar (ses, sesli okuma, günlük hatırlatma)
    batch.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await batch.commit(noResult: true);
  }

  /// Kayıtlı aktif profili getirir (yoksa null döner).
  Future<UserProfile?> getActiveProfile() async {
    final db = await database;
    final rows = await db.query('profiles', orderBy: 'id ASC', limit: 1);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  /// Profili kaydeder (ilk kez ise ekler, varsa günceller).
  Future<UserProfile> saveProfile({
    required String nickname,
    required String avatar,
    required int grade,
  }) async {
    final db = await database;
    final existing = await getActiveProfile();
    if (existing == null) {
      final fresh = UserProfile(
        nickname: nickname,
        avatar: avatar,
        grade: grade,
        stars: 0,
      );
      final id = await db.insert('profiles', fresh.toMap());
      return fresh.copyWith(id: id);
    } else {
      final updated = existing.copyWith(
        nickname: nickname,
        avatar: avatar,
        grade: grade,
      );
      await db.update(
        'profiles',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      return updated;
    }
  }
}