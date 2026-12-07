import '../models/user_model.dart';
import '../models/food_model.dart';
import '../models/category_model.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';
import 'firebase_service.dart';

class DatabaseService {
  final FirebaseService _firebase = FirebaseService();

  // ========== NGƯỜI DÙNG ==========
  Future<void> luuNguoiDung(UserModel u) async {
    await _firebase.themDuLieu(bang: 'nguoiDung', ma: u.uid, duLieu: u.toMap());
  }

  Future<UserModel?> layNguoiDung(String uid) async {
    final data = await _firebase.layDuLieu(bang: 'nguoiDung', ma: uid);
    if (data == null) return null;
    return UserModel.fromMap(data);
  }

  Future<void> capNhatNguoiDung(UserModel u) async {
    await _firebase.capNhatDuLieu(
      bang: 'nguoiDung',
      ma: u.uid,
      duLieu: u.toMap(),
    );
  }

  // ========== DANH MỤC ==========
  Future<void> themDanhMuc(CategoryModel dm) async {
    await _firebase.themDuLieu(
      bang: 'danhMuc',
      ma: dm.maDanhMuc,
      duLieu: dm.toMap(),
    );
  }

  Future<void> capNhatDanhMuc(CategoryModel dm) async {
    await _firebase.capNhatDuLieu(
      bang: 'danhMuc',
      ma: dm.maDanhMuc,
      duLieu: dm.toMap(),
    );
  }

  Future<void> xoaDanhMuc(String ma) async {
    await _firebase.xoaDuLieu(bang: 'danhMuc', ma: ma);
  }

  Future<List<CategoryModel>> layDanhSachDanhMuc() async {
    final data = await _firebase.layTatCaDuLieu('danhMuc');
    if (data == null) return [];
    return data.values
        .whereType<Map>()
        .map((e) => CategoryModel.fromMap(e))
        .toList();
  }

  /// Số món thuộc danh mục (để chặn xóa khi còn món)
  Future<int> demMonTheoDanhMuc(String maDanhMuc) async {
    final mon = await layDanhSachMonAn();
    return mon.where((m) => m.maDanhMuc == maDanhMuc).length;
  }

  // ========== MÓN ĂN ==========
  Future<void> themMonAn(FoodModel m) async {
    await _firebase.themDuLieu(bang: 'monAn', ma: m.maMon, duLieu: m.toMap());
  }

  Future<void> capNhatMonAn(FoodModel m) async {
    await _firebase.capNhatDuLieu(
      bang: 'monAn',
      ma: m.maMon,
      duLieu: m.toMap(),
    );
  }

  Future<void> xoaMonAn(String maMon) async {
    await _firebase.xoaDuLieu(bang: 'monAn', ma: maMon);
  }

  Future<FoodModel?> layMonAn(String maMon) async {
    final data = await _firebase.layDuLieu(bang: 'monAn', ma: maMon);
    if (data == null) return null;
    return FoodModel.fromMap(data);
  }

  Future<List<FoodModel>> layDanhSachMonAn() async {
    final data = await _firebase.layTatCaDuLieu('monAn');
    if (data == null) return [];
    return data.values
        .whereType<Map>()
        .map((e) => FoodModel.fromMap(e))
        .toList();
  }

  // ========== ĐƠN HÀNG ==========
  Future<void> themDonHang(
    OrderModel donHang,
    List<OrderItemModel> chiTiet,
  ) async {
    // Kiểm tra & trừ tồn kho
    for (final item in chiTiet) {
      final mon = await layMonAn(item.maMon);
      if (mon == null) {
        throw Exception('Món ${item.tenMon} không tồn tại');
      }
      if (!mon.dangBan) {
        throw Exception('Món ${item.tenMon} đã ngừng bán');
      }
      if (mon.soLuongCon < item.soLuong) {
        throw Exception(
          'Món ${item.tenMon} chỉ còn ${mon.soLuongCon} suất',
        );
      }
    }

    for (final item in chiTiet) {
      final mon = await layMonAn(item.maMon);
      if (mon == null) continue;
      await capNhatMonAn(
        mon.copyWith(soLuongCon: mon.soLuongCon - item.soLuong),
      );
    }

    await _firebase.themDuLieu(
      bang: 'donHang',
      ma: donHang.maDonHang,
      duLieu: donHang.toMap(),
    );

    for (int i = 0; i < chiTiet.length; i++) {
      final mon = chiTiet[i];
      await _firebase.themDuLieu(
        bang: 'chiTietDonHang',
        ma: '${donHang.maDonHang}_$i',
        duLieu: {
          'maDonHang': donHang.maDonHang,
          ...mon.toMap(),
        },
      );
    }
  }

  Future<List<OrderModel>> layDanhSachDonHang() async {
    final data = await _firebase.layTatCaDuLieu('donHang');
    if (data == null) return [];
    final list = data.values
        .whereType<Map>()
        .map((e) => OrderModel.fromMap(e))
        .toList();
    list.sort((a, b) => b.ngayDat.compareTo(a.ngayDat));
    return list;
  }

  Future<List<OrderModel>> layDonHangTheoUid(String uid) async {
    final all = await layDanhSachDonHang();
    return all.where((d) => d.uidSinhVien == uid).toList();
  }

  Future<OrderModel?> layDonHang(String ma) async {
    final data = await _firebase.layDuLieu(bang: 'donHang', ma: ma);
    if (data == null) return null;
    return OrderModel.fromMap(data);
  }

  Future<List<OrderItemModel>> layChiTietDonHang(String maDonHang) async {
    final data = await _firebase.layTatCaDuLieu('chiTietDonHang');
    if (data == null) return [];
    return data.values
        .whereType<Map>()
        .where((e) => e['maDonHang']?.toString() == maDonHang)
        .map((e) => OrderItemModel.fromMap(e))
        .toList();
  }

  Future<void> capNhatTrangThaiDonHang({
    required String maDonHang,
    required String trangThai,
  }) async {
    await _firebase.capNhatDuLieu(
      bang: 'donHang',
      ma: maDonHang,
      duLieu: {'trangThai': trangThai},
    );
  }

  Future<void> capNhatThanhToan({
    required String maDonHang,
    required String trangThaiThanhToan,
  }) async {
    await _firebase.capNhatDuLieu(
      bang: 'donHang',
      ma: maDonHang,
      duLieu: {'trangThaiThanhToan': trangThaiThanhToan},
    );
  }

  /// Hoàn tồn kho khi hủy đơn (nếu đơn chưa hoàn thành)
  Future<void> huyDonVaHoanKho(String maDonHang) async {
    final chiTiet = await layChiTietDonHang(maDonHang);
    for (final item in chiTiet) {
      final mon = await layMonAn(item.maMon);
      if (mon == null) continue;
      await capNhatMonAn(
        mon.copyWith(soLuongCon: mon.soLuongCon + item.soLuong),
      );
    }
    await capNhatTrangThaiDonHang(
      maDonHang: maDonHang,
      trangThai: 'DaHuy',
    );
  }
}
