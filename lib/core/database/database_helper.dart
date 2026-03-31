import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../constants/database_constants.dart';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(DatabaseConstants.databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: DatabaseConstants.databaseVersion,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  // Wajib dilakukan di SQLite agar foreign keys aktif
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const numType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const textNull = 'TEXT';
    
    // Tabel Settings
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableSettings} (
        ${DatabaseConstants.colSettingKey} TEXT PRIMARY KEY,
        ${DatabaseConstants.colSettingValue} TEXT NOT NULL
      )
    ''');

    // Tabel Categories
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableCategories} (
        ${DatabaseConstants.colId} $idType,
        ${DatabaseConstants.colCategoryName} $textType,
        ${DatabaseConstants.colCreatedAt} $textType,
        ${DatabaseConstants.colUpdatedAt} $textType
      )
    ''');

    // Tabel Products
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableProducts} (
        ${DatabaseConstants.colId} $idType,
        ${DatabaseConstants.colProductCategoryId} INTEGER,
        ${DatabaseConstants.colProductName} $textType,
        ${DatabaseConstants.colProductPurchasePrice} $numType,
        ${DatabaseConstants.colProductSellingPrice} $numType,
        ${DatabaseConstants.colProductStock} $intType,
        ${DatabaseConstants.colProductBarcode} $textNull,
        ${DatabaseConstants.colCreatedAt} $textType,
        ${DatabaseConstants.colUpdatedAt} $textType,
        FOREIGN KEY (${DatabaseConstants.colProductCategoryId}) REFERENCES ${DatabaseConstants.tableCategories} (${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');

    // Tabel Transactions
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTransactions} (
        ${DatabaseConstants.colId} $idType,
        ${DatabaseConstants.colTransactionTotalAmount} $numType,
        ${DatabaseConstants.colTransactionDiscount} $numType,
        ${DatabaseConstants.colTransactionTax} $numType,
        ${DatabaseConstants.colTransactionPaymentMethod} $textType,
        ${DatabaseConstants.colTransactionStatus} $textType,
        ${DatabaseConstants.colCreatedAt} $textType,
        ${DatabaseConstants.colUpdatedAt} $textType
      )
    ''');

    // Tabel Transaction Items
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTransactionItems} (
        ${DatabaseConstants.colId} $idType,
        ${DatabaseConstants.colTransItemTransId} $intType,
        ${DatabaseConstants.colTransItemProductId} $intType,
        ${DatabaseConstants.colTransItemQuantity} $intType,
        ${DatabaseConstants.colTransItemPrice} $numType,
        ${DatabaseConstants.colTransItemSubtotal} $numType,
        FOREIGN KEY (${DatabaseConstants.colTransItemTransId}) REFERENCES ${DatabaseConstants.tableTransactions} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colTransItemProductId}) REFERENCES ${DatabaseConstants.tableProducts} (${DatabaseConstants.colId})
      )
    ''');

    // Tabel Debts (Kasbon/Piutang)
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableDebts} (
        ${DatabaseConstants.colId} $idType,
        ${DatabaseConstants.colDebtTransId} INTEGER,
        ${DatabaseConstants.colDebtCustomerName} $textType,
        ${DatabaseConstants.colDebtAmount} $numType,
        ${DatabaseConstants.colDebtRemainingAmount} $numType,
        ${DatabaseConstants.colDebtDueDate} $textNull,
        ${DatabaseConstants.colDebtStatus} $textType,
        ${DatabaseConstants.colCreatedAt} $textType,
        ${DatabaseConstants.colUpdatedAt} $textType,
        FOREIGN KEY (${DatabaseConstants.colDebtTransId}) REFERENCES ${DatabaseConstants.tableTransactions} (${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');
    
    // Insert default categories untuk contoh
    await db.execute('''
      INSERT INTO ${DatabaseConstants.tableCategories} (${DatabaseConstants.colCategoryName}, ${DatabaseConstants.colCreatedAt}, ${DatabaseConstants.colUpdatedAt}) 
      VALUES ('Makanan', '${DateTime.now().toIso8601String()}', '${DateTime.now().toIso8601String()}'),
             ('Minuman', '${DateTime.now().toIso8601String()}', '${DateTime.now().toIso8601String()}'),
             ('Lainnya', '${DateTime.now().toIso8601String()}', '${DateTime.now().toIso8601String()}')
    ''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
