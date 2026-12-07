import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../providers/user_provider.dart';
import '../models/user_model.dart';
import '../utils/app_colors.dart';
import '../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _auth = AuthService();
  final _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    try {
      final User? user = _auth.nguoiDungHienTai;
      if (user != null) {
        final UserModel? profile = await _db.layNguoiDung(user.uid);
        if (profile != null && mounted) {
          context.read<UserProvider>().capNhatNguoiDung(profile);
          if (profile.vaiTro == 'Sinh viên') {
            Navigator.pushReplacementNamed(context, AppRoutes.svHome);
            return;
          }
          if (profile.vaiTro == 'Căn-tin') {
            Navigator.pushReplacementNamed(context, AppRoutes.ctDashboard);
            return;
          }
        }
        await _auth.dangXuat();
      }
    } catch (_) {}
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.dangNhap);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mauChuDao,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.restaurant, size: 64, color: AppColors.mauChuDao),
            ),
            const SizedBox(height: 24),
            const Text(
              'Smart Campus Canteen',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Đặt món nhanh – Nhận món tiện lợi',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
