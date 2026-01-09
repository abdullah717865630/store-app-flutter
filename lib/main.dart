import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'firebase_options.dart';
import 'shared/models/cart_item.dart';
import 'features/splash/splash_page.dart';
import 'features/home/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseDatabase.instance.setPersistenceEnabled(true);
  FirebaseDatabase.instance.ref('products').keepSynced(true);

  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(CartItemAdapter());
  }

  await Hive.openBox('authBox');
  await Hive.openBox<CartItem>('cartBox');
  await Hive.openBox('productsBox');

  final authBox = Hive.box('authBox');
  final String? uid = authBox.get('uid') as String?;

  runApp(MyApp(initialUid: uid));
}

class MyApp extends StatelessWidget {
  final String? initialUid;

  const MyApp({super.key, this.initialUid});

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = initialUid != null;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Store App',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      // لو المستخدم قديم → مباشرة HomePage
      // لو جديد → Splashscreen (ومنها يروح Onboarding ثم Login)
      home: isLoggedIn ? const HomePage() : const Splashscreen(),
    );
  }
}
