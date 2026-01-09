import 'package:hive_flutter/hive_flutter.dart';

part 'cart_item.g.dart';

@HiveType(typeId: 3) // استخدم نفس typeId الموجود في adapter (3)
class CartItem extends HiveObject {
  @HiveField(0)
  String productId;

  @HiveField(1)
  String name;

  @HiveField(2)
  double price;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  String imageUrl;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageUrl,
  });
}
