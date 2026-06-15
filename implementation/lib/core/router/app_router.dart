import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../views/auth/login_screen.dart';
import '../../views/auth/signup_screen.dart';
import '../../views/home/home_screen.dart';
import '../../views/food/add_food_screen.dart';
import '../../views/food/food_detail_screen.dart';
import '../../views/recipe/recipe_list_screen.dart';
import '../../views/recipe/recipe_detail_screen.dart';
import '../../views/recipe/recipe_edit_screen.dart';
import '../../views/shopping/shopping_list_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login',  builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignUpScreen()),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
        routes: [
          GoRoute(path: 'add-food',    builder: (_, __) => const AddFoodScreen()),
          GoRoute(
            path: 'food/:id',
            builder: (_, state) => FoodDetailScreen(foodId: state.pathParameters['id']!),
          ),
          GoRoute(path: 'recipes',     builder: (_, __) => const RecipeListScreen()),
          GoRoute(
            path: 'recipes/:id',
            builder: (_, state) => RecipeDetailScreen(recipeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'recipes/:id/edit',
            builder: (_, state) => RecipeEditScreen(recipeId: state.pathParameters['id']),
          ),
          GoRoute(path: 'shopping',    builder: (_, __) => const ShoppingListScreen()),
        ],
      ),
    ],
  );
});
