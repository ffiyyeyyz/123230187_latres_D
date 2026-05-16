import 'package:hive_flutter/hive_flutter.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  static const String _boxName = 'cart';

  static Box<CartItem> get _box => Hive.box<CartItem>(_boxName);

  static Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<CartItem>(_boxName);
    }
  }

  // Ambil cart milik username tertentu
  static List<CartItem> getCartByUser(String username) {
    return _box.values
        .where((item) => item.username == username)
        .toList();
  }

  // Tambah ke cart. Kalau produk sudah ada → tambah qty
  static Future<void> addToCart({
    required String username,
    required Product product,
    required int quantity,
  }) async {
    // Cari key yang sudah ada untuk username + productId ini
    final existingKey = _box.keys.firstWhere(
      (k) {
        final item = _box.get(k);
        return item != null &&
            item.username == username &&
            item.productId == product.id;
      },
      orElse: () => null,
    );

    if (existingKey != null) {
      final existing = _box.get(existingKey)!;
      final newQty = (existing.quantity + quantity).clamp(1, product.stock);
      existing.quantity = newQty;
      await existing.save();
    } else {
      final key = '${username}_${product.id}';
      await _box.put(
        key,
        CartItem(
          username: username,
          productId: product.id,
          productTitle: product.title,
          productPrice: product.price,
          productThumbnail: product.thumbnail,
          quantity: quantity,
          maxStock: product.stock,
        ),
      );
    }
  }

  static Future<void> removeFromCart(String username, int productId) async {
    final key = '${username}_$productId';
    await _box.delete(key);
  }

  static double getTotalByUser(String username) {
    return getCartByUser(username)
        .fold(0.0, (sum, item) => sum + item.productPrice * item.quantity);
  }
}
