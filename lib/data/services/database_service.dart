import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';


/// Database Service for Nurtivue
/// Handles all local SQLite database operations
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'nurtivue.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // User Profile Table
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        date_of_birth TEXT,
        current_mode TEXT DEFAULT 'period',
        default_cycle_length INTEGER DEFAULT 28,
        default_period_length INTEGER DEFAULT 5,
        notifications_enabled INTEGER DEFAULT 1,
        onboarding_completed INTEGER DEFAULT 0,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Period Logs Table
    await db.execute('''
      CREATE TABLE period_logs (
        id TEXT PRIMARY KEY,
        period_start_date TEXT NOT NULL,
        period_end_date TEXT,
        flow_intensity TEXT,
        notes TEXT,
        symptoms TEXT,
        mood TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Daily Logs Table (for symptoms, mood, etc.)
    await db.execute('''
      CREATE TABLE daily_logs (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        log_type TEXT NOT NULL,
        data TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Pregnancy Table
    await db.execute('''
      CREATE TABLE pregnancies (
        id TEXT PRIMARY KEY,
        last_menstrual_period TEXT NOT NULL,
        due_date TEXT NOT NULL,
        confirmed_due_date TEXT,
        is_active INTEGER DEFAULT 1,
        delivery_date TEXT,
        notes TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Kick Count Sessions
    await db.execute('''
      CREATE TABLE kick_count_sessions (
        id TEXT PRIMARY KEY,
        pregnancy_id TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT,
        kick_count INTEGER DEFAULT 0,
        kick_times TEXT,
        notes TEXT,
        created_at TEXT,
        FOREIGN KEY (pregnancy_id) REFERENCES pregnancies (id)
      )
    ''');

    // Contraction Logs
    await db.execute('''
      CREATE TABLE contraction_logs (
        id TEXT PRIMARY KEY,
        pregnancy_id TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT,
        intensity TEXT,
        notes TEXT,
        created_at TEXT,
        FOREIGN KEY (pregnancy_id) REFERENCES pregnancies (id)
      )
    ''');

    // Weight Logs
    await db.execute('''
      CREATE TABLE weight_logs (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        weight REAL NOT NULL,
        unit TEXT DEFAULT 'kg',
        notes TEXT,
        created_at TEXT
      )
    ''');

    // Postpartum Records
    await db.execute('''
      CREATE TABLE postpartum_records (
        id TEXT PRIMARY KEY,
        delivery_date TEXT NOT NULL,
        baby_name TEXT,
        is_active INTEGER DEFAULT 1,
        notes TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Feeding Logs
    await db.execute('''
      CREATE TABLE feeding_logs (
        id TEXT PRIMARY KEY,
        postpartum_id TEXT NOT NULL,
        feeding_type TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT,
        duration_minutes INTEGER,
        side TEXT,
        amount_ml REAL,
        notes TEXT,
        created_at TEXT,
        FOREIGN KEY (postpartum_id) REFERENCES postpartum_records (id)
      )
    ''');

    // Diaper Logs
    await db.execute('''
      CREATE TABLE diaper_logs (
        id TEXT PRIMARY KEY,
        postpartum_id TEXT NOT NULL,
        time TEXT NOT NULL,
        diaper_type TEXT NOT NULL,
        stool_color TEXT,
        notes TEXT,
        created_at TEXT,
        FOREIGN KEY (postpartum_id) REFERENCES postpartum_records (id)
      )
    ''');

    // Baby Sleep Logs
    await db.execute('''
      CREATE TABLE baby_sleep_logs (
        id TEXT PRIMARY KEY,
        postpartum_id TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT,
        duration_minutes INTEGER,
        quality TEXT,
        notes TEXT,
        created_at TEXT,
        FOREIGN KEY (postpartum_id) REFERENCES postpartum_records (id)
      )
    ''');

    // Mood Logs
    await db.execute('''
      CREATE TABLE mood_logs (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        mood TEXT NOT NULL,
        energy_level INTEGER,
        anxiety_level INTEGER,
        notes TEXT,
        created_at TEXT
      )
    ''');

    // Appointments
    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        date_time TEXT NOT NULL,
        location TEXT,
        doctor_name TEXT,
        appointment_type TEXT,
        notes TEXT,
        reminder_enabled INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
  }

  // ============ User Profile Methods ============

  Future<Map<String, dynamic>?> getUserProfile() async {
    final db = await database;
    final results = await db.query('user_profile', limit: 1);
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> saveUserProfile(Map<String, dynamic> profile) async {
    final db = await database;
    final existing = await getUserProfile();
    
    if (existing != null) {
      return await db.update(
        'user_profile',
        {...profile, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [existing['id']],
      );
    } else {
      return await db.insert('user_profile', {
        ...profile,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
  }

  // ============ Period Log Methods ============

  Future<List<Map<String, dynamic>>> getPeriodLogs() async {
    final db = await database;
    return await db.query('period_logs', orderBy: 'period_start_date DESC');
  }

  Future<int> insertPeriodLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('period_logs', log);
  }

  Future<int> updatePeriodLog(String id, Map<String, dynamic> log) async {
    final db = await database;
    return await db.update('period_logs', log, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deletePeriodLog(String id) async {
    final db = await database;
    return await db.delete('period_logs', where: 'id = ?', whereArgs: [id]);
  }

  // ============ Daily Log Methods ============

  Future<List<Map<String, dynamic>>> getDailyLogs({String? date, String? logType}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    
    if (date != null && logType != null) {
      where = 'date = ? AND log_type = ?';
      whereArgs = [date, logType];
    } else if (date != null) {
      where = 'date = ?';
      whereArgs = [date];
    } else if (logType != null) {
      where = 'log_type = ?';
      whereArgs = [logType];
    }
    
    return await db.query('daily_logs', where: where, whereArgs: whereArgs, orderBy: 'date DESC');
  }

  Future<int> insertDailyLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('daily_logs', log);
  }

  // ============ Pregnancy Methods ============

  Future<Map<String, dynamic>?> getActivePregnancy() async {
    final db = await database;
    final results = await db.query('pregnancies', where: 'is_active = 1', limit: 1);
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> insertPregnancy(Map<String, dynamic> pregnancy) async {
    final db = await database;
    return await db.insert('pregnancies', pregnancy);
  }

  Future<int> updatePregnancy(String id, Map<String, dynamic> pregnancy) async {
    final db = await database;
    return await db.update('pregnancies', pregnancy, where: 'id = ?', whereArgs: [id]);
  }

  // ============ Kick Count Methods ============

  Future<List<Map<String, dynamic>>> getKickCountSessions(String pregnancyId) async {
    final db = await database;
    return await db.query('kick_count_sessions', 
        where: 'pregnancy_id = ?', 
        whereArgs: [pregnancyId],
        orderBy: 'start_time DESC');
  }

  Future<int> insertKickCountSession(Map<String, dynamic> session) async {
    final db = await database;
    return await db.insert('kick_count_sessions', session);
  }

  Future<int> updateKickCountSession(String id, Map<String, dynamic> session) async {
    final db = await database;
    return await db.update('kick_count_sessions', session, where: 'id = ?', whereArgs: [id]);
  }

  // ============ Contraction Log Methods ============

  Future<List<Map<String, dynamic>>> getContractionLogs(String pregnancyId) async {
    final db = await database;
    return await db.query('contraction_logs',
        where: 'pregnancy_id = ?',
        whereArgs: [pregnancyId],
        orderBy: 'start_time DESC');
  }

  Future<int> insertContractionLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('contraction_logs', log);
  }

  // ============ Weight Log Methods ============

  Future<List<Map<String, dynamic>>> getWeightLogs() async {
    final db = await database;
    return await db.query('weight_logs', orderBy: 'date DESC');
  }

  Future<int> insertWeightLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('weight_logs', log);
  }

  // ============ Postpartum Methods ============

  Future<Map<String, dynamic>?> getActivePostpartum() async {
    final db = await database;
    final results = await db.query('postpartum_records', where: 'is_active = 1', limit: 1);
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> insertPostpartum(Map<String, dynamic> record) async {
    final db = await database;
    return await db.insert('postpartum_records', record);
  }

  Future<int> updatePostpartum(String id, Map<String, dynamic> record) async {
    final db = await database;
    return await db.update('postpartum_records', record, where: 'id = ?', whereArgs: [id]);
  }

  // ============ Feeding Log Methods ============

  Future<List<Map<String, dynamic>>> getFeedingLogs(String postpartumId, {String? date}) async {
    final db = await database;
    String where = 'postpartum_id = ?';
    List<dynamic> whereArgs = [postpartumId];
    
    if (date != null) {
      where += ' AND date(start_time) = ?';
      whereArgs.add(date);
    }
    
    return await db.query('feeding_logs', where: where, whereArgs: whereArgs, orderBy: 'start_time DESC');
  }

  Future<int> insertFeedingLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('feeding_logs', log);
  }

  // ============ Diaper Log Methods ============

  Future<List<Map<String, dynamic>>> getDiaperLogs(String postpartumId, {String? date}) async {
    final db = await database;
    String where = 'postpartum_id = ?';
    List<dynamic> whereArgs = [postpartumId];
    
    if (date != null) {
      where += ' AND date(time) = ?';
      whereArgs.add(date);
    }
    
    return await db.query('diaper_logs', where: where, whereArgs: whereArgs, orderBy: 'time DESC');
  }

  Future<int> insertDiaperLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('diaper_logs', log);
  }

  // ============ Baby Sleep Log Methods ============

  Future<List<Map<String, dynamic>>> getBabySleepLogs(String postpartumId, {String? date}) async {
    final db = await database;
    String where = 'postpartum_id = ?';
    List<dynamic> whereArgs = [postpartumId];
    
    if (date != null) {
      where += ' AND date(start_time) = ?';
      whereArgs.add(date);
    }
    
    return await db.query('baby_sleep_logs', where: where, whereArgs: whereArgs, orderBy: 'start_time DESC');
  }

  Future<int> insertBabySleepLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('baby_sleep_logs', log);
  }

  // ============ Mood Log Methods ============

  Future<List<Map<String, dynamic>>> getMoodLogs({int? limit}) async {
    final db = await database;
    return await db.query('mood_logs', orderBy: 'date DESC', limit: limit);
  }

  Future<int> insertMoodLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert('mood_logs', log);
  }

  // ============ Appointment Methods ============

  Future<List<Map<String, dynamic>>> getAppointments({bool upcoming = false}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    
    if (upcoming) {
      where = 'date_time >= ?';
      whereArgs = [DateTime.now().toIso8601String()];
    }
    
    return await db.query('appointments', where: where, whereArgs: whereArgs, orderBy: 'date_time ASC');
  }

  Future<int> insertAppointment(Map<String, dynamic> appointment) async {
    final db = await database;
    return await db.insert('appointments', appointment);
  }

  Future<int> updateAppointment(String id, Map<String, dynamic> appointment) async {
    final db = await database;
    return await db.update('appointments', appointment, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAppointment(String id) async {
    final db = await database;
    return await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  // ============ Utility Methods ============

  Future<void> deleteAllData() async {
    final db = await database;
    await db.delete('period_logs');
    await db.delete('daily_logs');
    await db.delete('pregnancies');
    await db.delete('kick_count_sessions');
    await db.delete('contraction_logs');
    await db.delete('weight_logs');
    await db.delete('postpartum_records');
    await db.delete('feeding_logs');
    await db.delete('diaper_logs');
    await db.delete('baby_sleep_logs');
    await db.delete('mood_logs');
    await db.delete('appointments');
    await db.delete('user_profile');
  }

  Future<Map<String, dynamic>> exportAllData() async {
    final db = await database;
    
    return {
      'user_profile': await db.query('user_profile'),
      'period_logs': await db.query('period_logs'),
      'daily_logs': await db.query('daily_logs'),
      'pregnancies': await db.query('pregnancies'),
      'kick_count_sessions': await db.query('kick_count_sessions'),
      'contraction_logs': await db.query('contraction_logs'),
      'weight_logs': await db.query('weight_logs'),
      'postpartum_records': await db.query('postpartum_records'),
      'feeding_logs': await db.query('feeding_logs'),
      'diaper_logs': await db.query('diaper_logs'),
      'baby_sleep_logs': await db.query('baby_sleep_logs'),
      'mood_logs': await db.query('mood_logs'),
      'appointments': await db.query('appointments'),
      'exported_at': DateTime.now().toIso8601String(),
    };
  }
}
