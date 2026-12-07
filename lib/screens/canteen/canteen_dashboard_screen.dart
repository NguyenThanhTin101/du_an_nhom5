
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/database_service.dart';
import '../../providers/user_provider.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';

// Khai báo màn hình tổng quan quản lý căn-tin.
class CanteenDashboardScreen extends StatefulWidget {
  const CanteenDashboardScreen({super.key});
  @override
  State<CanteenDashboardScreen> createState() => _CanteenDashboardScreenState();
}

class _CanteenDashboardScreenState extends State<CanteenDashboardScreen> {
  // Khởi tạo dịch vụ dữ liệu và các biến lưu thống kê.
  final _db = DatabaseService();
  int soMon = 0;
  int soDon = 0;
  int choXuLy = 0;
  double doanhThu = 0;
  bool loading = true;

  // Tự động tải dữ liệu thống kê khi mở màn hình.
  @override
  void initState() {
    super.initState();
    load();
  }

  // Lấy dữ liệu món ăn, đơn hàng và tính toán các số liệu tổng quan.
  Future<void> load() async {
    setState(() => loading = true);
    try {
      // Lấy danh sách món ăn và đơn hàng từ Firebase.
      final mon = await _db.layDanhSachMonAn();
      final don = await _db.layDanhSachDonHang();

      // Kiểm tra màn hình còn tồn tại trước khi cập nhật dữ liệu.
      if (!mounted) return;
      setState(() {
        // Tính tổng số món ăn, đơn hàng và đơn đang chờ xử lý.
        soMon = mon.length;
        soDon = don.length;
        choXuLy = don.where((d) => d.trangThai == 'ChoXacNhan').length;

        // Tính doanh thu từ các đơn đã thanh toán hoặc hoàn thành.
        doanhThu = don
            .where((d) =>
        d.trangThaiThanhToan == 'DaThanhToan' ||
            d.trangThai == 'DaHoanThanh')
            .fold(0.0, (s, d) => s + d.tongTien);
        loading = false;
      });
    } catch (_) {
      // Tắt trạng thái tải nếu quá trình lấy dữ liệu xảy ra lỗi.
      if (mounted) setState(() => loading = false);
    }
  }

  // Xây dựng giao diện màn hình tổng quan căn-tin.
  @override
  Widget build(BuildContext context) {
    // Lấy tên người dùng đang đăng nhập.
    final name = context.watch<UserProvider>().hoTen;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý căn-tin', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.mauChuDao,
        foregroundColor: Colors.white,
        actions: [
          // Nút tải lại dữ liệu thống kê.
          IconButton(onPressed: load, icon: const Icon(Icons.refresh)),

          // Nút mở màn hình quản lý tài khoản.
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.ctTaiKhoan),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),

      // Hiển thị vòng xoay khi đang tải dữ liệu.
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Hiển thị lời chào người dùng đang đăng nhập.
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.mauChuDao, AppColors.mauChuDaoDam]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text('Xin chào, ${name.isEmpty ? 'Căn-tin' : name}!',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),

            // Hiển thị các số liệu thống kê tổng quan.
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _stat('Món ăn', '$soMon', Icons.restaurant_menu, Colors.blue),
                _stat('Đơn hàng', '$soDon', Icons.receipt_long, Colors.green),
                _stat('Chờ xử lý', '$choXuLy', Icons.hourglass_top, Colors.orange),
                _stat('Doanh thu', FormatCurrency.dinhDangTien(doanhThu), Icons.payments, Colors.purple),
              ],
            ),
            const SizedBox(height: 20),

            // Hiển thị danh sách các chức năng quản lý.
            const Text('Chức năng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            _menu(Icons.restaurant_menu, 'Quản lý món ăn', AppRoutes.ctMonAn, Colors.blue),
            _menu(Icons.category, 'Quản lý danh mục', AppRoutes.ctDanhMuc, Colors.teal),
            _menu(Icons.receipt_long, 'Quản lý đơn hàng', AppRoutes.ctDonHang, Colors.green),
            _menu(Icons.bar_chart, 'Thống kê doanh thu', AppRoutes.ctDoanhThu, Colors.purple),
          ],
        ),
      ),
    );
  }

  // Tạo thẻ hiển thị một thông số thống kê.
  Widget _stat(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  // Tạo mục chức năng và xử lý chuyển sang màn hình tương ứng.
  Widget _menu(IconData icon, String title, String route, Color color) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.12), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await Navigator.pushNamed(context, route);

          // Tải lại dữ liệu thống kê khi quay về màn hình tổng quan.
          load();
        },
      ),
    );
  }
}
