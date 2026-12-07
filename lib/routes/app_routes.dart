import 'package:flutter/material.dart';

import '../screens/splash_screen.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/student/home_screen.dart';
import '../screens/student/cart_screen.dart';
import '../screens/student/checkout_screen.dart';
import '../screens/student/order_history_screen.dart';
import '../screens/student/account_screen.dart';
import '../screens/canteen/canteen_dashboard_screen.dart';
import '../screens/canteen/canteen_food_screen.dart';
import '../screens/canteen/canteen_category_screen.dart';
import '../screens/canteen/canteen_order_screen.dart';
import '../screens/canteen/canteen_revenue_screen.dart';
import '../screens/canteen/canteen_account_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const dangNhap = '/dang-nhap';

  static const svHome = '/sinh-vien';
  static const svGioHang = '/gio-hang';
  static const svThanhToan = '/thanh-toan';
  static const svLichSu = '/lich-su-don-hang';
  static const svTaiKhoan = '/tai-khoan-sv';

  static const ctDashboard = '/quan-ly-can-tin';
  static const ctMonAn = '/quan-ly-mon-an';
  static const ctDanhMuc = '/quan-ly-danh-muc';
  static const ctDonHang = '/quan-ly-don-hang';
  static const ctDoanhThu = '/thong-ke-doanh-thu';
  static const ctTaiKhoan = '/tai-khoan-ct';

  static Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    dangNhap: (_) => const AuthScreen(),
    svHome: (_) => const HomeScreen(),
    svGioHang: (_) => const CartScreen(),
    svThanhToan: (_) => const CheckoutScreen(),
    svLichSu: (_) => const OrderHistoryScreen(),
    svTaiKhoan: (_) => const StudentAccountScreen(),
    ctDashboard: (_) => const CanteenDashboardScreen(),
    ctMonAn: (_) => const CanteenFoodScreen(),
    ctDanhMuc: (_) => const CanteenCategoryScreen(),
    ctDonHang: (_) => const CanteenOrderScreen(),
    ctDoanhThu: (_) => const CanteenRevenueScreen(),
    ctTaiKhoan: (_) => const CanteenAccountScreen(),
  };
}
