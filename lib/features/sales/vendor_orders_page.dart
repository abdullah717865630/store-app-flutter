import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../shared/services/auth_service.dart';
import '../../shared/services/database_service.dart';

class VendorOrdersPage extends StatefulWidget {
  const VendorOrdersPage({super.key});

  @override
  State<VendorOrdersPage> createState() => _VendorOrdersPageState();
}

class _VendorOrdersPageState extends State<VendorOrdersPage> {
  final _auth = AuthService();
  final _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('طلبات منتجاتي')),
        body: const Center(child: Text('يجب تسجيل الدخول')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('طلبات منتجاتي')),
      body: StreamBuilder<DatabaseEvent>(
        stream: _db.allOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('لا توجد طلبات بعد'));
          }

          final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          final List<Map<String, dynamic>> vendorOrders = [];

          data.forEach((userId, userOrders) {
            if (userOrders is Map) {
              (userOrders).forEach((orderId, orderData) {
                final order = Map<String, dynamic>.from(orderData as Map);
                order['orderId'] = orderId;
                order['customerId'] = userId;

                final items = order['items'] as List?;
                if (items != null) {
                  for (var item in items) {
                    if (item is Map && item['ownerId'] == user.uid) {
                      vendorOrders.add(order);
                      break;
                    }
                  }
                }
              });
            }
          });

          if (vendorOrders.isEmpty) {
            return const Center(
                child: Text('لا توجد طلبات تحتوي على منتجاتك'));
          }

          return ListView.builder(
            itemCount: vendorOrders.length,
            itemBuilder: (context, index) {
              final order = vendorOrders[index];
              final total = order['total'] ?? 0;
              final status = order['status'] ?? 'pending';

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text('طلب رقم: ${order['orderId'].substring(0, 8)}...'),
                  subtitle: Text(
                    'المجموع: $total ر.س\nالحالة: $status',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
