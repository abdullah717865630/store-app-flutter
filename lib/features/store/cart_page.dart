import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../shared/models/cart_item.dart';
import '../../shared/services/cart_service.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final CartService _cartService = CartService();

  @override
  Widget build(BuildContext context) {
    final cartBox = Hive.box<CartItem>('cartBox');

    return Scaffold(
      appBar: AppBar(title: const Text('سلة المشتريات')),
      body: ValueListenableBuilder(
        valueListenable: cartBox.listenable(),
        builder: (context, Box<CartItem> box, _) {
          final items = box.values.toList();

          if (items.isEmpty) {
            return const Center(child: Text('السلة فارغة'));
          }

          final total = _cartService.totalPrice;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      leading: item.imageUrl.isNotEmpty
                          ? Image.network(
                              item.imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.image),
                      title: Text(item.name),
                      subtitle: Text(
                        '${item.price} × ${item.quantity} = ${item.price * item.quantity}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () async {
                              await _cartService.updateQuantity(
                                index,
                                item.quantity - 1,
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () async {
                              await _cartService.updateQuantity(
                                index,
                                item.quantity + 1,
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('الإجمالي: $total ر.ي'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CheckoutPage(total: total),
                          ),
                        );
                      },
                      child: const Text('إتمام الطلب'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
