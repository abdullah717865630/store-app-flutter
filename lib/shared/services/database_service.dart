import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // مرجع المنتجات
  DatabaseReference get _productsRef => _db.ref('products');

  // مرجع الطلبات لمستخدم محدد
  DatabaseReference _userOrdersRef(String userId) =>
      _db.ref('orders').child(userId);

  // مرجع المستخدمين
  DatabaseReference get _usersRef => _db.ref('users');

  // -------- المنتجات --------

  // استريم لكل المنتجات
  Stream<DatabaseEvent> productsStream() {
    return _productsRef.onValue;
  }

  // حفظ / تعديل منتج
  Future<void> saveProduct({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    await _productsRef.child(id).set(data);
  }

  // إنشاء id جديد للمنتج
  String newProductId() {
    return _productsRef.push().key!;
  }

  // تحديث حالة نشر المنتج
  Future<void> updateProductPublishStatus({
    required String id,
    required bool isPublished,
  }) async {
    await _productsRef.child(id).update({
      'isPublished': isPublished,
    });
  }

  // -------- الطلبات --------

  // إضافة طلب جديد لمستخدم
  Future<void> addOrder({
    required String userId,
    required Map<String, dynamic> orderData,
  }) async {
    final ref = _userOrdersRef(userId).push();
    await ref.set(orderData);
  }

  // استريم طلبات مستخدم معيّن
  Stream<DatabaseEvent> userOrdersStream(String userId) {
    return _userOrdersRef(userId).onValue;
  }

  // جلب كل الطلبات (للإحصائيات وإدارة المبيعات)
  Stream<DatabaseEvent> allOrdersStream() {
    return _db.ref('orders').onValue;
  }

  // تحديث حالة طلب معيّن
  Future<void> updateOrderStatus({
    required String userId,
    required String orderId,
    required String status,
  }) async {
    await _db.ref('orders').child(userId).child(orderId).update({
      'status': status,
    });
  }

  // جلب طلب واحد
  Future<Map<String, dynamic>?> getOrder({
    required String userId,
    required String orderId,
  }) async {
    final snap = await _db.ref('orders').child(userId).child(orderId).get();
    if (!snap.exists || snap.value == null) return null;
    return Map<String, dynamic>.from(snap.value as Map);
  }

  // -------- المستخدمون --------

  // حفظ بيانات المستخدم + نوع الحساب (role)
  Future<void> saveUser({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    await _usersRef.child(userId).set(data);
  }

  // جلب بيانات المستخدم (مثلاً للحصول على role)
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    final snap = await _usersRef.child(userId).get();
    if (!snap.exists || snap.value == null) return null;
    return Map<String, dynamic>.from(snap.value as Map);
  }
}
