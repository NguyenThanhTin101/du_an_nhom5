
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

// Khai báo widget hiển thị tiến trình trạng thái đơn hàng.
class OrderStatusStepper extends StatelessWidget {
  final String trangThai;

  const OrderStatusStepper({super.key, required this.trangThai});

  // Danh sách các bước xử lý đơn hàng theo thứ tự.
  static const _buoc = [
    'Chờ xác nhận',
    'Đã xác nhận',
    'Đang chuẩn bị',
    'Sẵn sàng',
    'Hoàn thành',
  ];

  // Xác định vị trí hiện tại dựa trên trạng thái đơn hàng.
  int get _viTri {
    switch (trangThai) {
      case 'ChoXacNhan':
        return 0;
      case 'DaXacNhan':
        return 1;
      case 'DangChuanBi':
        return 2;
      case 'SanSang':
        return 3;
      case 'DaHoanThanh':
        return 4;
      default:
        return -1;
    }
  }

  // Xây dựng giao diện hiển thị tiến trình đơn hàng.
  @override
  Widget build(BuildContext context) {
    // Hiển thị thông báo riêng nếu đơn hàng đã bị hủy.
    if (trangThai == 'DaHuy') {
      return const Row(
        children: [
          Icon(Icons.cancel, color: AppColors.mauLoi),
          SizedBox(width: 8),
          Text('Đơn hàng đã bị hủy',
              style: TextStyle(color: AppColors.mauLoi, fontWeight: FontWeight.bold)),
        ],
      );
    }

    // Lấy vị trí hiện tại và kiểm tra trạng thái có hợp lệ không.
    final vt = _viTri;
    if (vt < 0) return const Text('Không xác định');

    // Tạo danh sách các bước và xác định bước đã hoàn thành.
    return Column(
      children: List.generate(_buoc.length, (i) {
        final done = i <= vt;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hiển thị biểu tượng và đường nối giữa các bước.
            Column(
              children: [
                Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? AppColors.mauChuDao : Colors.grey,
                  size: 22,
                ),
                if (i < _buoc.length - 1)
                  Container(
                    width: 2,
                    height: 22,
                    color: i < vt ? AppColors.mauChuDao : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 10),

            // Hiển thị tên bước với kiểu chữ tùy theo trạng thái.
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _buoc[i],
                style: TextStyle(
                  fontWeight: done ? FontWeight.bold : FontWeight.normal,
                  color: done ? AppColors.mauChuChinh : Colors.grey,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
