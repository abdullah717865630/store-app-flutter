import 'package:flutter/material.dart';

import '../store/store_page.dart';
import '../store/cart_page.dart';
import '../profile/profile_page.dart';
import '../orders/orders_page.dart';
import '../products/my_products_page.dart';
import '../sales/company_sales_page.dart';
import '../sales/vendor_sales_page.dart';
import '../auth/login_page.dart';

import '../../shared/services/auth_service.dart';
import '../../shared/services/database_service.dart';
import '../products/add_edit_product_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final _auth = AuthService();
  final _db = DatabaseService();

  String? _role; // customer / vendor / company
  bool _loadingRole = true;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        setState(() {
          _loadingRole = false;
        });
        return;
      }

      final data = await _db.getUserData(user.uid);
      setState(() {
        _role = data?['role']; // 'customer' أو 'vendor' أو 'company'
        _loadingRole = false;
      });

      _showRoleMessage();
    } catch (e) {
      setState(() {
        _loadingRole = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل نوع الحساب: $e')),
        );
      }
    }
  }

  void _showRoleMessage() {
    if (!mounted) return;
    if (_role == null) return;

    String msg;
    switch (_role) {
      case 'company':
        msg =
            'أهلاً بك، هذا حساب شركة.\nاعرض منتجات شركتك وتابع طلبات التجار والعملاء.';
        break;
      case 'vendor':
        msg =
            'أهلاً بك، هذا حساب تاجر.\nاعرض منتجاتك وتصفّح منتجات الشركات لشرائها.';
        break;
      case 'customer':
      default:
        msg = 'أهلاً بك، هذا حساب عميل.\nتصفّح واشتري ما تريد من المتجر.';
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  // التبويب الثالث: عميل → طلباتي، شركة/تاجر → منتجاتي
  Widget _thirdPage() {
    if (_role == 'customer') {
      return const OrdersPage();
    }
    return const MyProductsPage();
  }

  String _thirdTitle() {
    if (_role == 'customer') {
      return 'طلباتي';
    }
    return 'منتجاتي';
  }

  IconData _thirdIcon() {
    if (_role == 'customer') {
      return Icons.receipt_long;
    }
    return Icons.inventory_2;
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingRole) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final pages = [
      const StorePage(),
      const ProfilePage(),
      _thirdPage(),
    ];

    final titles = [
      'المتجر',
      'الملف الشخصي',
      _thirdTitle(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: [
          // في تبويب المتجر فقط → أيقونة المبيعات / السلة
          if (_index == 0)
            IconButton(
              icon: const Icon(Icons.bar_chart),
              tooltip: _role == 'customer'
                  ? 'سلة المشتريات'
                  : 'إدارة المبيعات',
              onPressed: () {
                if (_role == 'company') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CompanySalesPage(),
                    ),
                  );
                } else if (_role == 'vendor') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const VendorSalesPage(),
                    ),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CartPage(),
                    ),
                  );
                }
              },
            ),

          // في تبويب "منتجاتي" للشركة/التاجر فقط → زر إضافة منتج
          if (_index == 2 && (_role == 'company' || _role == 'vendor'))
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

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'المتجر',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'حسابي',
          ),
          BottomNavigationBarItem(
            icon: Icon(_thirdIcon()),
            label: _thirdTitle(),
          ),
        ],
      ),
    );
  }
}
