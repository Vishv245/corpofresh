import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'providers/cart_provider.dart';

// Screens
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/user/main_navigation.dart';
import 'screens/user/restaurant_screen.dart';
import 'screens/user/cart_screen.dart';
import 'screens/payment_method_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_success_screen.dart';

// Role Panels
import 'screens/admin/admin_dashboard.dart';
import 'screens/chef/chef_panel.dart';
import 'screens/%20staff/staff_panel.dart';


import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService().initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Corpofresh',
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/forgot_password': (context) => const ForgotPasswordScreen(),
          '/home': (context) => const MainNavigation(),
          '/restaurant': (context) => const RestaurantScreen(),
          '/cart': (context) => const CartScreen(),
          '/payment_method': (context) => const PaymentMethodScreen(),
          
          // Role Routes
          '/admin': (context) => const AdminDashboard(),
          '/chef': (context) => const ChefPanel(),
          '/staff': (context) => const StaffPanel(),

        },
        onGenerateRoute: (settings) {
          if (settings.name == '/checkout') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => CheckoutScreen(
                totalAmount: args['totalAmount'],
                paymentMethod: args['paymentMethod'],
              ),
            );
          }
          if (settings.name == '/order_success') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => OrderSuccessScreen(
                paymentId: args['paymentId'],
                orderId: args['orderId'],
                amount: args['amount'],
                isCod: args['isCod'],
              ),
            );
          }
          return null;
        },
      ),
    );
  }
}
