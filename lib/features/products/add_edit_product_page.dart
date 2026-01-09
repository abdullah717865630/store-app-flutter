import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../shared/services/auth_service.dart';
import '../../shared/services/database_service.dart';

class AddEditProductPage extends StatefulWidget {
  final String? productId; // null = إضافة, غير null = تعديل
  final Map<String, dynamic>? existingData;

  const AddEditProductPage({
    super.key,
    this.productId,
    this.existingData,
  });

  @override
  State<AddEditProductPage> createState() => _AddEditProductPageState();
}

class _AddEditProductPageState extends State<AddEditProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  bool _loading = false;

  final _auth = AuthService();
  final _db = DatabaseService();

  String? _role;       // "customer" أو "vendor" أو "company"
  String? _imageUrl;   // رابط الصورة الحالي (لن نستخدمه مؤقتًا)
  File? _imageFile;    // الملف المحلي للصورة المختارة

  @override
  void initState() {
    super.initState();

    // لو تعديل, عبي الحقول من existingData
    if (widget.existingData != null) {
      final data = widget.existingData!;
      _nameCtrl.text = data['name'] ?? '';
      _descCtrl.text = data['description'] ?? '';
      _priceCtrl.text = (data['price']?.toString() ?? '');
      _imageUrl = data['imageUrl'] as String?;
    }

    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final data = await _db.getUserData(user.uid);
    if (!mounted) return;

    // في الـ DB عندك الحقل: role: "customer" أو "vendor" أو "company"
    setState(() {
      _role = data?['role'] as String?;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  // تم تعطيل الرفع إلى Firebase Storage مؤقتًا
  Future<String?> _uploadImageIfNeeded(String productId) async {
    // لا نرفع إلى Storage الآن، فقط نرجّع الرابط القديم كما هو
    return _imageUrl;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('المستخدم غير مسجل دخول')),
      );
      return;
    }

    // السماح فقط للتاجر أو الشركة
    if (_role == null || _role == 'customer') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فقط التاجر أو الشركة يمكنهم إضافة منتجات')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // لو productId == null → إضافة, غير ذلك → تعديل
      final id = widget.productId ?? _db.newProductId();

      final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
      final name = _nameCtrl.text.trim();
      final desc = _descCtrl.text.trim();

      // حالياً لا نرفع الصورة للسحابة
      final imageUrl = await _uploadImageIfNeeded(id);

      // حد أدنى للعميل إذا كان البائع شركة (درزن)
      final int minQtyForCustomer = _role == 'company' ? 12 : 1;

      final productData = {
        'id': id,
        'name': name,
        'description': desc,
        'price': price,
        'imageUrl': imageUrl ?? '',          // سيبقى عادةً فارغاً الآن
        'ownerId': user.uid,
        'ownerRole': _role,                  // "vendor" أو "company"
        'minQtyForCustomer': minQtyForCustomer,
        'isPublished': widget.existingData?['isPublished'] ?? false,
        'createdAt': ServerValue.timestamp,  // توقيت السيرفر من Realtime DB
      };

      // احفظ تحت /products/$id
      await _db.saveProduct(id: id, data: productData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ المنتج بنجاح')),
      );
      Navigator.of(context).pop(); // رجوع لصفحة "منتجاتي"
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل حفظ المنتج: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.productId != null;

    // الودجت الذي يعرض صورة المنتج (من الجهاز فقط الآن)
    Widget imageWidget;
    if (_imageFile != null) {
      imageWidget = Image.file(
        _imageFile!,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else if (_imageUrl != null && _imageUrl!.isNotEmpty) {
      imageWidget = Image.network(
        _imageUrl!,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else {
      imageWidget = Container(
        height: 150,
        width: double.infinity,
        color: Colors.grey[300],
        child: const Center(child: Text('لا توجد صورة')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل منتج' : 'إضافة منتج'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageWidget,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: const Text('من المعرض'),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('من الكاميرا'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم المنتج'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'أدخل اسم المنتج' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'الوصف'),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: 'السعر'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  final p = double.tryParse(v ?? '');
                  if (p == null || p <= 0) return 'أدخل سعرًا صالحًا';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_role == 'company')
                const Text(
                  'ملاحظة: سيتم فرض حد أدنى للعميل هو درزن (12 قطعة) من هذا المنتج.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              const SizedBox(height: 16),
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة المنتج'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
