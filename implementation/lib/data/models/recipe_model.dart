class RecipeModel {
  final String recipeId;
  final String title;
  final List<String> ingredients;
  final List<String> steps;
  final String? imageUrl;
  final String createdBy;
  final DateTime createdAt;

  const RecipeModel({
    required this.recipeId, required this.title,
    required this.ingredients, required this.steps,
    this.imageUrl, required this.createdBy, required this.createdAt,
  });

  List<String> getMissingItems(List<String> owned) => ingredients.where(
    (ing) => !owned.any((f) => f.toLowerCase().contains(ing.toLowerCase()))).toList();

  Map<String, dynamic> toMap() => {
    'recipeId': recipeId, 'title': title,
    'ingredients': ingredients, 'steps': steps,
    'imageUrl': imageUrl, 'createdBy': createdBy,
    'createdAt': createdAt.toIso8601String(),
  };

  factory RecipeModel.fromMap(Map<String, dynamic> m) => RecipeModel(
    recipeId: m['recipeId'], title: m['title'],
    ingredients: List<String>.from(m['ingredients']),
    steps: List<String>.from(m['steps']),
    imageUrl: m['imageUrl'], createdBy: m['createdBy'],
    createdAt: DateTime.parse(m['createdAt']),
  );

  RecipeModel copyWith({String? title, List<String>? ingredients, List<String>? steps}) =>
    RecipeModel(
      recipeId: recipeId,
      title: title ?? this.title,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      imageUrl: imageUrl, createdBy: createdBy, createdAt: createdAt,
    );
}
