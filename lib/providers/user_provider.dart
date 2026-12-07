import 'package:flutter/material.dart';
import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _nguoiDung;

  UserModel? get nguoiDung => _nguoiDung;
  bool get daDangNhap => _nguoiDung != null;
  String get hoTen => _nguoiDung?.hoTen ?? '';
  String get email => _nguoiDung?.email ?? '';
  String get vaiTro => _nguoiDung?.vaiTro ?? '';
  bool get laSinhVien => _nguoiDung?.vaiTro == 'Sinh viên';
  bool get laCanTin => _nguoiDung?.vaiTro == 'Căn-tin';

  void capNhatNguoiDung(UserModel u) {
    _nguoiDung = u;
    notifyListeners();
  }

  void xoaNguoiDung() {
    _nguoiDung = null;
    notifyListeners();
  }
}
