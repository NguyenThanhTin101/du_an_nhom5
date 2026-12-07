import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get nguoiDungHienTai => _auth.currentUser;

  Stream<User?> get trangThaiDangNhap => _auth.authStateChanges();

  Future<UserCredential> dangKy({
    required String email,
    required String matKhau,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: matKhau,
    );
  }

  Future<UserCredential> dangNhap({
    required String email,
    required String matKhau,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: matKhau,
    );
  }

  Future<void> dangXuat() async {
    await _auth.signOut();
  }

  Future<void> quenMatKhau(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }
}
