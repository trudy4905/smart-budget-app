import 'package:flutter/material.dart';
import 'package:flutter_app/core/models/transaction.dart';
import 'package:flutter_app/core/services/storage_service.dart';


class TransactionViewModel extends ChangeNotifier {
  final StorageService _storageService;
  List<Transaction> transactions = [];

  TransactionViewModel({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  Future<void> init() async {
    final loaded = await _storageService.loadTransactions();
    if (loaded != null) {
      transactions = loaded;
    } else {
      transactions = _sampleTransactions();
      await _saveTransactions();
    }
    notifyListeners();
  }

  Future<void> _saveTransactions() async {
    await _storageService.saveTransactions(transactions);
  }

  void addTransaction(Transaction tx) {
    transactions.add(tx);
    _saveTransactions();
    notifyListeners();
  }

  void addTransactions(List<Transaction> txs) {
    transactions.addAll(txs);
    _saveTransactions();
    notifyListeners();
  }

  /// 반복 거래([months]개월치)를 생성해 일괄 추가합니다.
  void addRecurringTransactions({
    required String type,
    required int amount,
    required String startDateStr,
    required String category,
    required String accountId,
    String memo = '',
    String payment = '자동',
    int months = 60,
  }) {
    final parts = startDateStr.split('-');
    if (parts.length < 3) return;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return;

    final baseId = 'tx_${DateTime.now().millisecondsSinceEpoch}';
    final txs = <Transaction>[];
    for (int i = 0; i < months; i++) {
      int curM = m + i;
      final curY = y + ((curM - 1) ~/ 12);
      curM = ((curM - 1) % 12) + 1;

      final lastDay = DateTime(curY, curM + 1, 0).day;
      final curD = d > lastDay ? lastDay : d;
      final loopDateStr =
          '$curY-${curM.toString().padLeft(2, '0')}-${curD.toString().padLeft(2, '0')}';

      txs.add(Transaction(
        id: '${baseId}_$i',
        date: loopDateStr,
        accountId: accountId,
        type: type,
        amount: amount,
        category: category,
        memo: memo,
        payment: payment,
        isRecurring: true,
        recurringId: baseId,
      ));
    }
    addTransactions(txs);
  }

  void deleteTransaction(String txId) {
    transactions.removeWhere((t) => t.id == txId);
    _saveTransactions();
    notifyListeners();
  }

  void deleteRecurringTransactions(String recurringId) {
    transactions.removeWhere((t) => t.recurringId == recurringId);
    _saveTransactions();
    notifyListeners();
  }

  void deleteTransactionsByAccount(String accountId) {
    transactions.removeWhere((t) => t.accountId == accountId);
    _saveTransactions();
    notifyListeners();
  }

  void transferCategory(String oldName, String newName) {
    for (var t in transactions) {
      if (t.category == oldName) {
        t.category = newName;
      }
    }
    _saveTransactions();
    notifyListeners();
  }

  void clearTransactions() {
    transactions = [];
    _saveTransactions();
    notifyListeners();
  }

  List<Transaction> _sampleTransactions() {
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    return [
      Transaction(
        id: 'tx_sample_1',
        type: 'expense',
        amount: 8000,
        category: '식당',
        date: today,
        accountId: 'acc_1',
        memo: '점심식사',
      ),
      Transaction(
        id: 'tx_sample_2',
        type: 'income',
        amount: 3000000,
        category: '수입/월급',
        date: '${now.year}-${now.month.toString().padLeft(2, '0')}-25',
        accountId: 'acc_1',
        isRecurring: true,
        recurringId: 'rec_sample_salary',
      ),
    ];
  }
}

