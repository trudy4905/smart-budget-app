import 'package:flutter/material.dart';
import 'package:flutter_app/core/models/category_info.dart';
import 'package:flutter_app/core/services/storage_service.dart';
import 'package:flutter_app/core/theme/app_colors.dart';

class CategoryViewModel extends ChangeNotifier {
  final StorageService _storageService;
  List<CategoryInfo> categories = [];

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
    notifyListeners();
  }

  CategoryInfo getCategoryInfo(String name) {
    for (final c in categories) {
      if (c.name == name) return c;
    }
    return const CategoryInfo(name: '기타', emoji: '📌', color: AppColors.textHint, type: 'expense');
  }

  void addCategory(CategoryInfo cat) {
    categories.add(cat);
    _storageService.saveCategories(categories);
    notifyListeners();
  }

  void updateCategory(CategoryInfo cat, String oldName) {
    final idx = categories.indexWhere((e) => e.name == oldName);
    if (idx != -1) {
      categories[idx] = cat;
      _storageService.saveCategories(categories);
      notifyListeners();
    }
  }

  void deleteCategory(String name) {
    categories.removeWhere((e) => e.name == name);
    _storageService.saveCategories(categories);
    notifyListeners();
  }

  void resetCategories() {
    categories = [...kExpenseCategories, ...kIncomeCategories];
    _storageService.saveCategories(categories);
    notifyListeners();
  }
}
