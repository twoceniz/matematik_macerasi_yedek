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

/// Bir MEB kazanımının (MAT.1.* / MAT.2.*) Öğrenme Döngüsündeki ilerleme durumu.
class OutcomeProgress {
  const OutcomeProgress({
    required this.code,
    required this.correct,
    required this.total,
    required this.lessonDone,
    required this.gameDone,
    required this.quizDone,
  });

  final String code;
  final int correct;
  final int total;
  final bool lessonDone;
  final bool gameDone;
  final bool quizDone;

  double get accuracy => total == 0 ? 0 : correct / total;

  /// Öğrenciyi zorlamadan: kazanım testi çözüldüyse VEYA konu/oyun tamamlanıp
  /// en az %60 başarı sağlandıysa kazanım tamamlanmış sayılır.
  bool get isCompleted =>
      quizDone || ((lessonDone || gameDone) && total >= 3 && accuracy >= 0.6);

  factory OutcomeProgress.fromMap(Map<String, Object?> map) => OutcomeProgress(
        code: map['skill_key'] as String,
        correct: (map['correct'] as int?) ?? 0,
        total: (map['total'] as int?) ?? 0,
        lessonDone: ((map['lesson_done'] as int?) ?? 0) == 1,
        gameDone: ((map['game_done'] as int?) ?? 0) == 1,
        quizDone: ((map['quiz_done'] as int?) ?? 0) == 1,
      );
}

/// Uygulamanın sqflite veritabanı yöneticisi.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'matematik_macerasi.db';
  static const _dbVersion = 2;

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, _dbName),
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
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
        profile_id  INTEGER NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        skill_key   TEXT    NOT NULL,
        correct     INTEGER NOT NULL DEFAULT 0,
        total       INTEGER NOT NULL DEFAULT 0,
        lesson_done INTEGER NOT NULL DEFAULT 0,
        game_done   INTEGER NOT NULL DEFAULT 0,
        quiz_done   INTEGER NOT NULL DEFAULT 0,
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

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      for (final col in ['lesson_done', 'game_done', 'quiz_done']) {
        try {
          await db.execute(
            'ALTER TABLE skill_progress ADD COLUMN $col INTEGER NOT NULL DEFAULT 0',
          );
        } catch (_) {}
      }
    }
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

  /// Öğrenme döngüsü 2. adım: Kazanım konu anlatımı & örnekleri incelendi olarak işaretler.
  Future<void> markLessonStudied(String outcomeCode) async {
    final db = await database;
    final profile = await getActiveProfile();
    if (profile?.id == null) return;
    final profileId = profile!.id!;

    final existing = await db.query(
      'skill_progress',
      where: 'profile_id = ? AND skill_key = ?',
      whereArgs: [profileId, outcomeCode],
    );
    if (existing.isEmpty) {
      await db.insert('skill_progress', {
        'profile_id': profileId,
        'skill_key': outcomeCode,
        'correct': 0,
        'total': 0,
        'lesson_done': 1,
        'game_done': 0,
        'quiz_done': 0,
      });
    } else {
      await db.update(
        'skill_progress',
        {'lesson_done': 1},
        where: 'profile_id = ? AND skill_key = ?',
        whereArgs: [profileId, outcomeCode],
      );
    }
  }

  /// Oyun veya kazanım testi bittiğinde oturumu, yıldızları ve MEB kazanım ilerlemesini kaydeder.
  Future<UserProfile?> recordGameResult({
    required String gameId,
    required int correct,
    required int total,
    required int earnedStars,
    required List<String> outcomeCodes,
    bool isQuiz = false,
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

      final gameFlag = isQuiz ? 0 : 1;
      final quizFlag = isQuiz ? 1 : 0;

      for (final code in outcomeCodes.toSet()) {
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
            'lesson_done': 0,
            'game_done': gameFlag,
            'quiz_done': quizFlag,
          });
        } else {
          await txn.rawUpdate(
            '''
            UPDATE skill_progress
            SET correct = correct + ?,
                total = total + ?,
                game_done = CASE WHEN ? = 1 THEN 1 ELSE game_done END,
                quiz_done = CASE WHEN ? = 1 THEN 1 ELSE quiz_done END
            WHERE profile_id = ? AND skill_key = ?
            ''',
            [correct, total, gameFlag, quizFlag, profileId, code],
          );
        }
      }
    });

    return getActiveProfile();
  }

  /// Aktif profilin tüm MEB kazanım ilerlemelerini harita olarak döner.
  Future<Map<String, OutcomeProgress>> getOutcomeProgressMap() async {
    final db = await database;
    final profile = await getActiveProfile();
    if (profile?.id == null) return {};

    final rows = await db.query(
      'skill_progress',
      where: 'profile_id = ?',
      whereArgs: [profile!.id],
    );
    return {
      for (final row in rows)
        row['skill_key'] as String: OutcomeProgress.fromMap(row),
    };
  }

  /// Bugün oynanan toplam oyun sayısını döner (Ana Sayfa Günlük Hedef için).
  Future<int> getTodayGameCount() async {
    final db = await database;
    final profile = await getActiveProfile();
    if (profile?.id == null) return 0;

    final now = DateTime.now();
    final startOfDay =
        DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM game_sessions WHERE profile_id = ? AND played_at >= ?',
      [profile!.id, startOfDay],
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }
}