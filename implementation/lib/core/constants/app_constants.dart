class AppConstants {
  // Firestore collections
  static const String usersCollection    = 'users';
  static const String foodsCollection    = 'foods';
  static const String recipesCollection  = 'recipes';
  static const String shoppingCollection = 'shoppingLists';

  // Expiry thresholds
  static const int expiryWarningDays = 7;

  // Fridge zones
  static const List<String> fridgeZones = ['냉장실 상단', '냉장실 중단', '냉장실 하단', '냉동실', '도어 선반'];

  // Notification channel
  static const String notifChannelId   = 'fridging_expiry';
  static const String notifChannelName = '유통기한 알림';
}
