# EasyPOS — ສ້າງສຳເລັດ ✅

## ໂຄງສ້າງໂຟເດີ (Professional Structure)

```
lib/
├── core/
│   ├── app_constants.dart     # ຕັ້ງຄ່າ: ສະກຸນເງິນ, Hive box names
│   └── app_theme.dart         # Dark premium theme + Poppins font
├── models/
│   ├── category_model.dart    # ໝວດໝູ່
│   ├── product_model.dart     # ສິນຄ້າ
│   ├── sale_item_model.dart   # ລາຍການໃນໃບບິນ
│   └── sale_model.dart        # ໃບບິນ
├── services/
│   └── hive_service.dart      # Hive DB: CRUD + ລາຍງານ
├── providers/
│   ├── cart_provider.dart     # ກະຕ່າ
│   ├── category_provider.dart # ໝວດໝູ່
│   ├── product_provider.dart  # ສິນຄ້າ (+ search/filter)
│   └── sale_provider.dart     # ການຂາຍ
├── screens/
│   ├── splash/splash_screen.dart
│   ├── home/home_screen.dart
│   ├── pos/pos_screen.dart
│   ├── products/products_screen.dart
│   ├── products/add_edit_product_screen.dart
│   ├── categories/categories_screen.dart
│   ├── sales/sales_history_screen.dart
│   ├── sales/sale_detail_screen.dart
│   └── reports/reports_screen.dart
└── main.dart
```

## ຂັ້ນຕອນການ Run

```bash
# 1. ໄປໃນໂຟເດີ
cd d:\sellappp

# 2. ດາວໂຫລດ packages
flutter pub get

# 3. Run ແອັບ
flutter run
```

## ຟີເຈີທີ່ສ້າງມາ

| ໜ້າ | ຟີເຈີ |
|---|---|
| 🛒 POS | ຕາຕະລາງສິນຄ້າ + filter ໝວດໝູ່ + ກະຕ່າ + Checkout |
| 📦 ສິນຄ້າ | ເພີ່ມ/ແກ້ໄຂ/ລຶບ, ສ້ານ, emoji picker |
| 🗂️ ໝວດໝູ່ | ເພີ່ມ/ແກ້ໄຂ/ລຶບ, emoji + color picker |
| 📋 ປະຫວັດ | ກຸ່ມຕາມວັນ, ລວມຕໍ່ວັນ |
| 🧾 ໃບບິນ | ລາຍລະອຽດ receipt |
| 📊 ລາຍງານ | Stats ວັນນີ້ + ທັງໝົດ + bar chart 7 ວັນ |

## ຂໍ້ມູນຖືກບັນທຶກ offline
ໃຊ້ **Hive** — ທຸກຂໍ້ມູນຢູ່ໃນເຄື່ອງ, ບໍ່ຕ້ອງ internet

## ຕັ້ງຄ່າສະກຸນເງິນ
ໄຟລ໌ [lib/core/app_constants.dart](file:///d:/sellappp/lib/core/app_constants.dart) → `static const String currency = '₭';`
ປ່ຽນເປັນ `$`, `฿`, ຫຼືສະກຸນໃດກໍໄດ້
