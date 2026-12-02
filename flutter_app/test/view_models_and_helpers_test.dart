import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/core/models/account.dart';
import 'package:flutter_app/core/models/category_info.dart';
import 'package:flutter_app/core/models/transaction.dart';
import 'package:flutter_app/core/providers/ui_view_model.dart';
import 'package:flutter_app/core/services/storage_service.dart';
import 'package:flutter_app/core/utils/helpers.dart';
import 'package:flutter_app/features/asset_detail/view_models/asset_detail_view_model.dart';
import 'package:flutter_app/features/categories/view_models/category_view_model.dart';
import 'package:flutter_app/features/drawer/accounts/view_models/account_view_model.dart';
import 'package:flutter_app/features/drawer/dashboard/view_models/dashboard_view_model.dart';
import 'package:flutter_app/features/drawer/recurring/view_models/recurring_view_model.dart';
import 'package:flutter_app/features/home/add_transaction/view_models/transaction_view_model.dart';

class FakeStorageService extends StorageService {
  List<Account>? accounts;
  List<Transaction>? transactions;
  List<CategoryInfo>? categories;
  List<String>? order;
  final Map<String, bool> bools = {};

  @override
  Future<List<Account>?> loadAccounts() async => accounts;

  @override
  Future<void> saveAccounts(List<Account> accounts) async {
    this.accounts = List.of(accounts);
  }

  @override
  Future<List<Transaction>?> loadTransactions() async => transactions;

  @override
  Future<void> saveTransactions(List<Transaction> transactions) async {
    this.transactions = List.of(transactions);
  }

  @override
  Future<List<CategoryInfo>?> loadCategories() async => categories;

  @override
  Future<void> saveCategories(List<CategoryInfo> categories) async {
    this.categories = List.of(categories);
  }

  @override
  Future<List<String>?> loadDashboardItemOrder() async => order;

  @override
  Future<void> saveDashboardItemOrder(List<String> order) async {
    this.order = List.of(order);
  }

  @override
  Future<bool?> loadBool(String key) async => bools[key];

  @override
  Future<void> saveBool(String key, bool value) async {
    bools[key] = value;
  }
}

