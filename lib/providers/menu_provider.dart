import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';
import '../services/firestore_service.dart';

class MenuProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<Category> _categories = [];
  List<MenuItem> _menuItems = [];
  List<MenuItem> _featuredItems = [];
  List<MenuItem> _popularItems = [];
  List<MenuItem> _searchResults = [];
  
  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;
  String? _selectedCategoryId;
  String _searchQuery = '';

  // Getters
  List<Category> get categories => _categories;
  List<MenuItem> get menuItems => _menuItems;
  List<MenuItem> get featuredItems => _featuredItems;
  List<MenuItem> get popularItems => _popularItems;
  List<MenuItem> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;

  List<MenuItem> get filteredItems {
    if (_selectedCategoryId == null) {
      return _menuItems;
    }
    return _menuItems
        .where((item) => item.categoryId == _selectedCategoryId)
        .toList();
  }

  // Load all initial data
  Future<void> loadInitialData() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await Future.wait([
        loadCategories(),
        loadMenuItems(),
        loadFeaturedItems(),
        loadPopularItems(),
      ]);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load menu data';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load categories
  Future<void> loadCategories() async {
    try {
      _categories = await _firestoreService.getCategories();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load categories';
      notifyListeners();
    }
  }

  // Load menu items
  Future<void> loadMenuItems({String? categoryId}) async {
    try {
      _menuItems = await _firestoreService.getMenuItems(categoryId: categoryId);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load menu items';
      notifyListeners();
    }
  }

  // Load featured items
  Future<void> loadFeaturedItems() async {
    try {
      _featuredItems = await _firestoreService.getFeaturedItems();
      notifyListeners();
    } catch (e) {
      // Silent fail for featured items
    }
  }

  // Load popular items
  Future<void> loadPopularItems() async {
    try {
      _popularItems = await _firestoreService.getPopularItems();
      notifyListeners();
    } catch (e) {
      // Silent fail for popular items
    }
  }

  // Select category
  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  // Search items
  Future<void> searchItems(String query) async {
    _searchQuery = query;
    
    if (query.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    try {
      _isSearching = true;
      notifyListeners();

      _searchResults = await _firestoreService.searchMenuItems(query);
      
      _isSearching = false;
      notifyListeners();
    } catch (e) {
      _isSearching = false;
      _searchResults = [];
      notifyListeners();
    }
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _isSearching = false;
    notifyListeners();
  }

  // Get item by ID
  Future<MenuItem?> getItemById(String itemId) async {
    // First check local cache
    final cachedItem = _menuItems.where((i) => i.id == itemId).firstOrNull;
    if (cachedItem != null) return cachedItem;

    // Fetch from Firestore
    return await _firestoreService.getMenuItem(itemId);
  }

  // Filter by dietary preference
  List<MenuItem> getVegetarianItems() {
    return filteredItems.where((item) => item.isVegetarian).toList();
  }

  List<MenuItem> getNonVegetarianItems() {
    return filteredItems.where((item) => !item.isVegetarian).toList();
  }

  List<MenuItem> getVeganItems() {
    return filteredItems.where((item) => item.isVegan).toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
