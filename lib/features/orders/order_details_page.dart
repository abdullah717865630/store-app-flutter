import 'package:flutter/material.dart';

class OrderDetailsPage extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> orderData;

  const OrderDetailsPage({
    super.key,
    required this.orderId,
    required this.orderData,
  });

  @override
  Widget build(BuildContext context) {
    final items = (orderData['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final total = (orderData['totalPrice'] as num?)?.toDouble() ?? 0;
    final status = orderData['status'] as String? ?? 'pending';
    final name = orderData['name'] as String? ?? '';
    final phone = orderData['phone'] as String? ?? '';
    final address = orderData['address'] as String? ?? '';
    final createdAtMs = orderData['createdAt'] as int?;
    final createdAt = createdAtMs != null
        ? DateTime.fromMillisecondsSinceEpoch(createdAtMs)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text('تفاصيل الطلب: $orderId')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('الاسم: $name'),
            Text('الجوال: $phone'),
            Text('العنوان: $address'),
            const SizedBox(height: 8),
            Text('الحالة: $status'),
            if (createdAt != null)
              Text('التاريخ: ${createdAt.toLocal()}'),
            const Divider(height: 24),
            const Text(
              'المنتجات:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...items.map((item) {
              final pname = item['name'] as String? ?? '';
              final price = (item['price'] as num?)?.toDouble() ?? 0;
              final qty = item['quantity'] as int? ?? 0;
              return ListTile(
                title: Text(pname),
                subtitle: Text('$price × $qty = ${price * qty}'),
              );
            }),
            const Divider(height: 24),
            Text(
              'الإجمالي: $total ر.ي',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
