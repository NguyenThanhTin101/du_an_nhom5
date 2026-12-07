// Khai báo lớp OrderItemModel dùng để lưu thông tin
// chi tiết của từng món ăn trong một đơn hàng
class OrderItemModel {
  final String maMon;
  final String tenMon;
  final double gia;
  final int soLuong;
  final String hinhAnh;

  OrderItemModel({
    required this.maMon,
    required this.tenMon,
    required this.gia,
    required this.soLuong,
    this.hinhAnh = '',
  });

  //tính tien
  double get thanhTien => gia * soLuong;

  // Hàm chuyển đối tượng OrderItemModel thành Map
  Map<String, dynamic> toMap() {
    return {
      'maMon': maMon,
      'tenMon': tenMon,
      'gia': gia,
      'soLuong': soLuong,
      'hinhAnh': hinhAnh,
      'thanhTien': thanhTien,
    };
  }

  // Hàm khởi tạo factory dùng để chuyển dữ liệu Map thành OrderItemModel
  factory OrderItemModel.fromMap(Map<dynamic, dynamic> data) {
    return OrderItemModel(
      maMon: data['maMon']?.toString() ?? '',
      tenMon: data['tenMon']?.toString() ?? '',
      gia: (data['gia'] as num?)?.toDouble() ?? 0,
      soLuong: (data['soLuong'] as num?)?.toInt() ?? 0,
      hinhAnh: data['hinhAnh']?.toString() ?? '',
    );
  }
}
