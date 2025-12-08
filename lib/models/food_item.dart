class FoodItem {
  final String idMeal;
  final String strMeal;
  final String? strCategory;
  final String? strArea;
  final String? strInstructions;
  final String strMealThumb;
  final String? strTags;
  final String? strYoutube;
  double price;
  double rating;
  int reviewCount;
  int preparationTime;
  bool isFavorite;
  int cartQuantity;
  bool isCustom;

  FoodItem({
    required this.idMeal,
    required this.strMeal,
    this.strCategory,
    this.strArea,
    this.strInstructions,
    required this.strMealThumb,
    this.strTags,
    this.strYoutube,
    this.price = 0.0,
    this.rating = 4.5,
    this.reviewCount = 0,
    this.preparationTime = 30,
    this.isFavorite = false,
    this.cartQuantity = 0,
    this.isCustom = false,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? 'Desconocido',
      strCategory: json['strCategory'],
      strArea: json['strArea'],
      strInstructions: json['strInstructions'],
      strMealThumb: json['strMealThumb'] ?? '',
      strTags: json['strTags'],
      strYoutube: json['strYoutube'],
      price: _generatePrice(json['strMeal']),
      rating: _generateRating(json['idMeal']),
      reviewCount: _generateReviewCount(json['idMeal']),
      preparationTime: _generatePrepTime(json['strCategory']),
      isCustom: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMeal': idMeal,
      'strMeal': strMeal,
      'strCategory': strCategory,
      'strArea': strArea,
      'strInstructions': strInstructions,
      'strMealThumb': strMealThumb,
      'strTags': strTags,
      'strYoutube': strYoutube,
      'price': price,
      'rating': rating,
      'reviewCount': reviewCount,
      'preparationTime': preparationTime,
      'isFavorite': isFavorite ? 1 : 0,
      'cartQuantity': cartQuantity,
      'isCustom': isCustom ? 1 : 0,
    };
  }

  factory FoodItem.fromDatabase(Map<String, dynamic> map) {
    return FoodItem(
      idMeal: map['idMeal'] ?? '',
      strMeal: map['strMeal'] ?? 'Desconocido',
      strCategory: map['strCategory'],
      strArea: map['strArea'],
      strInstructions: map['strInstructions'],
      strMealThumb: map['strMealThumb'] ?? '',
      strTags: map['strTags'],
      strYoutube: map['strYoutube'],
      price: (map['price'] ?? 0.0) is int 
          ? (map['price'] as int).toDouble() 
          : (map['price'] ?? 0.0),
      rating: (map['rating'] ?? 4.5) is int
          ? (map['rating'] as int).toDouble()
          : (map['rating'] ?? 4.5),
      reviewCount: map['reviewCount'] ?? 0,
      preparationTime: map['preparationTime'] ?? 30,
      isFavorite: (map['isFavorite'] ?? 0) == 1,
      cartQuantity: map['cartQuantity'] ?? 0,
      isCustom: (map['isCustom'] ?? 0) == 1,
    );
  }

  FoodItem copyWith({
    String? idMeal,
    String? strMeal,
    String? strCategory,
    String? strArea,
    String? strInstructions,
    String? strMealThumb,
    String? strTags,
    String? strYoutube,
    double? price,
    double? rating,
    int? reviewCount,
    int? preparationTime,
    bool? isFavorite,
    int? cartQuantity,
    bool? isCustom,
  }) {
    return FoodItem(
      idMeal: idMeal ?? this.idMeal,
      strMeal: strMeal ?? this.strMeal,
      strCategory: strCategory ?? this.strCategory,
      strArea: strArea ?? this.strArea,
      strInstructions: strInstructions ?? this.strInstructions,
      strMealThumb: strMealThumb ?? this.strMealThumb,
      strTags: strTags ?? this.strTags,
      strYoutube: strYoutube ?? this.strYoutube,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      preparationTime: preparationTime ?? this.preparationTime,
      isFavorite: isFavorite ?? this.isFavorite,
      cartQuantity: cartQuantity ?? this.cartQuantity,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  static double _generatePrice(String? name) {
    if (name == null) return 50000.0;
    int hash = name.hashCode.abs();
    return 35000.0 + (hash % 65000);
  }

  static double _generateRating(String? id) {
    if (id == null) return 4.5;
    int hash = id.hashCode.abs();
    return 3.5 + (hash % 16) / 10;
  }

  static int _generateReviewCount(String? id) {
    if (id == null) return 50;
    int hash = id.hashCode.abs();
    return 20 + (hash % 280);
  }

  static int _generatePrepTime(String? category) {
    if (category == null) return 30;
    switch (category.toLowerCase()) {
      case 'dessert':
      case 'postre':
        return 15;
      case 'starter':
      case 'entrada':
        return 20;
      case 'breakfast':
      case 'desayuno':
        return 25;
      default:
        return 30;
    }
  }
}

class Category {
  final String idCategory;
  final String strCategory;
  final String strCategoryThumb;
  final String? strCategoryDescription;

  Category({
    required this.idCategory,
    required this.strCategory,
    required this.strCategoryThumb,
    this.strCategoryDescription,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      idCategory: json['idCategory'] ?? '',
      strCategory: json['strCategory'] ?? '',
      strCategoryThumb: json['strCategoryThumb'] ?? '',
      strCategoryDescription: json['strCategoryDescription'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idCategory': idCategory,
      'strCategory': strCategory,
      'strCategoryThumb': strCategoryThumb,
      'strCategoryDescription': strCategoryDescription,
    };
  }
}