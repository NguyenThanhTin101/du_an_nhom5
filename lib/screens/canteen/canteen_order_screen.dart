import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';
import '../../utils/order_status.dart';
import 'canteen_order_detail_screen.dart';

class CanteenOrderScreen extends StatefulWidget {
  const CanteenOrderScreen({super.key});
  @override
  State<CanteenOrderScreen> createState() => _CanteenOrderScreenState();
}

class _CanteenOrderScreenState extends State<CanteenOrderScreen> {
  final _db = DatabaseService();
  String filter = 'TatCa';
  List<OrderModel> orders = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final list = await _db.layDanhSachDonHang();
      if (!mounted) return;
      setState(() {
        orders = list;
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  List<OrderModel> get shown {
    if (filter == 'TatCa') return orders;
    return orders.where((o) => o.trangThai == filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý đơn hàng'),
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                for (final e in [
                  ['Tất cả', 'TatCa'],
                  ['Chờ xác nhận', 'ChoXacNhan'],
                  ['Đã xác nhận', 'DaXacNhan'],
                  ['Đang chuẩn bị', 'DangChuanBi'],
                  ['Sẵn sàng', 'SanSang'],
                  ['Hoàn thành', 'DaHoanThanh'],
                  ['Đã hủy', 'DaHuy'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(e[0]),
                      selected: filter == e[1],
                      selectedColor: AppColors.mauChuDao,
                      labelStyle: TextStyle(color: filter == e[1] ? Colors.white : Colors.black87, fontSize: 12),
                      onSelected: (_) => setState(() => filter = e[1]),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: load,
                    child: shown.isEmpty
                        ? ListView(children: const [
                            SizedBox(height: 100),
                            Center(child: Text('Không có đơn hàng', style: TextStyle(color: Colors.grey))),
                          ])
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: shown.length,
                            itemBuilder: (_, i) {
                              final o = shown[i];
                              final c = OrderStatusHelper.mau(o.trangThai);
                              return Card(
                                child: ListTile(
                                  title: Text(o.maDonHang, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.mauChuDao)),
                                  subtitle: Text('${o.tenSinhVien}\n${o.ngayDat}\n${FormatCurrency.dinhDangTien(o.tongTien)}'),
                                  isThreeLine: true,
                                  trailing: Text(OrderStatusHelper.ten(o.trangThai),
                                      style: TextStyle(color: c, fontWeight: FontWeight.bold, fontSize: 11)),
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => CanteenOrderDetailScreen(donHang: o)),
                                    );
                                    load();
                                  },
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
