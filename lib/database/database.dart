
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> initDatabase() async {
  // 获取应用文档目录路径
  final dir = await getApplicationDocumentsDirectory();
  final dbPath = join(dir.path, 'my_database.db');

  // 打开数据库（若不存在则创建）
  return await openDatabase(
    dbPath,
    version: 1, // 版本号（用于升级）
    onCreate: (db, version) async {
      // 创建表
      await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          age INTEGER
        )
      ''');
      print('表创建成功');
    },
    onUpgrade: (db, oldVersion, newVersion) {
      // 数据库升级逻辑（如新增表/字段）
    },
  );
}