import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:kimo2/core/constants/app_constants.dart';

/// 本地数据库接口
class LocalDatabase {
  static Database? _database;
  static bool _initialized = false;
  
  /// 初始化数据库（需要在main函数中调用）
  static Future<void> init() async {
    if (_initialized) return;
    
    // 桌面平台需要使用 sqflite_common_ffi
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    
    _initialized = true;
  }
  
  /// 获取数据库实例
  static Future<Database> get database async {
    if (!_initialized) {
      await init();
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  /// 初始化数据库
  static Future<Database> _initDatabase() async {
    String dbPath;
    
    // 桌面平台使用应用数据目录
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final appDir = await getApplicationDocumentsDirectory();
      dbPath = join(appDir.path, AppConstants.databaseName);
    } else {
      // 移动平台使用默认路径
      // 注意：getDatabasesPath 在桌面平台不可用，所以这里只在移动平台调用
      try {
        final path = await getDatabasesPath();
        dbPath = join(path, AppConstants.databaseName);
      } catch (e) {
        // 如果 getDatabasesPath 不可用，使用应用文档目录
        final appDir = await getApplicationDocumentsDirectory();
        dbPath = join(appDir.path, AppConstants.databaseName);
      }
    }
    
    return await openDatabase(
      dbPath,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  /// 创建数据库表
  static Future<void> _onCreate(Database db, int version) async {
    // 笔记表
    await db.execute('''
      CREATE TABLE notes (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        subType TEXT,
        spaceId TEXT NOT NULL,
        title TEXT,
        content TEXT,
        scoreData TEXT,
        name TEXT,
        date TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        isPinned INTEGER DEFAULT 0,
        colorMark INTEGER DEFAULT 0,
        isDeleted INTEGER DEFAULT 0,
        deletedAt TEXT,
        sourceNoteId TEXT,
        author TEXT,
        price TEXT,
        timeSignature INTEGER,
        keySignature TEXT,
        isRepeating INTEGER DEFAULT 0,
        reminderDays INTEGER,
        reminderEnabled INTEGER DEFAULT 0,
        FOREIGN KEY (spaceId) REFERENCES spaces(id)
      )
    ''');
    
    // 笔记扩展数据表（JSON格式存储复杂数据）
    await db.execute('''
      CREATE TABLE note_extras (
        noteId TEXT PRIMARY KEY,
        imagePaths TEXT,
        audioPaths TEXT,
        referencedNoteIds TEXT,
        tags TEXT,
        chordTrack TEXT,
        lyrics TEXT,
        beforeNoteIds TEXT,
        afterNoteIds TEXT,
        tableOfContents TEXT,
        preface TEXT,
        postscript TEXT,
        FOREIGN KEY (noteId) REFERENCES notes(id) ON DELETE CASCADE
      )
    ''');
    
    // 空间表
    await db.execute('''
      CREATE TABLE spaces (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    
    // 用户表
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        phone TEXT,
        nickname TEXT NOT NULL,
        avatar TEXT,
        bio TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    
    // 设置表
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    
    // 创建索引
    await db.execute('CREATE INDEX idx_notes_spaceId ON notes(spaceId)');
    await db.execute('CREATE INDEX idx_notes_createdAt ON notes(createdAt)');
    await db.execute('CREATE INDEX idx_notes_isDeleted ON notes(isDeleted)');
    await db.execute('CREATE INDEX idx_notes_isPinned ON notes(isPinned)');
  }
  
  /// 数据库升级
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // TODO: 实现数据库升级逻辑
  }
  
  /// 关闭数据库
  static Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

