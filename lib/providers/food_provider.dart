import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/food_item.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class FoodProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  List<Category> _categories = [];
  List<FoodItem> _foods = [];
  List<FoodItem> _favorites = [];
  List<FoodItem> _cartItems = [];
  List<FoodItem> _searchResults = [];
  List<FoodItem> _customFoods = [];
  
  String _selectedCategory = 'Chicken';
  bool _isLoading = false;
  String _errorMessage = '';
  int _cartItemCount = 0;
  double _cartTotal = 0.0;

  // Getters
  List<Category> get categories => _categories;
  List<FoodItem> get foods => _foods;
  List<FoodItem> get favorites => _favorites;
  List<FoodItem> get cartItems => _cartItems;
  List<FoodItem> get searchResults => _searchResults;
  List<FoodItem> get customFoods => _customFoods;

  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  int get cartItemCount => _cartItemCount;
  double get cartTotal => _cartTotal;

  Future<void> initialize() async {
    await loadCategories();
    await loadFoods(_selectedCategory);
    await loadFavorites();
    await loadCart();
    await loadCustomFoods();
  }

  Future<void> loadCategories() async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _categories = await _apiService.getCategories();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFoods(String category) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      _selectedCategory = category;
      notifyListeners();

      _foods = await _apiService.getFoodsByCategory(category);
      
      for (var food in _foods) {
        food.isFavorite = await _dbHelper.isFavorite(food.idMeal);
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchFoods(String query) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      if (query.isEmpty) {
        _searchResults = [];
      } else {
        final apiResults = await _apiService.searchFoods(query);
        final customResults = _customFoods.where((food) => 
            food.strMeal.toLowerCase().contains(query.toLowerCase()) || 
            (food.strCategory?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList();
        
        _searchResults = [...apiResults, ...customResults];
        
        for (var food in _searchResults) {
          food.isFavorite = await _dbHelper.isFavorite(food.idMeal);
        }
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // CRUD FAVORITOS
  Future<void> loadFavorites() async {
    try {
      _favorites = await _dbHelper.getFavorites();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(FoodItem food) async {
    try {
      if (food.isFavorite) {
        await _dbHelper.removeFromFavorites(food.idMeal);
        food.isFavorite = false;
        _favorites.removeWhere((item) => item.idMeal == food.idMeal);
      } else {
        await _dbHelper.addToFavorites(food);
        food.isFavorite = true;
        _favorites.add(food.copyWith(isFavorite: true));
      }
      notifyListeners();
      
      final index = _foods.indexWhere((item) => item.idMeal == food.idMeal);
      if (index != -1) {
        _foods[index].isFavorite = food.isFavorite;
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // CRUD CARRITO
  Future<void> loadCart() async {
    try {
      _cartItems = await _dbHelper.getCartItems();
      _cartItemCount = await _dbHelper.getCartItemCount();
      _cartTotal = await _dbHelper.getCartTotal();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> addToCart(FoodItem food, int quantity) async {
    try {
      await _dbHelper.addToCart(food, quantity);
      await loadCart();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateCartQuantity(String idMeal, int quantity) async {
    try {
      await _dbHelper.updateCartQuantity(idMeal, quantity);
      await loadCart();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> removeFromCart(String idMeal) async {
    try {
      await _dbHelper.removeFromCart(idMeal);
      await loadCart();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    try {
      await _dbHelper.clearCart();
      await loadCart();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> incrementQuantity(String idMeal) async {
    final item = _cartItems.firstWhere((item) => item.idMeal == idMeal);
    await updateCartQuantity(idMeal, item.cartQuantity + 1);
  }

  Future<void> decrementQuantity(String idMeal) async {
    final item = _cartItems.firstWhere((item) => item.idMeal == idMeal);
    if (item.cartQuantity > 1) {
      await updateCartQuantity(idMeal, item.cartQuantity - 1);
    } else {
      await removeFromCart(idMeal);
    }
  }

  // CRUD PLATILLOS PERSONALIZADOS
  Future<void> loadCustomFoods() async {
    try {
      _isLoading = true;
      notifyListeners();
      _customFoods = await _dbHelper.getAllCustomFoods();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> addCustomFood(FoodItem food) async {
    try {
      final uniqueId = 'custom-${_uuid.v4()}';
      final newFood = food.copyWith(
        idMeal: uniqueId,
        isCustom: true,
      );
      
      await _dbHelper.createCustomFood(newFood);
      await loadCustomFoods();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> editCustomFood(FoodItem food) async {
    try {
      await _dbHelper.updateCustomFood(food);
      await loadCustomFoods();
      await loadFavorites();
      await loadCart();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeCustomFood(String idMeal) async {
    try {
      await _dbHelper.deleteCustomFood(idMeal);
      await loadCustomFoods();
      await _dbHelper.removeFromFavorites(idMeal);
      await _dbHelper.removeFromCart(idMeal);
      await loadFavorites();
      await loadCart();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}