// Khai báo lớp OrderModel dùng để lưu thông tin tổng thể của một đơn hàng
class OrderModel {
  final String maDonHang;
  final String uidSinhVien;
  final String tenSinhVien;
  final String ngayDat;
  final double tongTien;
  final String trangThai;
  /// ChoXacNhan | DaXacNhan | DangChuanBi | SanSang | DaHoanThanh | DaHuy
  final String phuongThucThanhToan;
  /// TienMat | ChuyenKhoan
  final String trangThaiThanhToan;
  /// ChuaThanhToan | DaThanhToan
  final String ghiChu;

  //khỏi tạo đối tượng v gán giá trị
  OrderModel({
    required this.maDonHang,
    required this.uidSinhVien,
    required this.tenSinhVien,
    required this.ngayDat,
    required this.tongTien,
    this.trangThai = 'ChoXacNhan',
    required this.phuongThucThanhToan,
    this.trangThaiThanhToan = 'ChuaThanhToan',
    this.ghiChu = '',
  });

  //chuyêển ối tượng thành map
  Map<String, dynamic> toMap() {
    return {
      'maDonHang': maDonHang,
      'uidSinhVien': uidSinhVien,
      'tenSinhVien': tenSinhVien,
      'ngayDat': ngayDat,
      'tongTien': tongTien,
      'trangThai': trangThai,
      'phuongThucThanhToan': phuongThucThanhToan,
      'trangThaiThanhToan': trangThaiThanhToan,
      'ghiChu': ghiChu,
    };
  }

  //lấy dữ liệu từ csdl v tạo đơn hàng
  factory OrderModel.fromMap(Map<dynamic, dynamic> data) {
    return OrderModel(
      maDonHang: data['maDonHang']?.toString() ?? '',
      uidSinhVien: data['uidSinhVien']?.toString() ?? '',
      tenSinhVien: data['tenSinhVien']?.toString() ?? '',
      ngayDat: data['ngayDat']?.toString() ?? '',
      tongTien: (data['tongTien'] as num?)?.toDouble() ?? 0,
      trangThai: data['trangThai']?.toString() ?? 'ChoXacNhan',
      phuongThucThanhToan: data['phuongThucThanhToan']?.toString() ?? 'TienMat',
      trangThaiThanhToan:
          data['trangThaiThanhToan']?.toString() ?? 'ChuaThanhToan',
      ghiChu: data['ghiChu']?.toString() ?? '',
    );
  }
}
