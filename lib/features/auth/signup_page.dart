import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../shared/services/auth_service.dart';
import '../../shared/services/database_service.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = false;

  final _authService = AuthService();
  final _dbService = DatabaseService();

  // 0 = customer, 1 = vendor, 2 = company
  int _selectedAccountTypeIndex = 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final name = _nameCtrl.text.trim();
      final email = _emailCtrl.text.trim();
      final password = _passwordCtrl.text.trim();

      // إنشاء المستخدم في Firebase Auth
      final User? user = await _authService.signUp(
        email: email,
        password: password,
      );

      if (user == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل إنشاء الحساب')),
        );
        return;
      }

      // تجهيز بيانات المستخدم لـ Realtime Database
      final userData = {
        'uid': user.uid,
        'name': name,
        'email': email,
        'accountTypeIndex': _selectedAccountTypeIndex, // 0/1/2
        'createdAt': ServerValue.timestamp,
      };

      // حفظ المستخدم تحت /users/$uid
      await _dbService.saveUser(userId: user.uid, data: userData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إنشاء الحساب بنجاح')),
      );

      // ارجع للصفحة السابقة أو انتقل للصفحة الرئيسية حسب منطقك
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      String msg = 'فشل إنشاء الحساب';

      if (e.code == 'email-already-in-use') {
        msg = 'البريد الإلكتروني مستخدم بالفعل';
      } else if (e.code == 'weak-password') {
        msg = 'كلمة المرور ضعيفة، اختر كلمة أقوى';
      } else if (e.code == 'invalid-email') {
        msg = 'صيغة البريد الإلكتروني غير صحيحة';
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ غير متوقع: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'الاسم'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'أدخل الاسم' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'أدخل البريد الإلكتروني';
                  }
                  if (!v.contains('@') || !v.contains('.')) {
                    return 'أدخل بريدًا إلكترونيًا صالحًا';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordCtrl,
                decoration: const InputDecoration(labelText: 'كلمة المرور'),
                obscureText: true,
                validator: (v) {
                  if (v == null || v.length < 6) {
                    return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // اختيار نوع الحساب
              const Text(
                'نوع الحساب',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: _selectedAccountTypeIndex,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 0,
                    child: Text('عميل'),
                  ),
                  DropdownMenuItem(
                    value: 1,
                    child: Text('تاجر'),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text('شركة'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedAccountTypeIndex = value;
                  });
                },
              ),

              const SizedBox(height: 24),
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _signup,
                        child: const Text('إنشاء حساب'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
