// Khai báo lớp FoodModel dùng để lưu thông tin món ăn
class FoodModel {
  final String maMon;
  final String tenMon;
  final String moTa;
  final double gia;
  final String hinhAnh;
  final String maDanhMuc;
  final int soLuongCon;
  final bool dangBan;

  // Hàm khởi tạo đối tượng FoodModel
  FoodModel({
    required this.maMon,
    required this.tenMon,
    required this.moTa,
    required this.gia,
    required this.hinhAnh,
    required this.maDanhMuc,
    required this.soLuongCon,
    this.dangBan = true,
  });

  //chuyển từ model thành map để lưu csdl
  Map<String, dynamic> toMap() {
    return {
      'maMon': maMon,
      'tenMon': tenMon,
      'moTa': moTa,
      'gia': gia,
      'hinhAnh': hinhAnh,
      'maDanhMuc': maDanhMuc,
      'soLuongCon': soLuongCon,
      'dangBan': dangBan,
    };
  }

  //chuyển tu map thanh model
  factory FoodModel.fromMap(Map<dynamic, dynamic> data) {
    return FoodModel(
      maMon: data['maMon']?.toString() ?? '',
      tenMon: data['tenMon']?.toString() ?? '',
      moTa: data['moTa']?.toString() ?? '',
      gia: (data['gia'] as num?)?.toDouble() ?? 0,
      hinhAnh: data['hinhAnh']?.toString() ?? '',
      maDanhMuc: data['maDanhMuc']?.toString() ?? '',
      soLuongCon: (data['soLuongCon'] as num?)?.toInt() ?? 0,
      dangBan: data['dangBan'] as bool? ?? true,
    );
  }

  //cho phép sửa 1 số giá trị
  FoodModel copyWith({
    String? tenMon,
    String? moTa,
    double? gia,
    String? hinhAnh,
    String? maDanhMuc,
    int? soLuongCon,
    bool? dangBan,
  }) {
    return FoodModel(
      maMon: maMon,
      tenMon: tenMon ?? this.tenMon,
      moTa: moTa ?? this.moTa,
      gia: gia ?? this.gia,
      hinhAnh: hinhAnh ?? this.hinhAnh,
      maDanhMuc: maDanhMuc ?? this.maDanhMuc,
      soLuongCon: soLuongCon ?? this.soLuongCon,
      dangBan: dangBan ?? this.dangBan,
    );
  }
}
