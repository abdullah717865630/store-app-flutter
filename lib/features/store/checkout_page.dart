import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../shared/models/cart_item.dart';
import '../../shared/services/cart_service.dart';
import '../../shared/services/database_service.dart';
import '../../shared/services/auth_service.dart';

class CheckoutPage extends StatefulWidget {
  final double total;
  const CheckoutPage({super.key, required this.total});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _loading = false;
  final _cartService = CartService();
  final _db = DatabaseService();
  final _auth = AuthService();

  Future<void> _confirmOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final uid = _auth.currentUser?.uid ??
          Hive.box('authBox').get('uid', defaultValue: '');
      if (uid == '') {
        throw 'المستخدم غير مسجل';
      }

      final cartBox = Hive.box<CartItem>('cartBox');
      final items = cartBox.values
          .map((item) => {
                'productId': item.productId,
                'name': item.name,
                'price': item.price,
                'quantity': item.quantity,
              })
          .toList();

      final orderData = {
        'orderType': 'product',
        'items': items,
        'totalPrice': widget.total,
        'status': 'pending',
        'createdAt': ServerValue.timestamp,
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
      };

      await _db.addOrder(userId: uid, orderData: orderData);
      await _cartService.clearCart();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال الطلب بنجاح')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل إرسال الطلب: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد الطلب')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text('الإجمالي: ${widget.total} ر.ي'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration:
                    const InputDecoration(labelText: 'اسم المستلم'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'أدخل الاسم' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneCtrl,
                decoration:
                    const InputDecoration(labelText: 'رقم الجوال'),
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    v == null || v.isEmpty ? 'أدخل رقم الجوال' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressCtrl,
                decoration:
                    const InputDecoration(labelText: 'العنوان الكامل'),
                maxLines: 3,
                validator: (v) =>
                    v == null || v.isEmpty ? 'أدخل العنوان' : null,
              ),
              const SizedBox(height: 16),
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _confirmOrder,
                        child: const Text('تأكيد الطلب'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
