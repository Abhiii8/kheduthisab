import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/season_record.dart';
import '../models/rokad.dart';
import '../models/majoor_upad.dart';
import '../models/anaj_upad.dart';
import '../models/general_kharcha.dart';
import '../models/product_sale.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kheduthisab.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Season Records table
    await db.execute('''
      CREATE TABLE season_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        year INTEGER NOT NULL,
        season TEXT NOT NULL,
        labourName TEXT NOT NULL,
        labourBhag REAL NOT NULL DEFAULT 0,
        totalBhag REAL NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    // Rokad table
    await db.execute('''
      CREATE TABLE rokad (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seasonRecordId INTEGER NOT NULL,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
      )
    ''');

    // Majoor Upad table
    await db.execute('''
      CREATE TABLE majoor_upad (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seasonRecordId INTEGER NOT NULL,
        date TEXT NOT NULL,
        labourCount INTEGER NOT NULL,
        perDayAmount REAL NOT NULL,
        isLumpsum INTEGER DEFAULT 0,
        note TEXT,
        FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
      )
    ''');

    // Anaj Upad table
    await db.execute('''
      CREATE TABLE anaj_upad (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seasonRecordId INTEGER NOT NULL,
        cropName TEXT NOT NULL,
        productionMann REAL NOT NULL,
        pricePerMann REAL NOT NULL,
        unit TEXT DEFAULT 'mann',
        isLabourWithdrawal INTEGER DEFAULT 0,
        isLumpsum INTEGER DEFAULT 0,
        FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
      )
    ''');

    // General Kharcha table
    await db.execute('''
      CREATE TABLE general_kharcha (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seasonRecordId INTEGER NOT NULL,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
      )
    ''');

    // Product Sales table
    await db.execute('''
      CREATE TABLE product_sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seasonRecordId INTEGER NOT NULL,
        saleDate TEXT NOT NULL,
        productName TEXT NOT NULL,
        quantity REAL NOT NULL,
        pricePerMann REAL NOT NULL,
        buyerName TEXT,
        note TEXT,
        unit TEXT DEFAULT 'mann',
        isLumpsum INTEGER DEFAULT 0,
        FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_rokad_season ON rokad(seasonRecordId)');
    await db.execute('CREATE INDEX idx_majoor_season ON majoor_upad(seasonRecordId)');
    await db.execute('CREATE INDEX idx_anaj_season ON anaj_upad(seasonRecordId)');
    await db.execute('CREATE INDEX idx_kharcha_season ON general_kharcha(seasonRecordId)');
    await db.execute('CREATE INDEX idx_product_sales_season ON product_sales(seasonRecordId)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS product_sales (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          seasonRecordId INTEGER NOT NULL,
          saleDate TEXT NOT NULL,
          productName TEXT NOT NULL,
          quantity REAL NOT NULL,
          pricePerMann REAL NOT NULL,
          totalAmount REAL NOT NULL,
          buyerName TEXT,
          note TEXT,
          FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
        )
      ''');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_product_sales_season ON product_sales(seasonRecordId)');
    }
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE season_records ADD COLUMN labourBhag REAL DEFAULT 0');
        await db.execute('ALTER TABLE season_records ADD COLUMN totalBhag REAL DEFAULT 0');
      } catch (e) { }
    }
    if (oldVersion < 4) {
      try {
        await db.execute("ALTER TABLE anaj_upad ADD COLUMN unit TEXT DEFAULT 'mann'");
        await db.execute("ALTER TABLE anaj_upad ADD COLUMN isLabourWithdrawal INTEGER DEFAULT 0");
        await db.execute("ALTER TABLE product_sales ADD COLUMN unit TEXT DEFAULT 'mann'");
      } catch (e) { }
    }
    if (oldVersion < 5) {
      try {
        await db.execute("ALTER TABLE majoor_upad ADD COLUMN isLumpsum INTEGER DEFAULT 0");
      } catch (e) { }
    }
    if (oldVersion < 6) {
      try {
        await db.execute("ALTER TABLE majoor_upad ADD COLUMN note TEXT");
        await db.execute("ALTER TABLE anaj_upad ADD COLUMN isLumpsum INTEGER DEFAULT 0");
        await db.execute("ALTER TABLE product_sales ADD COLUMN isLumpsum INTEGER DEFAULT 0");
      } catch (e) { }
    }
  }

  // Season Records CRUD
  Future<int> insertSeasonRecord(SeasonRecord record) async {
    final db = await database;
    return await db.insert('season_records', record.toMap());
  }

  Future<List<SeasonRecord>> getAllSeasonRecords() async {
    final db = await database;
    final maps = await db.query('season_records', orderBy: 'year DESC, createdAt DESC');
    return maps.map((map) => SeasonRecord.fromMap(map)).toList();
  }

  Future<SeasonRecord?> getSeasonRecord(int id) async {
    final db = await database;
    final maps = await db.query(
      'season_records',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return SeasonRecord.fromMap(maps.first);
  }

  Future<List<SeasonRecord>> getSeasonRecordsByYear(int year) async {
    final db = await database;
    final maps = await db.query(
      'season_records',
      where: 'year = ?',
      whereArgs: [year],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => SeasonRecord.fromMap(map)).toList();
  }

  Future<int> deleteSeasonRecord(int id) async {
    final db = await database;
    // CASCADE delete will automatically delete all related records
    return await db.delete('season_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateSeasonRecord(SeasonRecord record) async {
    final db = await database;
    return await db.update(
      'season_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  // Rokad CRUD
  Future<int> insertRokad(Rokad rokad) async {
    final db = await database;
    return await db.insert('rokad', rokad.toMap());
  }

  Future<List<Rokad>> getRokadBySeason(int seasonRecordId) async {
    final db = await database;
    final maps = await db.query(
      'rokad',
      where: 'seasonRecordId = ?',
      whereArgs: [seasonRecordId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => Rokad.fromMap(map)).toList();
  }

  Future<int> deleteRokad(int id) async {
    final db = await database;
    return await db.delete('rokad', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateRokad(Rokad rokad) async {
    final db = await database;
    return await db.update('rokad', rokad.toMap(), where: 'id = ?', whereArgs: [rokad.id]);
  }

  // Majoor Upad CRUD
  Future<int> insertMajoorUpad(MajoorUpad majoor) async {
    final db = await database;
    return await db.insert('majoor_upad', majoor.toMap());
  }

  Future<List<MajoorUpad>> getMajoorUpadBySeason(int seasonRecordId) async {
    final db = await database;
    final maps = await db.query(
      'majoor_upad',
      where: 'seasonRecordId = ?',
      whereArgs: [seasonRecordId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => MajoorUpad.fromMap(map)).toList();
  }

  Future<int> deleteMajoorUpad(int id) async {
    final db = await database;
    return await db.delete('majoor_upad', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateMajoorUpad(MajoorUpad majoor) async {
    final db = await database;
    return await db.update('majoor_upad', majoor.toMap(), where: 'id = ?', whereArgs: [majoor.id]);
  }

  // Anaj Upad CRUD
  Future<int> insertAnajUpad(AnajUpad anaj) async {
    final db = await database;
    return await db.insert('anaj_upad', anaj.toMap());
  }

  Future<List<AnajUpad>> getAnajUpadBySeason(int seasonRecordId) async {
    final db = await database;
    final maps = await db.query(
      'anaj_upad',
      where: 'seasonRecordId = ?',
      whereArgs: [seasonRecordId],
    );
    return maps.map((map) => AnajUpad.fromMap(map)).toList();
  }

  Future<int> deleteAnajUpad(int id) async {
    final db = await database;
    return await db.delete('anaj_upad', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateAnajUpad(AnajUpad anaj) async {
    final db = await database;
    return await db.update('anaj_upad', anaj.toMap(), where: 'id = ?', whereArgs: [anaj.id]);
  }

  // General Kharcha CRUD
  Future<int> insertGeneralKharcha(GeneralKharcha kharcha) async {
    final db = await database;
    return await db.insert('general_kharcha', kharcha.toMap());
  }

  Future<List<GeneralKharcha>> getGeneralKharchaBySeason(int seasonRecordId) async {
    final db = await database;
    final maps = await db.query(
      'general_kharcha',
      where: 'seasonRecordId = ?',
      whereArgs: [seasonRecordId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => GeneralKharcha.fromMap(map)).toList();
  }

  Future<int> deleteGeneralKharcha(int id) async {
    final db = await database;
    return await db.delete('general_kharcha', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateGeneralKharcha(GeneralKharcha kharcha) async {
    final db = await database;
    return await db.update('general_kharcha', kharcha.toMap(), where: 'id = ?', whereArgs: [kharcha.id]);
  }

  // Product Sales CRUD
  Future<int> insertProductSale(ProductSale sale) async {
    final db = await database;
    return await db.insert('product_sales', sale.toMap());
  }

  Future<List<ProductSale>> getProductSalesBySeason(int seasonRecordId) async {
    final db = await database;
    final maps = await db.query(
      'product_sales',
      where: 'seasonRecordId = ?',
      whereArgs: [seasonRecordId],
      orderBy: 'saleDate DESC',
    );
    return maps.map((map) => ProductSale.fromMap(map)).toList();
  }

  Future<int> deleteProductSale(int id) async {
    final db = await database;
    return await db.delete('product_sales', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateProductSale(ProductSale sale) async {
    final db = await database;
    return await db.update('product_sales', sale.toMap(), where: 'id = ?', whereArgs: [sale.id]);
  }
}


