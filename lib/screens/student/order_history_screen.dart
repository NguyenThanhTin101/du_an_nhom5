
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/user_provider.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';
import '../../utils/order_status.dart';
import 'order_tracking_screen.dart';

// Khai báo màn hình lịch sử đơn hàng của sinh viên.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  // Khởi tạo dịch vụ dữ liệu và các biến lưu trạng thái màn hình.
  final _db = DatabaseService();
  List<OrderModel> orders = [];
  bool loading = true;
  String? error;

  // Tự động tải lịch sử đơn hàng khi mở màn hình.
  @override
  void initState() {
    super.initState();
    load();
  }

  // Lấy danh sách đơn hàng của sinh viên từ Firebase.
  Future<void> load() async {
    // Bật trạng thái tải và xóa thông báo lỗi cũ.
    setState(() {
      loading = true;
      error = null;
    });

    try {
      // Lấy UID của sinh viên đang đăng nhập.
      final uid = context.read<UserProvider>().nguoiDung?.uid ?? '';

      // Nếu chưa có UID thì trả về danh sách rỗng, ngược lại lấy đơn hàng theo UID.
      final list = uid.isEmpty ? <OrderModel>[] : await _db.layDonHangTheoUid(uid);

      // Kiểm tra màn hình còn tồn tại trước khi cập nhật giao diện.
      if (!mounted) return;
      setState(() {
        orders = list;
        loading = false;
      });
    } catch (e) {
      // Lưu lỗi nếu quá trình tải dữ liệu thất bại.
      if (!mounted) return;
      setState(() {
        loading = false;
        error = '$e';
      });
    }
  }

  // Xây dựng giao diện màn hình lịch sử đơn hàng.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử đơn hàng', style: TextStyle(fontWeight: FontWeight.bold)),
        // Nút tải lại danh sách đơn hàng.
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
      ),

      // Hiển thị giao diện tương ứng với trạng thái dữ liệu.
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!))
          : orders.isEmpty
          ? const Center(
          child: Text('Bạn chưa có đơn hàng nào.', style: TextStyle(color: Colors.grey)))
          : RefreshIndicator(
        onRefresh: load,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,

          // Tạo từng thẻ hiển thị thông tin đơn hàng.
          itemBuilder: (_, i) {
            final o = orders[i];

            // Lấy màu sắc tương ứng với trạng thái đơn hàng.
            final c = OrderStatusHelper.mau(o.trangThai);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hiển thị mã đơn hàng và trạng thái hiện tại.
                  Row(
                    children: [
                      Expanded(
                        child: Text('#${o.maDonHang}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(OrderStatusHelper.ten(o.trangThai),
                            style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Hiển thị ngày đặt hàng và tổng tiền.
                  Text(o.ngayDat, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  Text(FormatCurrency.dinhDangTien(o.tongTien),
                      style: const TextStyle(
                          color: AppColors.mauGiaTien, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),

                  // Chuyển sang màn hình theo dõi khi nhấn nút.
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => OrderTrackingScreen(donHang: o)),
                        );

                        // Tải lại lịch sử sau khi quay về màn hình theo dõi.
                        load();
                      },
                      child: const Text('Theo dõi đơn hàng'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
