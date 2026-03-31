import '../../../../core/constants/database_constants.dart';
import '../../../../core/database/database_helper.dart';
import '../models/debt_model.dart';

class DebtRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertDebt(DebtModel debt) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableDebts, debt.toMap());
  }

  Future<int> updateDebt(DebtModel debt) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableDebts,
      debt.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [debt.id],
    );
  }

  // Melakukan pembayaran cicilan (Installment)
  Future<void> payInstallment(int debtId, double paymentAmount) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseConstants.tableDebts,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [debtId],
    );

    if (maps.isNotEmpty) {
      final debt = DebtModel.fromMap(maps.first);
      final newRemaining = debt.remainingAmount - paymentAmount;
      final newStatus = newRemaining <= 0 ? 'paid' : 'pending';

      final updatedDebt = debt.copyWith(
        remainingAmount: newRemaining < 0 ? 0 : newRemaining,
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      await updateDebt(updatedDebt);
    }
  }

  Future<int> deleteDebt(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableDebts,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<DebtModel>> getAllDebts() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableDebts,
      orderBy: '${DatabaseConstants.colCreatedAt} DESC',
    );

    return List.generate(maps.length, (i) {
      return DebtModel.fromMap(maps[i]);
    });
  }
}
