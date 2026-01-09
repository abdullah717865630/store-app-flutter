import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../shared/services/auth_service.dart';
import '../../shared/services/database_service.dart';
import 'add_edit_product_page.dart';

class MyProductsPage extends StatefulWidget {
  final bool showAppBar; // معامل اختياري للتحكم بالـ AppBar

  const MyProductsPage({super.key, this.showAppBar = false});

  @override
  State<MyProductsPage> createState() => _MyProductsPageState();
}

class _MyProductsPageState extends State<MyProductsPage> {
  final _auth = AuthService();
  final _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    if (user == null) {
      final content = const Center(child: Text('يجب تسجيل الدخول لعرض المنتجات'));
      return widget.showAppBar
          ? Scaffold(
              appBar: AppBar(title: const Text('منتجاتي')),
              body: content,
            )
          : content;
    }

    final content = StreamBuilder<DatabaseEvent>(
      stream: _db.productsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Center(child: Text('لا توجد منتجات بعد'));
        }

        final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
        final List<Map<String, dynamic>> myProducts = [];

        data.forEach((key, value) {
          final map = Map<String, dynamic>.from(value as Map);
          if (map['ownerId'] == user.uid) {
            myProducts.add(map);
          }
        });

        if (myProducts.isEmpty) {
          return const Center(child: Text('لا توجد منتجات لك حتى الآن'));
        }

        return ListView.builder(
          itemCount: myProducts.length,
          itemBuilder: (context, index) {
            final product = myProducts[index];
            final isPublished = product['isPublished'] == true;
            final imageUrl = product['imageUrl'] as String? ?? '';

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image),
                      )
                    : const Icon(Icons.image_not_supported),
                title: Text(product['name'] ?? ''),
                subtitle: Text(
                  'السعر: ${product['price']} ر.س\n'
                  '${isPublished ? 'منشور للجميع' : 'غير منشور'}',
                ),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () async {
                        final newValue = !isPublished;
                        try {
                          await _db.updateProductPublishStatus(
                            id: product['id'],
                            isPublished: newValue,
                          );
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                newValue
                                    ? 'تم نشر المنتج وسيظهر للجميع'
                                    : 'تم إخفاء المنتج من المتجر',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('فشل تحديث حالة النشر: $e'),
                            ),
                          );
                        }
                      },
                      child: Text(isPublished ? 'إخفاء' : 'نشر'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AddEditProductPage(
                              productId: product['id'],
                              existingData: product,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    // لو showAppBar = true، نضع Scaffold كامل
    if (widget.showAppBar) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('منتجاتي'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'إضافة منتج',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddEditProductPage(),
                  ),
                );
              },
            ),
          ],
        ),
        body: content,
      );
    }

    // لو showAppBar = false، نرجع المحتوى فقط (للتبويب في HomePage)
    return content;
  }
}
