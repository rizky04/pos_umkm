import '../../../../core/database/database_helper.dart';
import '../../../../core/constants/database_constants.dart';
import '../models/transaction_model.dart';
import '../models/transaction_item_model.dart';

class TransactionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    
    // Gunakan fungsi transaction dari sqflite agar aman jika terjadi error (rollback)
    return await db.transaction((txn) async {
      // 1. Insert Header Transaksi
      int transId = await txn.insert(
        DatabaseConstants.tableTransactions,
        transaction.toMap(),
      );

      // 2. Insert Items & Potong Stok
      if (transaction.items != null && transaction.items!.isNotEmpty) {
        for (var item in transaction.items!) {
          // Insert Item
          await txn.insert(
            DatabaseConstants.tableTransactionItems,
            item.toMap(transId),
          );

          // Potong Stok
          if (item.product != null && item.product!.id != null) {
            await txn.rawUpdate(
              'UPDATE ${DatabaseConstants.tableProducts} SET ${DatabaseConstants.colProductStock} = ${DatabaseConstants.colProductStock} - ? WHERE ${DatabaseConstants.colId} = ?',
              [item.quantity, item.product!.id],
            );
          }
        }
      }

      return transId;
    });
  }

  Future<List<TransactionModel>> getAllTransactions({DateTime? filterDate}) async {
    final db = await _dbHelper.database;
    
    String? whereString;
    List<dynamic>? whereArgs;

    if (filterDate != null) {
      final startOfDay = DateTime(filterDate.year, filterDate.month, filterDate.day).toIso8601String();
      final endOfDay = DateTime(filterDate.year, filterDate.month, filterDate.day, 23, 59, 59).toIso8601String();
      whereString = '${DatabaseConstants.colCreatedAt} >= ? AND ${DatabaseConstants.colCreatedAt} <= ?';
      whereArgs = [startOfDay, endOfDay];
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTransactions,
      where: whereString,
      whereArgs: whereArgs,
      orderBy: '${DatabaseConstants.colCreatedAt} DESC',
    );

    return List.generate(maps.length, (i) {
      return TransactionModel.fromMap(maps[i]);
    });
  }

  Future<List<TransactionItemModel>> getTransactionItems(int transId) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT ti.*, p.${DatabaseConstants.colProductName} as productName 
      FROM ${DatabaseConstants.tableTransactionItems} ti
      LEFT JOIN ${DatabaseConstants.tableProducts} p ON ti.${DatabaseConstants.colTransItemProductId} = p.${DatabaseConstants.colId}
      WHERE ti.${DatabaseConstants.colTransItemTransId} = ?
    ''', [transId]);

    return List.generate(maps.length, (i) {
      return TransactionItemModel.fromMap(maps[i]);
    });
  }
}
