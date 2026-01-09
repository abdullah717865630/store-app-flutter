import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../products/add_edit_product_page.dart';
import '../products/my_products_page.dart';
import 'company_orders_page.dart';
import '../../shared/services/auth_service.dart';
import '../../shared/services/database_service.dart';

class CompanySalesPage extends StatefulWidget {
  const CompanySalesPage({super.key});

  @override
  State<CompanySalesPage> createState() => _CompanySalesPageState();
}

class _CompanySalesPageState extends State<CompanySalesPage> {
  final _auth = AuthService();
  final _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة مبيعات الشركة'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _db.allOrdersStream(),
        builder: (context, snapshot) {
          double todayTotal = 0;
          int pendingCount = 0;
          double monthTotal = 0;
          Set<String> uniqueVendors = {};

          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
            final now = DateTime.now();

            data.forEach((userId, userOrders) {
              if (userOrders is Map) {
                (userOrders).forEach((orderId, orderData) {
                  final order = Map<String, dynamic>.from(orderData as Map);
                  final items = order['items'] as List?;
                  bool hasMyProduct = false;

                  if (items != null) {
                    for (var item in items) {
                      if (item is Map && item['ownerId'] == user?.uid) {
                        hasMyProduct = true;
                        uniqueVendors.add(userId.toString());
                        break;
                      }
                    }
                  }

                  if (hasMyProduct) {
                    final total = ((order['total'] ?? 0) as num).toDouble();
                    final status = order['status'] ?? 'pending';
                    final createdAt = order['createdAt'] as int?;

                    if (status == 'pending') pendingCount++;

                    if (createdAt != null) {
                      final orderDate =
                          DateTime.fromMillisecondsSinceEpoch(createdAt);
                      
                      // اليوم
                      if (orderDate.year == now.year &&
                          orderDate.month == now.month &&
                          orderDate.day == now.day) {
                        todayTotal += total;
                      }
                      
                      // الشهر
                      if (orderDate.year == now.year &&
                          orderDate.month == now.month) {
                        monthTotal += total;
                      }
                    }
                  }
                });
              }
            });
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // كروت إحصائيات سريعة
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'إجمالي المبيعات اليوم',
                      value: '${todayTotal.toStringAsFixed(2)} ر.س',
                      icon: Icons.today,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'طلبات قيد التنفيذ',
                      value: '$pendingCount',
                      icon: Icons.timelapse,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'إجمالي هذا الشهر',
                      value: '${monthTotal.toStringAsFixed(2)} ر.س',
                      icon: Icons.calendar_month,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'عدد التجار المتعاملين',
                      value: '${uniqueVendors.length}',
                      icon: Icons.storefront,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'إدارة المنتجات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.inventory_2),
                  title: const Text('منتجات الشركة'),
                  subtitle: const Text(
                      'استعرض المنتجات، فعّل/عطّل البيع، عدّل الأسعار.'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MyProductsPage(showAppBar: true),
                      ),
                    );
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.add_box),
                  title: const Text('إضافة منتج جديد'),
                  subtitle:
                      const Text('إضافة منتج بالجملة مع حد أدنى للشراء.'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddEditProductPage(),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'الطلبات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: const Text('طلبات التجار'),
                  subtitle: const Text(
                      'راجع طلبات التجار وافتح التفاصيل وغيّر الحالة.'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CompanyOrdersPage(),
                      ),
                    );
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.local_shipping),
                  title: const Text('الشحن والتسليم'),
                  subtitle:
                      const Text('تابع الطلبات الجاهزة للشحن أو المرسلة.'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    // صفحة لإدارة الشحن (اختياري لاحقاً)
                  },
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'تحليلات سريعة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bar_chart),
                  title: const Text('تقرير المبيعات'),
                  subtitle: const Text(
                      'عرض بسيط لمبيعات الأيام/الأسابيع الأخيرة.'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    // لاحقاً: صفحة رسم بياني
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
