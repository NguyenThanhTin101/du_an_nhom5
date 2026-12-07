class UserModel {
  final String uid;
  final String hoTen;
  final String email;
  final String vaiTro; // 'Sinh viên' | 'Căn-tin'
  final String ngayTao;
  final String soDienThoai;

  UserModel({
    required this.uid,
    required this.hoTen,
    required this.email,
    required this.vaiTro,
    required this.ngayTao,
    this.soDienThoai = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'hoTen': hoTen,
      'email': email,
      'vaiTro': vaiTro,
      'ngayTao': ngayTao,
      'soDienThoai': soDienThoai,
    };
  }

  factory UserModel.fromMap(Map<dynamic, dynamic> data) {
    return UserModel(
      uid: data['uid']?.toString() ?? '',
      hoTen: data['hoTen']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      vaiTro: data['vaiTro']?.toString() ?? '',
      ngayTao: data['ngayTao']?.toString() ?? '',
      soDienThoai: data['soDienThoai']?.toString() ?? '',
    );
  }

  UserModel copyWith({
    String? hoTen,
    String? soDienThoai,
  }) {
    return UserModel(
      uid: uid,
      hoTen: hoTen ?? this.hoTen,
      email: email,
      vaiTro: vaiTro,
      ngayTao: ngayTao,
      soDienThoai: soDienThoai ?? this.soDienThoai,
    );
  }
}
