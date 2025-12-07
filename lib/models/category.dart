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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.idCategory == idCategory;
  }

  @override
  int get hashCode => idCategory.hashCode;

  @override
  String toString() {
    return 'Category(id: $idCategory, name: $strCategory)';
  }
}

// Categorías predefinidas para referencia
class PredefinedCategories {
  static const List<String> popular = [
    'Chicken',
    'Beef',
    'Seafood',
    'Vegetarian',
    'Dessert',
    'Breakfast',
    'Pasta',
    'Pork',
  ];

  static const Map<String, String> categoryIcons = {
    'Chicken': '🍗',
    'Beef': '🥩',
    'Seafood': '🦐',
    'Vegetarian': '🥗',
    'Dessert': '🍰',
    'Breakfast': '🍳',
    'Pasta': '🍝',
    'Pork': '🥓',
    'Lamb': '🍖',
    'Vegan': '🌱',
    'Starter': '🍤',
    'Side': '🍟',
    'Goat': '🐐',
    'Miscellaneous': '🍽️',
  };

  static String getIcon(String category) {
    return categoryIcons[category] ?? '🍴';
  }
}