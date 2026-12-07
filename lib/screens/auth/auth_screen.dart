import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool showPass = false;
  bool loading = false;
  String role = 'Sinh viên';

  final _auth = AuthService();
  final _db = DatabaseService();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final nameCtrl = TextEditingController();

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    nameCtrl.dispose();
    super.dispose();
  }

  void _msg(String t, {bool err = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t),
        backgroundColor: err ? Colors.red : AppColors.mauChuDao,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _mapErr(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email không hợp lệ';
      case 'user-not-found':
        return 'Tài khoản không tồn tại';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không đúng';
      case 'email-already-in-use':
        return 'Email đã được đăng ký';
      case 'weak-password':
        return 'Mật khẩu quá yếu (tối thiểu 6 ký tự)';
      case 'network-request-failed':
        return 'Không có kết nối mạng';
      default:
        return e.message ?? 'Xác thực thất bại';
    }
  }

  Future<void> _submit() async {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text;
    final name = nameCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      _msg('Nhập đầy đủ email và mật khẩu', err: true);
      return;
    }
    if (!isLogin && name.isEmpty) {
      _msg('Nhập họ tên', err: true);
      return;
    }
    if (pass.length < 6) {
      _msg('Mật khẩu tối thiểu 6 ký tự', err: true);
      return;
    }

    setState(() => loading = true);
    try {
      if (isLogin) {
        final cred = await _auth.dangNhap(email: email, matKhau: pass);
        final profile = await _db.layNguoiDung(cred.user!.uid);
        if (profile == null) {
          await _auth.dangXuat();
          _msg('Không tìm thấy hồ sơ người dùng', err: true);
          return;
        }
        if (!mounted) return;
        context.read<UserProvider>().capNhatNguoiDung(profile);
        if (profile.vaiTro == 'Sinh viên') {
          Navigator.pushReplacementNamed(context, AppRoutes.svHome);
        } else if (profile.vaiTro == 'Căn-tin') {
          Navigator.pushReplacementNamed(context, AppRoutes.ctDashboard);
        } else {
          await _auth.dangXuat();
          _msg('Vai trò không hợp lệ', err: true);
        }
      } else {
        final cred = await _auth.dangKy(email: email, matKhau: pass);
        final profile = UserModel(
          uid: cred.user!.uid,
          hoTen: name,
          email: email,
          vaiTro: role,
          ngayTao: DateTime.now().toIso8601String(),
        );
        await _db.luuNguoiDung(profile);
        await _auth.dangXuat();
        _msg('Đăng ký thành công! Vui lòng đăng nhập.');
        setState(() {
          isLogin = true;
          nameCtrl.clear();
          passCtrl.clear();
        });
      }
    } on FirebaseAuthException catch (e) {
      _msg(_mapErr(e), err: true);
    } catch (e) {
      _msg('Lỗi: $e', err: true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mauNen,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.restaurant, size: 64, color: AppColors.mauChuDao),
                const SizedBox(height: 12),
                const Text('Smart Campus Canteen',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.mauChuDao)),
                const SizedBox(height: 6),
                Text(isLogin ? 'Đăng nhập để tiếp tục' : 'Tạo tài khoản mới',
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isLogin) ...[
                        const Text('Vai trò', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: role,
                          items: const [
                            DropdownMenuItem(value: 'Sinh viên', child: Text('Sinh viên')),
                            DropdownMenuItem(value: 'Căn-tin', child: Text('Nhân viên căn-tin')),
                          ],
                          onChanged: loading ? null : (v) => setState(() => role = v!),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            prefixIcon: const Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: nameCtrl,
                          enabled: !loading,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: 'Họ và tên',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: emailCtrl,
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: passCtrl,
                        enabled: !loading,
                        obscureText: !showPass,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(showPass ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => showPass = !showPass),
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.mauChuDao,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5))
                              : Text(isLogin ? 'Đăng nhập' : 'Đăng ký',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(isLogin ? 'Chưa có tài khoản? ' : 'Đã có tài khoản? '),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () => setState(() {
                                isLogin = !isLogin;
                                nameCtrl.clear();
                              }),
                      child: Text(
                        isLogin ? 'Đăng ký' : 'Đăng nhập',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: AppColors.mauChuDao),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
