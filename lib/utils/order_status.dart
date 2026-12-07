import 'package:flutter/material.dart';

class OrderStatusHelper {
  static String ten(String code) {
    switch (code) {
      case 'ChoXacNhan':
        return 'Chờ xác nhận';
      case 'DaXacNhan':
        return 'Đã xác nhận';
      case 'DangChuanBi':
        return 'Đang chuẩn bị';
      case 'SanSang':
        return 'Sẵn sàng';
      case 'DaHoanThanh':
        return 'Đã hoàn thành';
      case 'DaHuy':
        return 'Đã hủy';
      default:
        return 'Không xác định';
    }
  }

  static Color mau(String code) {
    switch (code) {
      case 'ChoXacNhan':
        return Colors.orange;
      case 'DaXacNhan':
        return Colors.blue;
      case 'DangChuanBi':
        return Colors.deepPurple;
      case 'SanSang':
        return Colors.teal;
      case 'DaHoanThanh':
        return Colors.green;
      case 'DaHuy':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static String tenThanhToan(String code) {
    switch (code) {
      case 'DaThanhToan':
        return 'Đã thanh toán';
      case 'ChuaThanhToan':
        return 'Chưa thanh toán';
      default:
        return code;
    }
  }
}
