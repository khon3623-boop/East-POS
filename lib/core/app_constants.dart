class AppConstants {
  // Hive Box Names
  static const String productsBox = 'products_box';
  static const String categoriesBox = 'categories_box';
  static const String salesBox = 'sales_box';

  // Hive Type IDs
  static const int categoryTypeId = 0;
  static const int productTypeId = 1;
  static const int saleItemTypeId = 2;
  static const int saleTypeId = 3;

  // App Info
  static const String appName = 'EasyPOS';
  static String currency = '₭'; // Lao Kip - change as needed

  // Payment Methods
  static const String cashPayment = 'ເງິນສົດ';
  static const String cardPayment = 'ບັດ';
  static const String qrPayment = 'QR';

  // Default Categories
  static const List<Map<String, String>> defaultCategories = [
    {'name': 'ທັງໝົດ', 'icon': '🏪', 'color': 'FF6B6B'},
    {'name': 'ອາຫານ', 'icon': '🍜', 'color': 'FF9F43'},
    {'name': 'ເຄື່ອງດື່ມ', 'icon': '🧃', 'color': '54A0FF'},
    {'name': 'ຂອງຫວານ', 'icon': '🍰', 'color': 'FF6B9D'},
    {'name': 'ເຄື່ອງໃຊ້', 'icon': '🧴', 'color': '48DBFB'},
  ];
}
