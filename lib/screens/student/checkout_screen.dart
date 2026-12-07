
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';//thông tin đơn hàng
import '../../models/order_item_model.dart';//thong tin món ăn
import '../../providers/cart_provider.dart';//giỏ hàng
import '../../providers/user_provider.dart';//thng tin sv
import '../../services/database_service.dart';//thao tác vs csdl
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';//địnhdangjg tiền
import '../../routes/app_routes.dart';//dường dẫn

// Khai báo màn hình xác nhận đặt hàng.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Khởi tạo các đối tượng và biến quản lý màn hình.
  final _db = DatabaseService();
  final ghiChuCtrl = TextEditingController();
  String payMethod = 'TienMat';
  bool loading = false;

  // Giải phóng bộ điều khiển khi màn hình được đóng.
  @override
  void dispose() {
    ghiChuCtrl.dispose();
    super.dispose();
  }

  // Xử lý toàn bộ quá trình đặt hàng.
  Future<void> placeOrder() async {
    // Lấy thông tin giỏ hàng và sinh viên đang đăng nhập.
    final cart = context.read<CartProvider>();
    final user = context.read<UserProvider>().nguoiDung;

    // Kiểm tra tài khoản và giỏ hàng trước khi đặt hàng.
    if (user == null) {
      _toast('Phiên đăng nhập không hợp lệ', err: true);
      return;
    }
    if (cart.gioHangTrong) {
      _toast('Giỏ hàng trống', err: true);
      return;
    }

    // Hiển thị hộp thoại xác nhận đặt hàng.
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xác nhận đặt hàng'),
        content: Text('Tổng tiền: ${FormatCurrency.dinhDangTien(cart.tongTien)}\nBạn muốn đặt hàng?'),
        actions: [
          // Nhấn Hủy sẽ đóng hộp thoại và trả về false.
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          // Nhấn Đồng ý sẽ đóng hộp thoại và trả về true.
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.mauChuDao, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );

    // Dừng nếu sinh viên không đồng ý hoặc màn hình đã bị hủy.
    if (ok != true || !mounted) return;

    // Bắt đầu xử lý và tạo thông tin đơn hàng.
    setState(() => loading = true);
    try {
      // Tạo mã đơn hàng và định dạng ngày đặt hàng.
      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final ma =
          'DH${now.year}${two(now.month)}${two(now.day)}${two(now.hour)}${two(now.minute)}${two(now.second)}';
      final ngay =
          '${two(now.day)}/${two(now.month)}/${now.year} ${two(now.hour)}:${two(now.minute)}';

      // Tạo đối tượng chứa thông tin chung của đơn hàng.
      final don = OrderModel(
        maDonHang: ma,
        uidSinhVien: user.uid,
        tenSinhVien: user.hoTen,
        ngayDat: ngay,
        tongTien: cart.tongTien,
        trangThai: 'ChoXacNhan',
        phuongThucThanhToan: payMethod,
        trangThaiThanhToan: 'ChuaThanhToan',
        ghiChu: ghiChuCtrl.text.trim(),
      );

      // Chuyển các món trong giỏ hàng thành danh sách chi tiết đơn hàng.
      final items = cart.danhSachGioHang
          .map((e) => OrderItemModel(
        maMon: e.monAn.maMon,
        tenMon: e.monAn.tenMon,
        gia: e.monAn.gia,
        soLuong: e.soLuong,
        hinhAnh: e.monAn.hinhAnh,
      ))
          .toList();

      // Lưu đơn hàng lên Firebase, sau đó xóa giỏ hàng.
      await _db.themDonHang(don, items);
      cart.xoaGioHang();

      // Thông báo đặt hàng thành công và quay về trang chủ sinh viên.
      if (!mounted) return;
      _toast('Đặt hàng thành công! Mã: $ma');
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.svHome, (_) => false);
    } catch (e) {
      // Hiển thị thông báo nếu quá trình đặt hàng xảy ra lỗi.
      if (!mounted) return;
      _toast('Đặt hàng thất bại: $e', err: true);
    } finally {
      // Kết thúc trạng thái tải dù đặt hàng thành công hay thất bại.
      if (mounted) setState(() => loading = false);
    }
  }

  // Hàm hiển thị thông báo cho người dùng.
  void _toast(String m, {bool err = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(m),
      backgroundColor: err ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
    ));
  }

  // Xây dựng giao diện màn hình xác nhận đặt hàng.
  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Xác nhận đặt hàng', style: TextStyle(fontWeight: FontWeight.bold))),
      // Theo dõi giỏ hàng và cập nhật giao diện khi dữ liệu thay đổi.
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          // Hiển thị thông báo nếu giỏ hàng trống.
          if (cart.gioHangTrong) {
            return const Center(child: Text('Giỏ hàng trống'));
          }
          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Hiển thị thông tin sinh viên đang đăng nhập.
                  _card(
                    title: 'Thông tin sinh viên',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Họ tên: ${user.hoTen}'),
                        const SizedBox(height: 6),
                        Text('Email: ${user.email}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Cho phép sinh viên lựa chọn phương thức thanh toán.
                  _card(
                    title: 'Phương thức thanh toán',
                    child: RadioGroup<String>(
                      groupValue: payMethod,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => payMethod = value);
                        }
                      },
                      child: const Column(
                        children: [
                          RadioListTile<String>(
                            title: Text('Tiền mặt'),
                            value: 'TienMat',
                          ),
                          RadioListTile<String>(
                            title: Text('Chuyển khoản'),
                            value: 'ChuyenKhoan',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Nhập ghi chú cho đơn hàng.
                  _card(
                    title: 'Ghi chú',
                    child: TextField(
                      controller: ghiChuCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Ví dụ: ít cay, không hành...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Hiển thị danh sách món ăn và tổng tiền cần thanh toán.
                  _card(
                    title: 'Đơn hàng',
                    child: Column(
                      children: [
                        ...cart.danhSachGioHang.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(child: Text('${e.monAn.tenMon} x${e.soLuong}')),
                              Text(FormatCurrency.dinhDangTien(e.thanhTien)),
                            ],
                          ),
                        )),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${cart.tongSoLuong} món'),
                            Text(FormatCurrency.dinhDangTien(cart.tongTien),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.mauGiaTien,
                                    fontSize: 18)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Nút đặt hàng, hiển thị vòng xoay khi đang xử lý.
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loading ? null : placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mauChuDao,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: loading
                          ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : const Text('Đặt hàng ngay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // Tạo khung giao diện dùng chung cho từng nhóm thông tin.
  Widget _card({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
