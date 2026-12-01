import 'package:pix_facil/data/datasource/app_database.dart';
import 'package:pix_facil/data/model/transaction_item_model.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';
import 'package:sqflite/sqflite.dart';

/// Resumo financeiro agregado das cobranças (sempre em centavos inteiros).
class TransactionSummary {
  const TransactionSummary({
    this.totalCount = 0,
    this.pendingCount = 0,
    this.pendingCents = 0,
    this.paidCount = 0,
    this.paidCents = 0,
    this.cancelledCount = 0,
    this.todayPaidCents = 0,
  });

  final int totalCount;
  final int pendingCount;
  final int pendingCents;
  final int paidCount;
  final int paidCents;
  final int cancelledCount;
  final int todayPaidCents;
}

/// Repositório local do histórico de cobranças Pix e seus itens (RF14–RF20).
class TransactionRepository {
  TransactionRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  /// Salva atomicamente a cobrança e seus itens históricos.
  Future<TransactionModel> create(TransactionModel transaction) async {
    final Database db = await _appDatabase.database;
    await db.transaction((Transaction txn) async {
      await txn.insert(
        AppDatabase.tableTransactions,
        transaction.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (final TransactionItemModel item in transaction.items) {
        await txn.insert(
          AppDatabase.tableTransactionItems,
          item.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
    return transaction;
  }

  Future<List<TransactionModel>> getAll({
    TransactionStatus? status,
    int? limit,
  }) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> txRows = await db.query(
      AppDatabase.tableTransactions,
      where: status != null ? 'status = ?' : null,
      whereArgs: status != null ? <Object>[status.code] : null,
      orderBy: 'created_at DESC',
      limit: limit,
    );

    if (txRows.isEmpty) return <TransactionModel>[];

    final List<String> ids =
        txRows.map((Map<String, dynamic> r) => r['id'].toString()).toList();
    final String placeholders = List<String>.filled(ids.length, '?').join(',');
    final List<Map<String, dynamic>> itemRows = await db.query(
      AppDatabase.tableTransactionItems,
      where: 'transaction_id IN ($placeholders)',
      whereArgs: ids,
    );

    final Map<String, List<TransactionItemModel>> itemsByTx =
        <String, List<TransactionItemModel>>{};
    for (final Map<String, dynamic> row in itemRows) {
      final TransactionItemModel item = TransactionItemModel.fromJson(row);
      itemsByTx
          .putIfAbsent(item.transactionId, () => <TransactionItemModel>[])
          .add(item);
    }

    return txRows.map((Map<String, dynamic> row) {
      final String id = row['id'].toString();
      return TransactionModel.fromJson(
        row,
        items: itemsByTx[id] ?? const <TransactionItemModel>[],
      );
    }).toList();
  }

  Future<TransactionModel?> getById(String id) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> txRows = await db.query(
      AppDatabase.tableTransactions,
      where: 'id = ?',
      whereArgs: <Object>[id],
      limit: 1,
    );
    if (txRows.isEmpty) return null;

    final List<Map<String, dynamic>> itemRows = await db.query(
      AppDatabase.tableTransactionItems,
      where: 'transaction_id = ?',
      whereArgs: <Object>[id],
    );
    final List<TransactionItemModel> items =
        itemRows.map(TransactionItemModel.fromJson).toList();

    return TransactionModel.fromJson(txRows.first, items: items);
  }

  /// Marca a cobrança como paga manualmente (RF15 / RF19).
  Future<TransactionModel?> markAsPaid(String id) async {
    final Database db = await _appDatabase.database;
    final DateTime now = DateTime.now();
    await db.update(
      AppDatabase.tableTransactions,
      <String, Object?>{
        'status': TransactionStatus.paid.code,
        'paid_at': now.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
    return getById(id);
  }

  /// Reabre a cobrança para status pendente manualmente.
  Future<TransactionModel?> markAsPending(String id) async {
    final Database db = await _appDatabase.database;
    await db.update(
      AppDatabase.tableTransactions,
      <String, Object?>{
        'status': TransactionStatus.pending.code,
        'paid_at': null,
      },
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
    return getById(id);
  }

  /// Cancela a cobrança (RF16 / RF20).
  Future<TransactionModel?> cancel(String id) async {
    final Database db = await _appDatabase.database;
    await db.update(
      AppDatabase.tableTransactions,
      <String, Object?>{
        'status': TransactionStatus.cancelled.code,
        'paid_at': null,
      },
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
    return getById(id);
  }

  /// Exclui definitivamente uma cobrança somente se ela estiver cancelada.
  Future<bool> deleteCancelled(String id) async {
    final Database db = await _appDatabase.database;
    final int deleted = await db.delete(
      AppDatabase.tableTransactions,
      where: 'id = ? AND status = ?',
      whereArgs: <Object>[id, TransactionStatus.cancelled.code],
    );
    return deleted > 0;
  }

  Future<TransactionSummary> getSummary() async {
    final List<TransactionModel> all = await getAll();
    final DateTime now = DateTime.now();

    int pendingCount = 0;
    int pendingCents = 0;
    int paidCount = 0;
    int paidCents = 0;
    int cancelledCount = 0;
    int todayPaidCents = 0;

    for (final TransactionModel tx in all) {
      switch (tx.status) {
        case TransactionStatus.pending:
          pendingCount++;
          pendingCents += tx.totalCents;
        case TransactionStatus.paid:
          paidCount++;
          paidCents += tx.totalCents;
          final DateTime refDate = (tx.paidAt ?? tx.createdAt).toLocal();
          if (refDate.year == now.year &&
              refDate.month == now.month &&
              refDate.day == now.day) {
            todayPaidCents += tx.totalCents;
          }
        case TransactionStatus.cancelled:
          cancelledCount++;
      }
    }

    return TransactionSummary(
      totalCount: all.length,
      pendingCount: pendingCount,
      pendingCents: pendingCents,
      paidCount: paidCount,
      paidCents: paidCents,
      cancelledCount: cancelledCount,
      todayPaidCents: todayPaidCents,
    );
  }
}
