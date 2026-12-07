
import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';
import '../../utils/order_status.dart';
import '../../widgets/order_status_stepper.dart';

// Khai báo màn hình theo dõi đơn hàng.
class OrderTrackingScreen extends StatefulWidget {
  // Nhận thông tin đơn hàng được truyền từ màn hình trước.
  final OrderModel donHang;

  const OrderTrackingScreen({super.key, required this.donHang});
  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  // Khởi tạo dịch vụ dữ liệu và các biến lưu thông tin đơn hàng.
  final _db = DatabaseService();
  late OrderModel order;
  List<OrderItemModel> items = [];
  bool loading = true;

  // Khởi tạo dữ liệu ban đầu và tải lại thông tin đơn hàng.
  @override
  void initState() {
    super.initState();
    order = widget.donHang;
    reload();
  }

  // Lấy thông tin đơn hàng và danh sách món ăn từ Firebase.
  Future<void> reload() async {
    // Bật trạng thái tải dữ liệu.
    setState(() => loading = true);
    try {
      // Lấy thông tin chung và chi tiết món ăn theo mã đơn hàng.
      final o = await _db.layDonHang(widget.donHang.maDonHang);
      final it = await _db.layChiTietDonHang(widget.donHang.maDonHang);

      // Kiểm tra màn hình còn tồn tại trước khi cập nhật dữ liệu.
      if (!mounted) return;
      setState(() {
        if (o != null) order = o;
        items = it;
        loading = false;
      });
    } catch (_) {
      // Tắt trạng thái tải nếu xảy ra lỗi.
      if (mounted) setState(() => loading = false);
    }
  }

  // Xây dựng giao diện theo dõi đơn hàng.
  @override
  Widget build(BuildContext context) {
    // Lấy màu sắc tương ứng với trạng thái đơn hàng.
    final c = OrderStatusHelper.mau(order.trangThai);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theo dõi đơn hàng'),
        // Nút tải lại thông tin đơn hàng.
        actions: [IconButton(onPressed: reload, icon: const Icon(Icons.refresh))],
      ),

      // Hiển thị vòng xoay trong lúc tải dữ liệu.
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Hiển thị mã đơn hàng, trạng thái và thông tin thanh toán.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.maDonHang,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mauChuDao)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                    child: Text(OrderStatusHelper.ten(order.trangThai),
                        style: TextStyle(color: c, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 8),
                  Text('Đặt lúc: ${order.ngayDat}', style: const TextStyle(color: Colors.grey)),
                  Text(
                    'Thanh toán: ${order.phuongThucThanhToan == 'TienMat' ? 'Tiền mặt' : 'Chuyển khoản'} · ${OrderStatusHelper.tenThanhToan(order.trangThaiThanhToan)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Hiển thị tiến trình xử lý đơn hàng.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tiến trình', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  OrderStatusStepper(trangThai: order.trangThai),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Hiển thị danh sách món ăn đã đặt và tổng tiền.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Món đã đặt', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  // Kiểm tra danh sách món ăn trước khi hiển thị.
                  if (items.isEmpty)
                    const Text('Không có chi tiết món', style: TextStyle(color: Colors.grey))
                  else
                    ...items.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(child: Text('${e.tenMon} x${e.soLuong}')),
                          Text(FormatCurrency.dinhDangTien(e.thanhTien)),
                        ],
                      ),
                    )),
                  const Divider(),

                  // Hiển thị tổng tiền của đơn hàng.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tổng tiền', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(FormatCurrency.dinhDangTien(order.tongTien),
                          style: const TextStyle(
                              color: AppColors.mauGiaTien, fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),

                  // Hiển thị ghi chú nếu sinh viên có nhập.
                  if (order.ghiChu.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Ghi chú: ${order.ghiChu}'),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
