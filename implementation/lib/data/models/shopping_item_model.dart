class ShoppingItemModel {
  final String itemId;
  final String name;
  bool isChecked;

  ShoppingItemModel({required this.itemId, required this.name, this.isChecked = false});

  ShoppingItemModel copyWith({bool? isChecked}) =>
      ShoppingItemModel(itemId: itemId, name: name, isChecked: isChecked ?? this.isChecked);

  Map<String, dynamic> toMap() => {'itemId': itemId, 'name': name, 'isChecked': isChecked};

  factory ShoppingItemModel.fromMap(Map<String, dynamic> m) =>
      ShoppingItemModel(itemId: m['itemId'], name: m['name'], isChecked: m['isChecked'] ?? false);
}

class ShoppingListModel {
  final String listId;
  final String userId;
  final String? recipeTitle;
  List<ShoppingItemModel> items;
  final DateTime createdAt;

  ShoppingListModel({
    required this.listId, required this.userId,
    this.recipeTitle, required this.items, required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'listId': listId, 'userId': userId, 'recipeTitle': recipeTitle,
    'items': items.map((e) => e.toMap()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory ShoppingListModel.fromMap(Map<String, dynamic> m) => ShoppingListModel(
    listId: m['listId'], userId: m['userId'], recipeTitle: m['recipeTitle'],
    items: (m['items'] as List).map((e) => ShoppingItemModel.fromMap(e)).toList(),
    createdAt: DateTime.parse(m['createdAt']),
  );
}
