import "package:path/path.dart";
import "package:sqflite/sqflite.dart";

class MenuItem {
  final int id;
  final String name;
  final String category;
  final int price;
  final String description;
  final String emoji;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.emoji,
  });
}

class CampusOrder {
  final int id;
  final String customerName;
  final String pickupLocation;
  final String paymentMethod;
  final int total;
  final String status;
  final String items;

  const CampusOrder({
    required this.id,
    required this.customerName,
    required this.pickupLocation,
    required this.paymentMethod,
    required this.total,
    required this.status,
    required this.items,
  });
}

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, "campus_eats.db");
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute("""
          CREATE TABLE menu_items(
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            price INTEGER NOT NULL,
            description TEXT NOT NULL,
            emoji TEXT NOT NULL
          )
        """);
        await db.execute("""
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name TEXT NOT NULL,
            pickup_location TEXT NOT NULL,
            payment_method TEXT NOT NULL,
            total INTEGER NOT NULL,
            status TEXT NOT NULL,
            items TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        """);

        final seed = [
          [1, "Classic Burger", "Mains", 129, "Beef patty, cheese, lettuce and house sauce", "🍔"],
          [2, "Chicken Rice Bowl", "Mains", 145, "Grilled chicken, rice and garden vegetables", "🍗"],
          [3, "Creamy Carbonara", "Mains", 155, "Pasta with cream sauce, bacon and parmesan", "🍝"],
          [4, "Margherita Pizza", "Mains", 199, "Tomato, mozzarella and fresh basil", "🍕"],
          [5, "Iced Matcha Latte", "Drinks", 95, "Matcha with fresh milk", "🥤"],
          [6, "Chocolate Shake", "Drinks", 110, "Chocolate ice cream and whipped cream", "🥤"],
          [7, "French Fries", "Sides", 75, "Golden fries with sea salt", "🍟"],
          [8, "Garden Salad", "Sides", 85, "Mixed greens with citrus vinaigrette", "🥗"],
        ];
        for (final item in seed) {
          await db.insert("menu_items", {
            "id": item[0],
            "name": item[1],
            "category": item[2],
            "price": item[3],
            "description": item[4],
            "emoji": item[5],
          });
        }
      },
    );
  }

  Future<List<MenuItem>> getMenuItems() async {
    final db = await database;
    final rows = await db.query("menu_items", orderBy: "id");
    return rows
        .map((row) => MenuItem(
              id: row["id"] as int,
              name: row["name"] as String,
              category: row["category"] as String,
              price: row["price"] as int,
              description: row["description"] as String,
              emoji: row["emoji"] as String,
            ))
        .toList();
  }

  Future<int> createOrder({
    required String customerName,
    required String pickupLocation,
    required String paymentMethod,
    required int total,
    required String items,
  }) async {
    final db = await database;
    return db.insert("orders", {
      "customer_name": customerName,
      "pickup_location": pickupLocation,
      "payment_method": paymentMethod,
      "total": total,
      "status": "Preparing",
      "items": items,
      "created_at": DateTime.now().toIso8601String(),
    });
  }

  Future<List<CampusOrder>> getOrders() async {
    final db = await database;
    final rows = await db.query("orders", orderBy: "id DESC");
    return rows
        .map((row) => CampusOrder(
              id: row["id"] as int,
              customerName: row["customer_name"] as String,
              pickupLocation: row["pickup_location"] as String,
              paymentMethod: row["payment_method"] as String,
              total: row["total"] as int,
              status: row["status"] as String,
              items: row["items"] as String,
            ))
        .toList();
  }

  Future<void> updateOrderStatus(int id, String status) async {
    final db = await database;
    await db.update("orders", {"status": status}, where: "id = ?", whereArgs: [id]);
  }
}
