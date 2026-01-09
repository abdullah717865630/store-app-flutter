class Product {
  final String id;
  final String name;
  final String description;
  final double price;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });
}

const dummyProducts = [
  Product(
    id: 'p1',
    name: 'واجهة تسجيل دخول',
    description: 'تصميم احترافي لواجهة تسجيل الدخول.',
    price: 0.0,
  ),
  Product(
    id: 'p2',
    name: ' منتك الجديد',
    description: 'تصميم واجهة متجر مع GridView.',
    price: 0.0,
  ),
  Product(
    id: 'p3',
    name: 'واجهة ملف شخصي',
    description: 'تصميم بسيط لملف المستخدم.',
    price: 0.0,
  ),
  Product(
    id: 'p4',
    name: 'شاشة إحصائيات',
    description: 'عرض بيانات وإحصائيات بشكل جميل.',
    price: 0.0,
  ),
];
