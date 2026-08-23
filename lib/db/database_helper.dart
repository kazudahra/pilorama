import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'parket_boshqaruv.db');
    return openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE workers (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            salaryType TEXT NOT NULL DEFAULT 'piecework',
            fixedWageAmount REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE work_entries (
            id TEXT PRIMARY KEY,
            workerId TEXT NOT NULL,
            workType TEXT NOT NULL,
            amount REAL NOT NULL,
            date TEXT NOT NULL,
            materialId TEXT,
            materialQty REAL,
            rows REAL,
            terakId TEXT,
            isGroupWork INTEGER NOT NULL DEFAULT 0,
            note TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE payments (
            id TEXT PRIMARY KEY,
            workerId TEXT NOT NULL,
            amount REAL NOT NULL,
            date TEXT NOT NULL,
            note TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE materials (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            unit TEXT NOT NULL,
            pricingMode TEXT NOT NULL DEFAULT 'perPiece',
            thicknessCm REAL,
            widthCm REAL,
            lengthCm REAL,
            unitVolumeM3 REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE dispatches (
            id TEXT PRIMARY KEY,
            terakId TEXT NOT NULL,
            materialId TEXT NOT NULL,
            quantity REAL NOT NULL,
            date TEXT NOT NULL,
            name TEXT NOT NULL DEFAULT '',
            address TEXT NOT NULL,
            phone TEXT NOT NULL,
            unitPrice REAL NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE orders (
            id TEXT PRIMARY KEY,
            terakId TEXT NOT NULL,
            materialId TEXT NOT NULL,
            quantity REAL NOT NULL,
            customerName TEXT NOT NULL,
            phone TEXT NOT NULL,
            address TEXT NOT NULL DEFAULT '',
            dueDate TEXT NOT NULL,
            isCompleted INTEGER NOT NULL DEFAULT 0,
            notifiedReady INTEGER NOT NULL DEFAULT 0,
            notifiedDueSoon INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE expenses (
            id TEXT PRIMARY KEY,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            date TEXT NOT NULL,
            note TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE teraks (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            purchaseDate TEXT NOT NULL,
            purchasePrice REAL NOT NULL,
            resCount REAL NOT NULL DEFAULT 0,
            note TEXT,
            createdAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE terak_costs (
            id TEXT PRIMARY KEY,
            terakId TEXT NOT NULL,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            date TEXT NOT NULL,
            note TEXT,
            reysCount REAL,
            pricePerReys REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE terak_materials (
            id TEXT PRIMARY KEY,
            terakId TEXT NOT NULL,
            materialId TEXT NOT NULL,
            quantity REAL NOT NULL DEFAULT 0,
            workerPrice REAL NOT NULL DEFAULT 0,
            sellingPrice REAL,
            cubeWorkerPrice REAL,
            cubePrice REAL,
            goal REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE worker_material_prices (
            workerId TEXT NOT NULL,
            materialId TEXT NOT NULL,
            price REAL NOT NULL,
            PRIMARY KEY (workerId, materialId)
          )
        ''');

        await db.execute('''
          CREATE TABLE work_types (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE materials ADD COLUMN thicknessCm REAL');
          await db.execute('ALTER TABLE materials ADD COLUMN widthCm REAL');
          await db.execute('ALTER TABLE materials ADD COLUMN lengthCm REAL');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE terak_materials ADD COLUMN cubePrice REAL');
          await db.execute(
              "ALTER TABLE workers ADD COLUMN salaryType TEXT NOT NULL DEFAULT 'piecework'");
          await db.execute('ALTER TABLE workers ADD COLUMN fixedWageAmount REAL');
          await db.execute('''
            CREATE TABLE worker_material_prices (
              workerId TEXT NOT NULL,
              materialId TEXT NOT NULL,
              price REAL NOT NULL,
              PRIMARY KEY (workerId, materialId)
            )
          ''');
        }
        if (oldVersion < 4) {
          await db.execute('ALTER TABLE materials ADD COLUMN unitVolumeM3 REAL');
          // eski 3 ta o'lchamdan (bor bo'lsa) hajmni hisoblab, yangi ustunga
          // ko'chiramiz - foydalanuvchi qayta kiritmasin
          await db.execute('''
            UPDATE materials
            SET unitVolumeM3 = (thicknessCm / 100.0) * (widthCm / 100.0) * (lengthCm / 100.0)
            WHERE thicknessCm IS NOT NULL AND widthCm IS NOT NULL AND lengthCm IS NOT NULL
          ''');
        }
        if (oldVersion < 5) {
          await db.execute(
              'ALTER TABLE terak_materials ADD COLUMN cubeWorkerPrice REAL');
        }
      },
    );
  }

  // ---------- Generic helpers ----------
  Future<List<Map<String, dynamic>>> getAll(String table) async {
    final db = await database;
    return db.query(table);
  }

  Future<void> insert(String table, Map<String, dynamic> row) async {
    final db = await database;
    await db.insert(table, row,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> update(String table, Map<String, dynamic> row, String id) async {
    final db = await database;
    await db.update(table, row, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(String table, String id) async {
    final db = await database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
