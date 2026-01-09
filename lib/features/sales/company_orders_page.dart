import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../shared/services/auth_service.dart';
import '../../shared/services/database_service.dart';

class CompanyOrdersPage extends StatefulWidget {
  const CompanyOrdersPage({super.key});

  @override
  State<CompanyOrdersPage> createState() => _CompanyOrdersPageState();
}

class _CompanyOrdersPageState extends State<CompanyOrdersPage> {
  final _auth = AuthService();
  final _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('طلبات الشركة')),
        body: const Center(child: Text('يجب تسجيل الدخول')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('طلبات التجار والعملاء')),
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
          final List<Map<String, dynamic>> companyOrders = [];

          // فلترة الطلبات التي تحتوي على منتجات من هذا المستخدم (الشركة)
          data.forEach((userId, userOrders) {
            if (userOrders is Map) {
              (userOrders).forEach((orderId, orderData) {
                final order = Map<String, dynamic>.from(orderData as Map);
                order['orderId'] = orderId;
                order['customerId'] = userId;

                // تحقق من items لو فيها منتج من هذا المستخدم
                final items = order['items'] as List?;
                if (items != null) {
                  for (var item in items) {
                    if (item is Map && item['ownerId'] == user.uid) {
                      companyOrders.add(order);
                      break;
                    }
                  }
                }
              });
            }
          });

          if (companyOrders.isEmpty) {
            return const Center(
                child: Text('لا توجد طلبات تحتوي على منتجاتك'));
          }

          return ListView.builder(
            itemCount: companyOrders.length,
            itemBuilder: (context, index) {
              final order = companyOrders[index];
              final total = order['total'] ?? 0;
              final status = order['status'] ?? 'pending';
              final customerId = order['customerId'] ?? '';

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text('طلب من: ${customerId.substring(0, 8)}...'),
                  subtitle: Text(
                    'المجموع: $total ر.س\nالحالة: $status',
                  ),
                  trailing: DropdownButton<String>(
                    value: status,
                    items: const [
                      DropdownMenuItem(
                          value: 'pending', child: Text('قيد المراجعة')),
                      DropdownMenuItem(
                          value: 'confirmed', child: Text('مؤكد')),
                      DropdownMenuItem(
                          value: 'shipped', child: Text('تم الشحن')),
                      DropdownMenuItem(
                          value: 'delivered', child: Text('تم التسليم')),
                      DropdownMenuItem(
                          value: 'cancelled', child: Text('ملغي')),
                    ],
                    onChanged: (newStatus) async {
                      if (newStatus != null) {
                        await _db.updateOrderStatus(
                          userId: customerId,
                          orderId: order['orderId'],
                          status: newStatus,
                        );
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('تم تحديث حالة الطلب')),
                        );
                      }
                    },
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
