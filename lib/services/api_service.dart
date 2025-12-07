import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // GET: Obtener todas las categorías
  Future<List<Category>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories.php'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List categories = data['categories'] ?? [];
        return categories.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  // GET: Obtener comidas por categoría
  Future<List<FoodItem>> getFoodsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/filter.php?c=$category')
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List meals = data['meals'] ?? [];
        
        // Obtener detalles completos de cada comida
        List<FoodItem> detailedMeals = [];
        for (var meal in meals.take(10)) {
          final detailMeal = await getFoodDetail(meal['idMeal']);
          if (detailMeal != null) {
            detailedMeals.add(detailMeal);
          }
        }
        return detailedMeals;
      } else {
        throw Exception('Failed to load foods');
      }
    } catch (e) {
      throw Exception('Error fetching foods: $e');
    }
  }

  // GET: Obtener detalle de una comida
  Future<FoodItem?> getFoodDetail(String mealId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/lookup.php?i=$mealId')
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List meals = data['meals'] ?? [];
        
        if (meals.isNotEmpty) {
          return FoodItem.fromJson(meals[0]);
        }
        return null;
      } else {
        throw Exception('Failed to load food detail');
      }
    } catch (e) {
      throw Exception('Error fetching food detail: $e');
    }
  }

  // GET: Buscar comidas
  Future<List<FoodItem>> searchFoods(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search.php?s=$query')
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List meals = data['meals'] ?? [];
        return meals.map((json) => FoodItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search foods');
      }
    } catch (e) {
      throw Exception('Error searching foods: $e');
    }
  }

  // GET: Obtener comida aleatoria
  Future<FoodItem?> getRandomFood() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/random.php'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List meals = data['meals'] ?? [];
        
        if (meals.isNotEmpty) {
          return FoodItem.fromJson(meals[0]);
        }
        return null;
      } else {
        throw Exception('Failed to load random food');
      }
    } catch (e) {
      throw Exception('Error fetching random food: $e');
    }
  }

  // GET: Obtener comidas por área
  Future<List<FoodItem>> getFoodsByArea(String area) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/filter.php?a=$area')
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List meals = data['meals'] ?? [];
        
        List<FoodItem> detailedMeals = [];
        for (var meal in meals.take(8)) {
          final detailMeal = await getFoodDetail(meal['idMeal']);
          if (detailMeal != null) {
            detailedMeals.add(detailMeal);
          }
        }
        return detailedMeals;
      } else {
        throw Exception('Failed to load foods by area');
      }
    } catch (e) {
      throw Exception('Error fetching foods by area: $e');
    }
  }
}