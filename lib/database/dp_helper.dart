// db_helper.dart
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/db_song.dart';
import '../models/favorite_item.dart';
import '../models/history_item.dart';

class DbHelper {
  static const _databaseName = 'music_database.db';
  static const _databaseVersion = 2; // 版本号增加

  // 单例模式
  static late Database _database;
  static DbHelper? _instance;

  DbHelper._internal();

  factory DbHelper() {
    _instance ??= DbHelper._internal();
    return _instance!;
  }

  Future<Database> get database async {
    _database = await _initDatabase();
    return _database;
  }

  // 初始化数据库
  Future<Database> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = join(dir.path, _databaseName);

    return await openDatabase(
      dbPath,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // 创建表
  Future<void> _onCreate(Database db, int version) async {
    // 歌曲表
    await db.execute('''
      CREATE TABLE songs(
        id TEXT PRIMARY KEY,
        context TEXT NOT NULL
      )
    ''');

    // 历史记录表
    await db.execute('''
      CREATE TABLE history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        song_id TEXT NOT NULL,
        play_time TEXT NOT NULL,
        play_count INTEGER DEFAULT 1,
        FOREIGN KEY (song_id) REFERENCES songs (id) ON DELETE CASCADE
      )
    ''');

    // 收藏表
    await db.execute('''
      CREATE TABLE favorites(
        song_id TEXT PRIMARY KEY,
        add_time TEXT NOT NULL,
        FOREIGN KEY (song_id) REFERENCES songs (id) ON DELETE CASCADE
      )
    ''');

    // 创建索引提高查询性能
    await db.execute('CREATE INDEX idx_history_song_id ON history(song_id)');
    await db.execute('CREATE INDEX idx_history_play_time ON history(play_time)');
  }

  // 数据库升级
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // 从版本1升级到版本2，添加history和favorites表
      await db.execute('''
        CREATE TABLE history(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          song_id TEXT NOT NULL,
          play_time TEXT NOT NULL,
          play_count INTEGER DEFAULT 1,
          FOREIGN KEY (song_id) REFERENCES songs (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE favorites(
          song_id TEXT PRIMARY KEY,
          add_time TEXT NOT NULL,
          FOREIGN KEY (song_id) REFERENCES songs (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('CREATE INDEX idx_history_song_id ON history(song_id)');
      await db.execute('CREATE INDEX idx_history_play_time ON history(play_time)');
    }
  }

  // 歌曲相关操作（保持不变）
  // ... [之前的所有歌曲操作方法] ...
// 歌曲相关操作

  Future<int> insertSong(DbSong song) async {
    final db = await database;
    return await db.insert(
      'songs',
      song.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DbSong>> getAllSongs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('songs');
    return List.generate(maps.length, (i) => DbSong.fromMap(maps[i]));
  }

  Future<DbSong?> getSongById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'songs',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return DbSong.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateSong(DbSong song) async {
    final db = await database;
    return await db.update(
      'songs',
      song.toMap(),
      where: 'id = ?',
      whereArgs: [song.id],
    );
  }

  Future<int> deleteSong(String id) async {
    final db = await database;
    return await db.delete(
      'songs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearAllSongs() async {
    final db = await database;
    return await db.delete('songs');
  }

  // 其他通用方法

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(
      table,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.query(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<int> update(String table, Map<String, dynamic> data, {required String where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.update(
      table,
      data,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<int> delete(String table, {required String where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
  // ========== 历史记录相关操作 ==========

  // 添加或更新历史记录
  Future<void> addToHistory(String songId) async {
    final db = await database;

    // 检查是否已存在
    final existing = await db.query(
      'history',
      where: 'song_id = ?',
      whereArgs: [songId],
    );

    final now = DateTime.now().toIso8601String();

    if (existing.isNotEmpty) {
      // 已存在，更新播放时间和计数
      await db.update(
        'history',
        {
          'play_time': now,
          'play_count': (existing.first['play_count'] as int) + 1,
        },
        where: 'song_id = ?',
        whereArgs: [songId],
      );
    } else {
      // 新记录
      await db.insert(
        'history',
        {
          'song_id': songId,
          'play_time': now,
          'play_count': 1,
        },
      );
    }
  }

  // 获取所有历史记录（按播放时间倒序）
  Future<List<HistoryItem>> getAllHistory() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'history',
      orderBy: 'play_time DESC',
    );
    return maps.map((map) => HistoryItem.fromMap(map)).toList();
  }

  // 获取最近播放的N条记录
  Future<List<HistoryItem>> getRecentHistory(int limit) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'history',
      orderBy: 'play_time DESC',
      limit: limit,
    );
    return maps.map((map) => HistoryItem.fromMap(map)).toList();
  }

  // 清除所有历史记录
  Future<int> clearAllHistory() async {
    final db = await database;
    return await db.delete('history');
  }

  // 删除单条历史记录
  Future<int> removeFromHistory(String songId) async {
    final db = await database;
    return await db.delete(
      'history',
      where: 'song_id = ?',
      whereArgs: [songId],
    );
  }

  // ========== 收藏相关操作 ==========

  // 添加到收藏
  Future<int> addToFavorites(String songId) async {
    final db = await database;
    return await db.insert(
      'favorites',
      {
        'song_id': songId,
        'add_time': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 检查是否已收藏
  Future<bool> isFavorite(String songId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      where: 'song_id = ?',
      whereArgs: [songId],
    );
    return maps.isNotEmpty;
  }

  // 获取所有收藏（按添加时间倒序）
  Future<List<FavoriteItem>> getAllFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      orderBy: 'add_time DESC',
    );
    return maps.map((map) => FavoriteItem.fromMap(map)).toList();
  }

  // 从收藏中移除
  Future<int> removeFromFavorites(String songId) async {
    final db = await database;
    return await db.delete(
      'favorites',
      where: 'song_id = ?',
      whereArgs: [songId],
    );
  }


}