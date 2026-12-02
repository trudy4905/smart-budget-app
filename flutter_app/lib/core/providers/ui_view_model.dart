import 'package:flutter/material.dart';
import 'package:flutter_app/core/services/storage_service.dart';

class UiViewModel extends ChangeNotifier {
  final StorageService _storageService;

  UiViewModel({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  DateTime currentDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  String selectedDateStr = _formatDate(DateTime.now());
  List<String> selectedAccountIds = ['all'];
  String drawerFilter = 'all'; 
  DateTime assetReferenceDate = DateTime.now();

  bool isAccountsExpanded = true;
  bool isRecurringIncomeExpanded = false;
  bool isRecurringExpenseExpanded = false;
  bool isAssetVisible = true;

  List<String> dashboardItemOrder = [
    'income',
    'expense',
    'upcoming_income',
    'upcoming_expense',
    'expected_asset',
    'recurring_expense',
    'recurring_income'
  ];

  static String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get currentMonthStr => '${currentDate.year}년 ${currentDate.month}월';

  Future<void> init() async {
    final orderStr = await _storageService.loadDashboardItemOrder();
    if (orderStr != null) {
      dashboardItemOrder = orderStr;
    }
    isAccountsExpanded = await _storageService.loadBool('isAccountsExpanded') ?? true;
    isRecurringIncomeExpanded = await _storageService.loadBool('isRecurringIncomeExpanded_v2') ?? false;
    isRecurringExpenseExpanded = await _storageService.loadBool('isRecurringExpenseExpanded_v2') ?? false;
    isAssetVisible = await _storageService.loadBool('isAssetVisible') ?? true;
    notifyListeners();
  }

  void setCurrentDate(DateTime d) {
    final next = DateTime(d.year, d.month, 1);
    if (currentDate == next) return;
    currentDate = next;
    notifyListeners();
  }

  void setSelectedDate(String dateStr) {
    if (selectedDateStr == dateStr) return;
    selectedDateStr = dateStr;
    notifyListeners();
  }

  /// 월 변경과 선택 날짜 변경을 단일 알림으로 묶어 중복 리빌드를 방지합니다.
  void setCurrentAndSelectedDate(DateTime monthDate, String dateStr) {
    final nextMonth = DateTime(monthDate.year, monthDate.month, 1);
    if (currentDate == nextMonth && selectedDateStr == dateStr) return;
    currentDate = nextMonth;
    selectedDateStr = dateStr;
    notifyListeners();
  }

  void setSelectedAccountIds(List<String> ids) {
    selectedAccountIds = ids;
    notifyListeners();
  }

  void setDrawerFilter(String f) {
    drawerFilter = f;
    notifyListeners();
  }

  void toggleAccountsExpanded() {
    isAccountsExpanded = !isAccountsExpanded;
    notifyListeners();
    _storageService.saveBool('isAccountsExpanded', isAccountsExpanded);
  }

  void toggleRecurringIncomeExpanded() {
    isRecurringIncomeExpanded = !isRecurringIncomeExpanded;
    notifyListeners();
    _storageService.saveBool('isRecurringIncomeExpanded_v2', isRecurringIncomeExpanded);
  }

  void toggleRecurringExpenseExpanded() {
    isRecurringExpenseExpanded = !isRecurringExpenseExpanded;
    notifyListeners();
    _storageService.saveBool('isRecurringExpenseExpanded_v2', isRecurringExpenseExpanded);
  }

  void toggleAssetVisible() {
    isAssetVisible = !isAssetVisible;
    notifyListeners();
    _storageService.saveBool('isAssetVisible', isAssetVisible);
  }

  void setAssetReferenceDate(DateTime date) {
    assetReferenceDate = date;
    notifyListeners();
  }

  Future<void> reorderDashboardItems(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = dashboardItemOrder.removeAt(oldIndex);
    dashboardItemOrder.insert(newIndex, item);
    notifyListeners();
    
    await _storageService.saveDashboardItemOrder(dashboardItemOrder);
  }

  void resetUiState() {
    final now = DateTime.now();
    currentDate = DateTime(now.year, now.month, 1);
    selectedDateStr = _formatDate(now);
    selectedAccountIds = ['all'];
    drawerFilter = 'all';
    assetReferenceDate = now;
    isAccountsExpanded = true;
    isRecurringIncomeExpanded = false;
    isRecurringExpenseExpanded = false;
    isAssetVisible = true;
    dashboardItemOrder = [
      'income',
      'expense',
      'upcoming_income',
      'upcoming_expense',
      'expected_asset',
      'recurring_expense',
      'recurring_income',
    ];
    notifyListeners();
    _storageService.saveDashboardItemOrder(dashboardItemOrder);
    _storageService.saveBool('isAccountsExpanded', true);
    _storageService.saveBool('isRecurringIncomeExpanded_v2', false);
    _storageService.saveBool('isRecurringExpenseExpanded_v2', false);
    _storageService.saveBool('isAssetVisible', true);
  }
}

