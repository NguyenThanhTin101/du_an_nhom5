import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';
import '../../utils/order_status.dart';

class CanteenOrderDetailScreen extends StatefulWidget {
  final OrderModel donHang;
  const CanteenOrderDetailScreen({super.key, required this.donHang});
  @override
  State<CanteenOrderDetailScreen> createState() => _CanteenOrderDetailScreenState();
}

class _CanteenOrderDetailScreenState extends State<CanteenOrderDetailScreen> {
  final _db = DatabaseService();
  late String status;
  late String payStatus;
  List<OrderItemModel> items = [];
  bool loadingItems = true;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    status = widget.donHang.trangThai;
    payStatus = widget.donHang.trangThaiThanhToan;
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final list = await _db.layChiTietDonHang(widget.donHang.maDonHang);
      if (!mounted) return;
      setState(() {
        items = list;
        loadingItems = false;
      });
    } catch (_) {
      if (mounted) setState(() => loadingItems = false);
    }
  }

  Future<void> updateStatus(String s) async {
    setState(() => busy = true);
    try {
      await _db.capNhatTrangThaiDonHang(maDonHang: widget.donHang.maDonHang, trangThai: s);
      if (!mounted) return;
      setState(() {
        status = s;
        busy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã cập nhật: ${OrderStatusHelper.ten(s)}'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> updatePay(String s) async {
    setState(() => busy = true);
    try {
      await _db.capNhatThanhToan(maDonHang: widget.donHang.maDonHang, trangThaiThanhToan: s);
      if (!mounted) return;
      setState(() {
        payStatus = s;
        busy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật thanh toán'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> cancelOrder() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hủy đơn?'),
        content: const Text('Hủy đơn và hoàn lại tồn kho?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Không')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hủy đơn'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => busy = true);
    try {
      await _db.huyDonVaHoanKho(widget.donHang.maDonHang);
      if (!mounted) return;
      setState(() {
        status = 'DaHuy';
        busy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã hủy đơn và hoàn kho'), backgroundColor: Colors.orange),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.donHang;
    final c = OrderStatusHelper.mau(status);

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn hàng')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.maDonHang, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mauChuDao)),
                    const SizedBox(height: 8),
                    Text(OrderStatusHelper.ten(status), style: TextStyle(color: c, fontWeight: FontWeight.bold)),
                    Text('Đặt lúc: ${o.ngayDat}'),
                    Text('SV: ${o.tenSinhVien}'),
                    Text('UID: ${o.uidSinhVien}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    Text('Thanh toán: ${o.phuongThucThanhToan == 'TienMat' ? 'Tiền mặt' : 'Chuyển khoản'} · ${OrderStatusHelper.tenThanhToan(payStatus)}'),
                    if (o.ghiChu.isNotEmpty) Text('Ghi chú: ${o.ghiChu}'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Món trong đơn', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    if (loadingItems)
                      const Center(child: CircularProgressIndicator())
                    else if (items.isEmpty)
                      const Text('Không có chi tiết', style: TextStyle(color: Colors.grey))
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tổng', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(FormatCurrency.dinhDangTien(o.tongTien),
                            style: const TextStyle(color: AppColors.mauGiaTien, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Cập nhật trạng thái', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              if (status == 'ChoXacNhan') _btn('Xác nhận đơn', Colors.blue, () => updateStatus('DaXacNhan')),
              if (status == 'DaXacNhan') _btn('Bắt đầu chuẩn bị', Colors.deepPurple, () => updateStatus('DangChuanBi')),
              if (status == 'DangChuanBi') _btn('Đánh dấu sẵn sàng', Colors.teal, () => updateStatus('SanSang')),
              if (status == 'SanSang') _btn('Hoàn thành đơn', Colors.green, () => updateStatus('DaHoanThanh')),
              if (status != 'DaHuy' && status != 'DaHoanThanh') ...[
                const SizedBox(height: 8),
                _btn('Hủy đơn + hoàn kho', Colors.red, cancelOrder),
              ],
              const SizedBox(height: 16),
              const Text('Thanh toán', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              if (payStatus != 'DaThanhToan')
                _btn('Xác nhận đã thanh toán', Colors.indigo, () => updatePay('DaThanhToan')),
              if (payStatus == 'DaThanhToan')
                const Text('Đã thanh toán ✓', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
            ],
          ),
          if (busy)
            Container(color: Colors.black26, child: const Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }

  Widget _btn(String label, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton(
          onPressed: busy ? null : onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
