import 'package:hive_flutter/hive_flutter.dart';
import '../models/cart_item.dart';

class CartService {
  final Box<CartItem> _cartBox = Hive.box<CartItem>('cartBox');

  List<CartItem> get items => _cartBox.values.toList();

  double get totalPrice =>
      _cartBox.values.fold(0, (sum, item) => sum + item.price * item.quantity);

  // توافق مع الكود القديم:
  double getTotal() => totalPrice;

  Future<void> addToCart({
    required String productId,
    required String name,
    required double price,
    required String imageUrl,
  }) async {
    final existingIndex = _cartBox.values.toList().indexWhere(
          (item) => item.productId == productId,
        );

    if (existingIndex != -1) {
      final item = _cartBox.getAt(existingIndex)!;
      item.quantity += 1;
      await item.save();
    } else {
      await _cartBox.add(
        CartItem(
          productId: productId,
          name: name,
          price: price,
          quantity: 1,
          imageUrl: imageUrl,
        ),
      );
    }
  }

  // ✅ دالة جديدة تُستخدم في store_page.dart
  Future<void> addProductFromMap(Map<String, dynamic> p) async {
    final String productId = p['id'] as String;
    final String name = (p['name'] ?? '') as String;
    final double price = (p['price'] as num?)?.toDouble() ?? 0.0;
    final String imageUrl = (p['imageUrl'] ?? '') as String;

    await addToCart(
      productId: productId,
      name: name,
      price: price,
      imageUrl: imageUrl,
    );
  }

  Future<void> updateQuantity(int index, int quantity) async {
    if (quantity <= 0) {
      await _cartBox.deleteAt(index);
    } else {
      final item = _cartBox.getAt(index)!;
      item.quantity = quantity;
      await item.save();
    }
  }

  Future<void> removeOne(int index) async {
    final item = _cartBox.getAt(index);
    if (item == null) return;
    if (item.quantity <= 1) {
      await _cartBox.deleteAt(index);
    } else {
      item.quantity -= 1;
      await item.save();
    }
  }

  Future<void> clearCart() async {
    await _cartBox.clear();
  }
}
