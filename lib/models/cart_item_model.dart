import 'food_model.dart';

class CartItemModel {
  final FoodModel monAn;
  int soLuong;

  CartItemModel({
    required this.monAn,
    this.soLuong = 1,
  });

  double get thanhTien => monAn.gia * soLuong;

  void tangSoLuong() {
    if (soLuong < monAn.soLuongCon) {
      soLuong++;
    }
  }

  void giamSoLuong() {
    if (soLuong > 1) soLuong--;
  }

  Map<String, dynamic> toMap() {
    return {
      'maMon': monAn.maMon,
      'tenMon': monAn.tenMon,
      'gia': monAn.gia,
      'hinhAnh': monAn.hinhAnh,
      'soLuong': soLuong,
      'thanhTien': thanhTien,
    };
  }
}
