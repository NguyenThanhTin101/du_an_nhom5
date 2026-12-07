import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bai1/main.dart'; // đổi bai1 nếu tên package khác
import 'package:bai1/providers/cart_provider.dart';
import 'package:bai1/providers/user_provider.dart';
import 'package:bai1/screens/splash_screen.dart';

void main() {
  testWidgets('Smart Campus Canteen khởi tạo được với Provider',
          (WidgetTester tester) async {
        // Bọc MultiProvider giống main() thật
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => CartProvider()),
              ChangeNotifierProvider(create: (_) => UserProvider()),
            ],
            child: const SmartCampusCanteen(),
          ),
        );

        // App đã build
        expect(find.byType(SmartCampusCanteen), findsOneWidget);
        expect(find.byType(MaterialApp), findsOneWidget);

        // Splash đang hiện (chưa cần chờ Firebase)
        expect(find.byType(SplashScreen), findsOneWidget);
        expect(find.text('Smart Campus Canteen'), findsOneWidget);
        expect(find.text('Đang tải ứng dụng...'), findsOneWidget);

        // Chỉ pump 1 frame, không pumpAndSettle lâu
        // (tránh treo vì Firebase/Auth trong test)
        await tester.pump();
      });

  testWidgets('CartProvider hoạt động cơ bản', (WidgetTester tester) async {
    final cart = CartProvider();
    expect(cart.gioHangTrong, isTrue);
    expect(cart.tongSoLuong, 0);
    expect(cart.tongTien, 0);
  });
}