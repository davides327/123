import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/yards_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/coupon_provider.dart';
import 'providers/membership_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/main_screen.dart';
import 'screens/web_main_screen.dart';
import 'screens/admin_main_screen.dart';
import 'screens/owner_main_screen.dart';
import 'utils/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => YardsProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => CouponProvider()),
        ChangeNotifierProvider(create: (_) => MembershipProvider()),
      ],
      child: MaterialApp(
        title: '伴隐小院 - 伴隐生态构建者',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: kIsWeb ? const WebMainScreen() : const SplashScreen(),
        routes: {
          '/main': (context) => const MainScreen(),
          '/web': (context) => const WebMainScreen(),
          '/admin': (context) => const AdminMainScreen(),
          '/owner': (context) => const OwnerMainScreen(),
        },
        onGenerateRoute: (settings) {
          // 处理带参数的路由
          switch (settings.name) {
            case '/admin/yards':
              return MaterialPageRoute(builder: (_) => const AdminMainScreen(initialIndex: 1));
            case '/admin/products':
              return MaterialPageRoute(builder: (_) => const AdminMainScreen(initialIndex: 4));
            case '/admin/bookings':
              return MaterialPageRoute(builder: (_) => const AdminMainScreen(initialIndex: 2));
            case '/admin/users':
              return MaterialPageRoute(builder: (_) => const AdminMainScreen(initialIndex: 3));
            case '/admin/members':
              return MaterialPageRoute(builder: (_) => const AdminMainScreen(initialIndex: 5));
            case '/admin/withdrawals':
              return MaterialPageRoute(builder: (_) => const AdminMainScreen(initialIndex: 6));
            case '/admin/shopping-gold':
              return MaterialPageRoute(builder: (_) => const AdminMainScreen(initialIndex: 7));
            default:
              return null;
          }
        },
      ),
    );
  }
}
