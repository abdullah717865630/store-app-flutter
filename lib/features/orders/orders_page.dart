import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../shared/services/database_service.dart';
import '../../shared/services/auth_service.dart';
import 'order_details_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final _db = DatabaseService();
    final _auth = AuthService();
    final user = _auth.currentUser;

    if (user == null) {
      return const Center(child: Text('الرجاء تسجيل الدخول لعرض الطلبات'));
    }

    return StreamBuilder<DatabaseEvent>(
      stream: _db.userOrdersStream(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('حدث خطأ أثناء تحميل الطلبات'));
        }

        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Center(child: Text('لا توجد طلبات حتى الآن'));
        }

        final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
        final entries = data.entries.toList()
          ..sort((a, b) {
            final ma = a.value as Map;
            final mb = b.value as Map;
            final ta = (ma['createdAt'] as int?) ?? 0;
            final tb = (mb['createdAt'] as int?) ?? 0;
            return tb.compareTo(ta);
          });

        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final orderId = entries[index].key as String;
            final order = entries[index].value as Map<dynamic, dynamic>;

            final total = (order['totalPrice'] as num?)?.toDouble() ?? 0;
            final status = order['status'] as String? ?? 'pending';
            final createdAtMs = order['createdAt'] as int?;
            final createdAt = createdAtMs != null
                ? DateTime.fromMillisecondsSinceEpoch(createdAtMs)
                : null;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text('طلب رقم: $orderId'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الإجمالي: $total ر.ي'),
                    Text('الحالة: $status'),
                    if (createdAt != null)
                      Text(
                        'التاريخ: ${createdAt.toLocal()}',
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OrderDetailsPage(
                        orderId: orderId,
                        orderData: Map<String, dynamic>.from(order),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
