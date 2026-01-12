import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../shared/services/database_service.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final _db = DatabaseService();

  // نطاق السعر الافتراضي – سيتم التحكم به من HomePage
  RangeValues _priceRange = const RangeValues(0, 10000);

  // دالة لتحديث نطاق السعر من الخارج (من الهوم)
  void updatePriceRange(RangeValues newRange) {
    setState(() {
      _priceRange = newRange;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ما عاد في شريط فلترة هنا

        // عرض المنتجات
        Expanded(
          child: StreamBuilder<DatabaseEvent>(
            stream: _db.productsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData ||
                  snapshot.data!.snapshot.value == null) {
                return const Center(
                    child: Text('لا توجد منتجات متاحة حالياً'));
              }

              final data =
                  snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
              final List<Map<String, dynamic>> products = [];

              data.forEach((key, value) {
                final map = Map<String, dynamic>.from(value as Map);
                if (map['isPublished'] == true) {
                  products.add(map);
                }
              });

              // فلترة حسب السعر
              final filteredProducts = products.where((product) {
                final price = ((product['price'] ?? 0) as num).toDouble();
                return price >= _priceRange.start &&
                    price <= _priceRange.end;
              }).toList();

              if (filteredProducts.isEmpty) {
                return const Center(
                    child: Text('لا توجد منتجات في هذا النطاق السعري'));
              }

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.7,
                ),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];
                  final imageUrl = product['imageUrl'] as String? ?? '';
                  final name = product['name'] as String? ?? '';
                  final price = (product['price'] ?? 0).toString();
                  final ownerRole = product['ownerRole'] as String? ?? '';
                  final minQtyForCustomer =
                      product['minQtyForCustomer'] is int
                          ? product['minQtyForCustomer'] as int
                          : 1;

                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8)),
                            child: imageUrl.isNotEmpty
                                ? Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Center(
                                      child: Icon(Icons.broken_image),
                                    ),
                                  )
                                : Container(
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: Icon(
                                          Icons.image_not_supported),
                                    ),
                                  ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$price ر.س',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (ownerRole == 'company')
                                Text(
                                  'حد أدنى: $minQtyForCustomer',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
