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

  // مثال متغيرات فلترة (عدّلها بحسب منطقك)
  bool _filterNewest = false;
  bool _filterCheapest = false;
  bool _filterMostExpensive = false;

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

  // دالة فتح شريط الفلترة المزخرف
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // شريط علوي صغير مزخرف (handle)
                    Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF2196F3),
                            Color(0xFF673AB7),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'فلترة المنتجات',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // أمثلة فلاتر – اربطها بمنطقك
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('الأحدث'),
                          selected: _filterNewest,
                          onSelected: (v) {
                            setModalState(() => _filterNewest = v);
                          },
                        ),
                        FilterChip(
                          label: const Text('الأرخص'),
                          selected: _filterCheapest,
                          onSelected: (v) {
                            setModalState(() => _filterCheapest = v);
                          },
                        ),
                        FilterChip(
                          label: const Text('الأغلى'),
                          selected: _filterMostExpensive,
                          onSelected: (v) {
                            setModalState(() => _filterMostExpensive = v);
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          child: const Text('إعادة تعيين'),
                          onPressed: () {
                            setState(() {
                              _filterNewest = false;
                              _filterCheapest = false;
                              _filterMostExpensive = false;
                            });
                            Navigator.pop(context);
                          },
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF673AB7),
                          ),
                          child: const Text('تطبيق'),
                          onPressed: () {
                            // هنا استدعِ دالة تعيد تحميل بيانات المتجر بحسب الفلاتر
                            // مثال: _reloadStoreWithFilters();
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          titles[_index],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF2196F3),
                Color(0xFF673AB7),
              ],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
        ),

        actions: [
          // زر الفلترة في تبويب المتجر فقط
          if (_index == 0)
            IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.white),
              tooltip: 'فلترة المنتجات',
              onPressed: _openFilterSheet,
            ),

          // في تبويب المتجر فقط → أيقونة المبيعات / السلة
          if (_index == 0)
            IconButton(
              icon: const Icon(Icons.bar_chart, color: Colors.white),
              tooltip:
                  _role == 'customer' ? 'سلة المشتريات' : 'إدارة المبيعات',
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
              icon: const Icon(Icons.add, color: Colors.white),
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
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x332196F3),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: pages[_index],
        ),
      ),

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
