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

    batch.execute('''
      CREATE TABLE profiles (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        nickname TEXT    NOT NULL,
        avatar   TEXT    NOT NULL,
        grade    INTEGER NOT NULL CHECK (grade IN (1, 2)),
        stars    INTEGER NOT NULL DEFAULT 0
      )
    ''');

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

    batch.execute('''
      CREATE TABLE skill_progress (
        profile_id INTEGER NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        skill_key  TEXT    NOT NULL,
        correct    INTEGER NOT NULL DEFAULT 0,
        total      INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (profile_id, skill_key)
      )
    ''');

    batch.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await batch.commit(noResult: true);
  }

  Future<UserProfile?> getActiveProfile() async {
    final db = await database;
    final rows = await db.query('profiles', orderBy: 'id ASC', limit: 1);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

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

  /// Oyun bittiğinde oturumu, kazanılan yıldızları ve MEB kazanım ilerlemesini kaydeder.
  Future<UserProfile?> recordGameResult({
    required String gameId,
    required int correct,
    required int total,
    required int earnedStars,
    required List<String> outcomeCodes,
  }) async {
    final db = await database;
    final profile = await getActiveProfile();
    if (profile?.id == null) return profile;
    final profileId = profile!.id!;

    await db.transaction((txn) async {
      await txn.insert('game_sessions', {
        'profile_id': profileId,
        'game_id': gameId,
        'grade': profile.grade,
        'correct': correct,
        'total': total,
        'stars': earnedStars,
        'played_at': DateTime.now().millisecondsSinceEpoch,
      });

      await txn.rawUpdate(
        'UPDATE profiles SET stars = stars + ? WHERE id = ?',
        [earnedStars, profileId],
      );

      for (final code in outcomeCodes) {
        final existing = await txn.query(
          'skill_progress',
          where: 'profile_id = ? AND skill_key = ?',
          whereArgs: [profileId, code],
        );
        if (existing.isEmpty) {
          await txn.insert('skill_progress', {
            'profile_id': profileId,
            'skill_key': code,
            'correct': correct,
            'total': total,
          });
        } else {
          await txn.rawUpdate(
            '''
            UPDATE skill_progress
            SET correct = correct + ?, total = total + ?
            WHERE profile_id = ? AND skill_key = ?
            ''',
            [correct, total, profileId, code],
          );
        }
      }
    });

    return getActiveProfile();
  }

  /// Bugün oynanan toplam oyun sayısını döner (Ana Sayfa Günlük Hedef için).
  Future<int> getTodayGameCount() async {
    final db = await database;
    final profile = await getActiveProfile();
    if (profile?.id == null) return 0;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM game_sessions WHERE profile_id = ? AND played_at >= ?',
      [profile!.id, startOfDay],
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }
}