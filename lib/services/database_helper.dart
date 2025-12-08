import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/food_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'food_delivery.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Tabla de favoritos
    await db.execute('''
      CREATE TABLE favorites (
        idMeal TEXT PRIMARY KEY,
        strMeal TEXT NOT NULL,
        strCategory TEXT,
        strArea TEXT,
        strInstructions TEXT,
        strMealThumb TEXT NOT NULL,
        strTags TEXT,
        strYoutube TEXT,
        price REAL NOT NULL,
        rating REAL NOT NULL,
        reviewCount INTEGER NOT NULL,
        preparationTime INTEGER NOT NULL,
        isFavorite INTEGER NOT NULL,
        isCustom INTEGER DEFAULT 0
      )
    ''');

    // Tabla del carrito
    await db.execute('''
      CREATE TABLE cart (
        idMeal TEXT PRIMARY KEY,
        strMeal TEXT NOT NULL,
        strCategory TEXT,
        strArea TEXT,
        strInstructions TEXT,
        strMealThumb TEXT NOT NULL,
        strTags TEXT,
        strYoutube TEXT,
        price REAL NOT NULL,
        rating REAL NOT NULL,
        reviewCount INTEGER NOT NULL,
        preparationTime INTEGER NOT NULL,
        cartQuantity INTEGER NOT NULL,
        isCustom INTEGER DEFAULT 0
      )
    ''');

    // Tabla de platillos personalizados
    await db.execute('''
      CREATE TABLE custom_foods (
        idMeal TEXT PRIMARY KEY,
        strMeal TEXT NOT NULL,
        strCategory TEXT,
        strArea TEXT,
        strInstructions TEXT,
        strMealThumb TEXT NOT NULL,
        strTags TEXT,
        strYoutube TEXT,
        price REAL NOT NULL,
        rating REAL NOT NULL,
        reviewCount INTEGER NOT NULL,
        preparationTime INTEGER NOT NULL,
        isCustom INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS custom_foods (
          idMeal TEXT PRIMARY KEY,
          strMeal TEXT NOT NULL,
          strCategory TEXT,
          strArea TEXT,
          strInstructions TEXT,
          strMealThumb TEXT NOT NULL,
          strTags TEXT,
          strYoutube TEXT,
          price REAL NOT NULL,
          rating REAL NOT NULL,
          reviewCount INTEGER NOT NULL,
          preparationTime INTEGER NOT NULL,
          isCustom INTEGER DEFAULT 1,
          createdAt TEXT NOT NULL
        )
      ''');
    }
  }

  // ============================================
  // CRUD PLATILLOS PERSONALIZADOS
  // ============================================

  Future<int> createCustomFood(FoodItem food) async {
    final db = await database;
    final foodData = {
      'idMeal': food.idMeal,
      'strMeal': food.strMeal,
      'strCategory': food.strCategory,
      'strArea': food.strArea,
      'strInstructions': food.strInstructions,
      'strMealThumb': food.strMealThumb,
      'strTags': food.strTags,
      'strYoutube': food.strYoutube,
      'price': food.price,
      'rating': food.rating,
      'reviewCount': food.reviewCount,
      'preparationTime': food.preparationTime,
      'isCustom': 1,
      'createdAt': DateTime.now().toIso8601String(),
    };
    
    return await db.insert(
      'custom_foods',
      foodData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FoodItem>> getAllCustomFoods() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'custom_foods',
      orderBy: 'createdAt DESC',
    );
    
    return List.generate(maps.length, (i) {
      return FoodItem.fromDatabase(maps[i]);
    });
  }

  Future<FoodItem?> getCustomFood(String idMeal) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'custom_foods',
      where: 'idMeal = ?',
      whereArgs: [idMeal],
    );
    
    if (maps.isNotEmpty) {
      return FoodItem.fromDatabase(maps[0]);
    }
    return null;
  }

  Future<int> updateCustomFood(FoodItem food) async {
    final db = await database;
    final foodData = {
      'idMeal': food.idMeal,
      'strMeal': food.strMeal,
      'strCategory': food.strCategory,
      'strArea': food.strArea,
      'strInstructions': food.strInstructions,
      'strMealThumb': food.strMealThumb,
      'strTags': food.strTags,
      'strYoutube': food.strYoutube,
      'price': food.price,
      'rating': food.rating,
      'reviewCount': food.reviewCount,
      'preparationTime': food.preparationTime,
      'isCustom': 1,
    };
    
    return await db.update(
      'custom_foods',
      foodData,
      where: 'idMeal = ?',
      whereArgs: [food.idMeal],
    );
  }

  Future<int> deleteCustomFood(String idMeal) async {
    final db = await database;
    return await db.delete(
      'custom_foods',
      where: 'idMeal = ?',
      whereArgs: [idMeal],
    );
  }

  // ============================================
  // CRUD FAVORITOS
  // ============================================

  Future<int> addToFavorites(FoodItem food) async {
    final db = await database;
    final foodData = {
      'idMeal': food.idMeal,
      'strMeal': food.strMeal,
      'strCategory': food.strCategory,
      'strArea': food.strArea,
      'strInstructions': food.strInstructions,
      'strMealThumb': food.strMealThumb,
      'strTags': food.strTags,
      'strYoutube': food.strYoutube,
      'price': food.price,
      'rating': food.rating,
      'reviewCount': food.reviewCount,
      'preparationTime': food.preparationTime,
      'isFavorite': 1,
      'isCustom': food.isCustom ? 1 : 0,
    };
    
    return await db.insert(
      'favorites',
      foodData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FoodItem>> getFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('favorites');
    
    return List.generate(maps.length, (i) {
      return FoodItem.fromDatabase(maps[i]);
    });
  }

  Future<int> removeFromFavorites(String idMeal) async {
    final db = await database;
    return await db.delete(
      'favorites',
      where: 'idMeal = ?',
      whereArgs: [idMeal],
    );
  }

  Future<bool> isFavorite(String idMeal) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      where: 'idMeal = ?',
      whereArgs: [idMeal],
    );
    return maps.isNotEmpty;
  }

  // ============================================
  // CRUD CARRITO
  // ============================================

  Future<int> addToCart(FoodItem food, int quantity) async {
    final db = await database;
    
    final existing = await db.query(
      'cart',
      where: 'idMeal = ?',
      whereArgs: [food.idMeal],
    );

    if (existing.isNotEmpty) {
      final currentQuantity = existing[0]['cartQuantity'] as int;
      return await db.update(
        'cart',
        {'cartQuantity': currentQuantity + quantity},
        where: 'idMeal = ?',
        whereArgs: [food.idMeal],
      );
    } else {
      final foodData = {
        'idMeal': food.idMeal,
        'strMeal': food.strMeal,
        'strCategory': food.strCategory,
        'strArea': food.strArea,
        'strInstructions': food.strInstructions,
        'strMealThumb': food.strMealThumb,
        'strTags': food.strTags,
        'strYoutube': food.strYoutube,
        'price': food.price,
        'rating': food.rating,
        'reviewCount': food.reviewCount,
        'preparationTime': food.preparationTime,
        'cartQuantity': quantity,
        'isCustom': food.isCustom ? 1 : 0,
      };
      
      return await db.insert(
        'cart',
        foodData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<FoodItem>> getCartItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('cart');
    
    return List.generate(maps.length, (i) {
      return FoodItem.fromDatabase(maps[i]);
    });
  }

  Future<int> updateCartQuantity(String idMeal, int quantity) async {
    final db = await database;
    
    if (quantity <= 0) {
      return await removeFromCart(idMeal);
    }
    
    return await db.update(
      'cart',
      {'cartQuantity': quantity},
      where: 'idMeal = ?',
      whereArgs: [idMeal],
    );
  }

  Future<int> removeFromCart(String idMeal) async {
    final db = await database;
    return await db.delete(
      'cart',
      where: 'idMeal = ?',
      whereArgs: [idMeal],
    );
  }

  Future<int> clearCart() async {
    final db = await database;
    return await db.delete('cart');
  }

  Future<double> getCartTotal() async {
    final cartItems = await getCartItems();
    double total = 0.0;
    
    for (var item in cartItems) {
      total += item.price * item.cartQuantity;
    }
    
    return total;
  }

  Future<int> getCartItemCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT SUM(cartQuantity) as total FROM cart');
    return result[0]['total'] as int? ?? 0;
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}