void main() {
  group('helpers', () {
    test('formatNumber formats positive, zero, and negative numbers', () {
      expect(formatNumber(0), '0');
      expect(formatNumber(1234567), '1,234,567');
      expect(formatNumber(-50000), '-50,000');
    });

    test('formatCompactNumber handles positive and negative values', () {
      expect(formatCompactNumber(500), '500');
      expect(formatCompactNumber(3000), '3천');
      expect(formatCompactNumber(15000), '1만5천');
      expect(formatCompactNumber(20000), '2만');
      expect(formatCompactNumber(-15000), '-1만5천');
      expect(formatCompactNumber(-3000), '-3천');
    });

    test('hexToColor parses hex string with or without #', () {
      expect(hexToColor('#3B82F6'), const Color(0xFF3B82F6));
      expect(hexToColor('EF4444'), const Color(0xFFEF4444));
    });
  });

  group('AccountViewModel', () {
    test('sample accounts include a valid bank and credit card', () async {
      final storage = FakeStorageService();
      final vm = AccountViewModel(storageService: storage);
      await vm.init();

      expect(vm.accounts.length, 2);
      expect(vm.accounts[0].isBank, isTrue);
      expect(vm.accounts[1].isCredit, isTrue);
      expect(vm.accounts[1].linkedBankAccountId, vm.accounts[0].id);
    });

    test('deleteAccount unlinks cards tied to the deleted bank', () async {
      final storage = FakeStorageService();
      final vm = AccountViewModel(storageService: storage);
      await vm.init();

      vm.deleteAccount('acc_1');
      expect(vm.accounts.length, 1);
      expect(vm.accounts.first.linkedBankAccountId, isNull);
    });
  });

  group('TransactionViewModel', () {
    test('sample transactions have unique IDs and valid categories', () async {
      final storage = FakeStorageService();
      final vm = TransactionViewModel(storageService: storage);
      await vm.init();

      expect(vm.transactions.length, 2);
      expect(vm.transactions[0].id, isNot(vm.transactions[1].id));
      expect(vm.transactions[0].category, '식당');
      expect(vm.transactions[1].category, '수입/월급');
      expect(vm.transactions[1].recurringId, isNotNull);
    });

    test('addRecurringTransactions clamps end-of-month dates properly', () {
      final storage = FakeStorageService();
      final vm = TransactionViewModel(storageService: storage);

      vm.addRecurringTransactions(
        type: 'expense',
        amount: 10000,
        startDateStr: '2026-01-31',
        category: '식당',
        accountId: 'acc_1',
        months: 3,
      );

      expect(vm.transactions.length, 3);
      expect(vm.transactions[0].date, '2026-01-31');
      expect(vm.transactions[1].date, '2026-02-28');
      expect(vm.transactions[2].date, '2026-03-31');
      expect(vm.transactions.every((t) => t.isRecurring && t.recurringId != null), isTrue);
    });

    test('deleteTransactionsByAccount removes only matching account txs', () {
      final storage = FakeStorageService();
      final vm = TransactionViewModel(storageService: storage);
      vm.addTransactions([
        Transaction(id: '1', date: '2026-10-01', accountId: 'a1', type: 'expense', amount: 1000, category: '식당'),
        Transaction(id: '2', date: '2026-10-02', accountId: 'a2', type: 'expense', amount: 2000, category: '식당'),
      ]);

      vm.deleteTransactionsByAccount('a1');
      expect(vm.transactions.length, 1);
      expect(vm.transactions.first.id, '2');
    });

    test('transferCategory updates matching transaction categories', () {
      final storage = FakeStorageService();
      final vm = TransactionViewModel(storageService: storage);
      vm.addTransaction(
        Transaction(id: '1', date: '2026-10-01', accountId: 'a1', type: 'expense', amount: 1000, category: '식당'),
      );

      vm.transferCategory('식당', '외식');
      expect(vm.transactions.first.category, '외식');
    });
  });

  group('CategoryViewModel & RecurringViewModel & AssetDetailViewModel', () {
    test('CategoryViewModel CRUD works with FakeStorageService', () async {
      final storage = FakeStorageService();
      final vm = CategoryViewModel(storageService: storage);
      await vm.init();

      final initialCount = vm.categories.length;
      const custom = CategoryInfo(name: '구독', emoji: '📺', color: Colors.blue, type: 'expense');
      vm.addCategory(custom);
      expect(vm.categories.length, initialCount + 1);
      expect(vm.getCategoryInfo('구독').emoji, '📺');

      vm.deleteCategory('구독');
      expect(vm.categories.length, initialCount);
      expect(vm.getCategoryInfo('구독').name, '기타');
    });

    test('RecurringViewModel picks up sample recurring income', () async {
      final storage = FakeStorageService();
      final accVM = AccountViewModel(storageService: storage);
      final txVM = TransactionViewModel(storageService: storage);
      final uiVM = UiViewModel(storageService: storage);
      await accVM.init();
      await txVM.init();

      final recVM = RecurringViewModel(txVM, accVM, uiVM);
      expect(recVM.getRecurringIncomes().length, 1);
      expect(recVM.getTotalRecurringIncome(), 3000000);
      recVM.dispose();
    });

    test('RecurringViewModel uses earliest recurring tx date so current month amount is reflected', () async {
      final storage = FakeStorageService();
      final accVM = AccountViewModel(storageService: storage);
      final txVM = TransactionViewModel(storageService: storage);
      final uiVM = UiViewModel(storageService: storage);
      await accVM.init();

      txVM.addRecurringTransactions(
        type: 'expense',
        amount: 55000,
        startDateStr: '2026-12-03',
        category: '식당',
        accountId: 'acc_1',
        months: 60,
      );

      final dashVM = DashboardViewModel(accVM, txVM, uiVM);
      final recVM = RecurringViewModel(txVM, accVM, uiVM);
      final dash = dashVM.getDashboardSummary(2026, 12);

      final expenses = recVM.getNonCreditRecurringExpenses();
      expect(expenses.length, 1);
      expect(expenses.first.date, '2026-12-03');
      expect(recVM.getTotalRecurringExpense(2026, 12, dash), 55000);
      // 시작월 이전 달(2026-11)은 0원이어야 함
      final prevDash = dashVM.getDashboardSummary(2026, 11);
      expect(recVM.getTotalRecurringExpense(2026, 11, prevDash), 0);

      recVM.dispose();
      dashVM.dispose();
    });

    test('AssetDetailViewModel invalidates cache when transactions change', () async {
      final storage = FakeStorageService();
      final accVM = AccountViewModel(storageService: storage);
      final txVM = TransactionViewModel(storageService: storage);
      final uiVM = UiViewModel(storageService: storage);
      final catVM = CategoryViewModel(storageService: storage);
      await accVM.init();
      await catVM.init();

      final dashVM = DashboardViewModel(accVM, txVM, uiVM);
      final assetVM = AssetDetailViewModel(dashboardVM: dashVM, categoryVM: catVM);

      final before = assetVM.getSelectedData();
      expect(before.income, 0);

      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      txVM.addTransaction(Transaction(
        id: 'tx_inc',
        date: todayStr,
        accountId: 'acc_1',
        type: 'income',
        amount: 500000,
        category: '수입/월급',
      ));

      final after = assetVM.getSelectedData();
      expect(after.income, 500000);

      assetVM.dispose();
      dashVM.dispose();
    });
  });
}

