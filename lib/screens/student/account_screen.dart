import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';

class StudentAccountScreen extends StatefulWidget {
  const StudentAccountScreen({super.key});
  @override
  State<StudentAccountScreen> createState() => _StudentAccountScreenState();
}

class _StudentAccountScreenState extends State<StudentAccountScreen> {
  final _db = DatabaseService();
  bool saving = false;

  Future<void> editProfile() async {
    final user = context.read<UserProvider>().nguoiDung;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.hoTen);
    final phoneCtrl = TextEditingController(text: user.soDienThoai);

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cập nhật thông tin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Họ tên')),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Số điện thoại')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => saving = true);
    try {
      final updated = user.copyWith(hoTen: nameCtrl.text.trim(), soDienThoai: phoneCtrl.text.trim());
      await _db.capNhatNguoiDung(updated);
      if (!mounted) return;
      context.read<UserProvider>().capNhatNguoiDung(updated);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật'), backgroundColor: Colors.green));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> logout() async {
    await AuthService().dangXuat();
    if (!mounted) return;
    context.read<UserProvider>().xoaNguoiDung();
    context.read<CartProvider>().xoaGioHang();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.dangNhap, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<UserProvider>().nguoiDung;
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: u == null
          ? const Center(child: Text('Chưa đăng nhập'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFFE3F2FD),
                    child: Text(u.hoTen.isNotEmpty ? u.hoTen[0].toUpperCase() : 'S',
                        style: const TextStyle(fontSize: 28, color: AppColors.mauChuDao, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(title: const Text('Họ tên'), subtitle: Text(u.hoTen)),
                      ListTile(title: const Text('Email'), subtitle: Text(u.email)),
                      ListTile(title: const Text('Vai trò'), subtitle: Text(u.vaiTro)),
                      ListTile(
                        title: const Text('Số điện thoại'),
                        subtitle: Text(u.soDienThoai.isEmpty ? 'Chưa cập nhật' : u.soDienThoai),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: saving ? null : editProfile,
                  icon: const Icon(Icons.edit),
                  label: const Text('Cập nhật thông tin'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.mauChuDao, foregroundColor: Colors.white),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: logout,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
    );
  }
}
