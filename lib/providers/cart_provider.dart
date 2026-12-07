import 'package:flutter/material.dart';
import '../models/food_model.dart';
import '../models/cart_item_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];

  List<CartItemModel> get danhSachGioHang => List.unmodifiable(_items);

  int get tongSoLuong {
    int t = 0;
    for (final i in _items) {
      t += i.soLuong;
    }
    return t;
  }

  double get tongTien {
    double t = 0;
    for (final i in _items) {
      t += i.thanhTien;
    }
    return t;
  }

  bool get gioHangTrong => _items.isEmpty;

  String? themMonAn(FoodModel mon, {int soLuong = 1}) {
    if (!mon.dangBan) return 'Món đã ngừng bán';
    if (mon.soLuongCon <= 0) return 'Món đã hết hàng';

    final idx = _items.indexWhere((e) => e.monAn.maMon == mon.maMon);
    if (idx >= 0) {
      final moi = _items[idx].soLuong + soLuong;
      if (moi > mon.soLuongCon) {
        return 'Chỉ còn ${mon.soLuongCon} suất';
      }
      _items[idx].soLuong = moi;
    } else {
      if (soLuong > mon.soLuongCon) {
        return 'Chỉ còn ${mon.soLuongCon} suất';
      }
      _items.add(CartItemModel(monAn: mon, soLuong: soLuong));
    }
    notifyListeners();
    return null;
  }

  String? tangSoLuong(String maMon) {
    final idx = _items.indexWhere((e) => e.monAn.maMon == maMon);
    if (idx < 0) return null;
    final item = _items[idx];
    if (item.soLuong >= item.monAn.soLuongCon) {
      return 'Chỉ còn ${item.monAn.soLuongCon} suất';
    }
    item.tangSoLuong();
    notifyListeners();
    return null;
  }

  void giamSoLuong(String maMon) {
    final idx = _items.indexWhere((e) => e.monAn.maMon == maMon);
    if (idx < 0) return;
    if (_items[idx].soLuong > 1) {
      _items[idx].giamSoLuong();
    } else {
      _items.removeAt(idx);
    }
    notifyListeners();
  }

  void xoaMonAn(String maMon) {
    _items.removeWhere((e) => e.monAn.maMon == maMon);
    notifyListeners();
  }

  void xoaGioHang() {
    _items.clear();
    notifyListeners();
  }
}
