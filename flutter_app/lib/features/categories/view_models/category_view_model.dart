import 'package:flutter/material.dart';
import 'package:flutter_app/core/models/category_info.dart';
import 'package:flutter_app/core/services/storage_service.dart';
import 'package:flutter_app/core/theme/app_colors.dart';

class CategoryViewModel extends ChangeNotifier {
  static const CategoryInfo _fallbackCategory = CategoryInfo(
    name: '기타',
    emoji: '📌',
    color: AppColors.textHint,
    type: 'expense',
  );

  final StorageService _storageService;
  List<CategoryInfo> categories = [];
  Map<String, CategoryInfo>? _categoryMap;

  CategoryViewModel({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  Future<void> init() async {
    final loaded = await _storageService.loadCategories();
    if (loaded != null) {
      categories = loaded;
    } else {
      categories = [...kExpenseCategories, ...kIncomeCategories];
      await _storageService.saveCategories(categories);
    }
    _categoryMap = null;
    notifyListeners();
  }

  CategoryInfo getCategoryInfo(String name) {
    final map = _categoryMap ??= {for (final c in categories) c.name: c};
    return map[name] ?? _fallbackCategory;
  }

  void addCategory(CategoryInfo cat) {
    categories.add(cat);
    _categoryMap = null;
    _storageService.saveCategories(categories);
    notifyListeners();
  }

  void updateCategory(CategoryInfo cat, String oldName) {
    final idx = categories.indexWhere((e) => e.name == oldName);
    if (idx != -1) {
      categories[idx] = cat;
      _categoryMap = null;
      _storageService.saveCategories(categories);
      notifyListeners();
    }
  }

  void deleteCategory(String name) {
    categories.removeWhere((e) => e.name == name);
    _categoryMap = null;
    _storageService.saveCategories(categories);
    notifyListeners();
  }

  void resetCategories() {
    categories = [...kExpenseCategories, ...kIncomeCategories];
    _categoryMap = null;
    _storageService.saveCategories(categories);
    notifyListeners();
  }
}
