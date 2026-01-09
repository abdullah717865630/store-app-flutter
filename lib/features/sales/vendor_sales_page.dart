import 'package:flutter/material.dart';

import '../products/add_edit_product_page.dart';

class VendorSalesPage extends StatelessWidget {
  const VendorSalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // لاحقاً تربطها ببيانات الطلبات التي تخص هذا التاجر فقط
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة مبيعات التاجر'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: const [
              Expanded(
                child: _StatCard(
                  title: 'إجمالي مبيعاتي اليوم',
                  value: '0 ر.س',
                  icon: Icons.today,
                  color: Colors.blue,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'طلبات بانتظار الموافقة',
                  value: '0',
                  icon: Icons.pending_actions,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(
                child: _StatCard(
                  title: 'إجمالي هذا الشهر',
                  value: '0 ر.س',
                  icon: Icons.calendar_month,
                  color: Colors.green,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'عدد المنتجات المعروضة',
                  value: '0',
                  icon: Icons.inventory_2,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          const Text(
            'منتجاتي',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('استعراض منتجاتي'),
              subtitle:
                  const Text('شاهد المنتجات التي تعرضها للتجار/الشركات.'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () {
                // افتح MyProductsPage لتاجر
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text('إضافة منتج جديد'),
              subtitle: const Text('أضف منتجك مع السعر والكمية المتاحة.'),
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
            'طلبات العملاء على منتجاتي',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('قائمة الطلبات'),
              subtitle: const Text('اعرض الطلبات التي تحتوي على منتجاتك.'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () {
                // صفحة طلبات خاصة بالتاجر (تفلتر بالownerId مثلاً)
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.done_all),
              title: const Text('طلبات مكتملة / ملغاة'),
              subtitle: const Text('تتبع حالة الطلبات السابقة.'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () {
                // صفحة أخرى للتقارير أو الفلترة
              },
            ),
          ),
        ],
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
